import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import '../../inventory/data/inventory_ledger.dart';
import '../../inventory/domain/inventory_models.dart';
import '../domain/business_date.dart';
import '../domain/sale_models.dart';

/// One rate cohort to open: bottles of one empty-bottle pool, one rate.
class OpeningCohortInput {
  const OpeningCohortInput({
    required this.containerItemId,
    required this.rateCentavos,
    required this.containers,
    this.reference,
    this.notes,
  });

  final String containerItemId;
  final int rateCentavos;
  final int containers;
  final String? reference;
  final String? notes;

  int get amountCentavos => rateCentavos * containers;

  Map<String, Object?> toJson() => {
    'pool': containerItemId,
    'rate': rateCentavos,
    'n': containers,
    'ref': reference?.trim(),
    'notes': notes?.trim(),
  };
}

/// "Panimulang Deposito": the store's one-time opening of bottle deposits
/// already with customers before TindaKo.
class OpeningCommand {
  const OpeningCommand({
    required this.operationId,
    required this.cohorts,
    required this.confirmed,
    this.businessDate,
    this.notes,
  });

  final String operationId;
  final List<OpeningCohortInput> cohorts;

  /// The owner confirms these bottles are an obligation from before.
  final bool confirmed;

  /// Effective Manila date; today when null. Never in the future.
  final String? businessDate;
  final String? notes;

  Object? get payload => {
    'c': [for (final c in cohorts) c.toJson()],
    'd': businessDate,
    'notes': notes?.trim(),
  };
}

/// An opening cohort with what is still owed.
class OpeningCohortView {
  const OpeningCohortView({
    required this.id,
    required this.cohortNo,
    required this.containerItemId,
    required this.containerLabel,
    required this.rateCentavos,
    required this.openingContainers,
    required this.outstandingContainers,
    required this.refundedContainers,
    this.reference,
  });

  final String id;
  final int cohortNo;
  final String containerItemId;
  final String containerLabel;
  final int rateCentavos;
  final int openingContainers;
  final int outstandingContainers;

  /// Refunds still in effect (not undone).
  final int refundedContainers;
  final String? reference;

  int get outstandingCentavos => outstandingContainers * rateCentavos;
}

/// One event of a cohort, for its history.
class OpeningEventView {
  const OpeningEventView({
    required this.id,
    required this.kind,
    required this.containers,
    required this.amountCentavos,
    required this.businessDate,
    required this.undone,
    this.paymentMethod,
    this.reason,
  });

  final String id;

  /// `opening`, `adjustment`, `refund` or `refund_undo`.
  final String kind;
  final int containers;
  final int amountCentavos;
  final String businessDate;
  final String? paymentMethod;
  final String? reason;

  /// A refund that was undone.
  final bool undone;
}

/// Opening bottle-deposit liabilities (Day 4.1): the one-time opening,
/// audited adjustments, refunds against a cohort and their undo.
///
/// The opening creates **no** sale, cash or stock movement: only what the
/// store owes. A refund receives the empties into the cohort's pool at
/// unknown cost and pays money out, atomically with the outbox. Every
/// posting runs under the app's [WriteLock] in one transaction and is
/// idempotent by operation ID.
class DepositOpeningRepository {
  DepositOpeningRepository(
    this._db,
    this._identity, {
    OutboxWriter? outbox,
    WriteLock? lock,
    Uuid? uuid,
    DateTime Function()? clock,
  }) : _lock = lock ?? WriteLock(),
       _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now,
       _sync = SyncRecorder(_db, _identity, outbox: outbox),
       _ledger = InventoryLedger(
         _db,
         _identity,
         outbox: outbox,
         uuid: uuid,
         clock: clock,
       );

  final AppDatabase _db;
  final LocalIdentity _identity;
  final WriteLock _lock;
  final Uuid _uuid;
  final DateTime Function() _clock;
  final SyncRecorder _sync;
  final InventoryLedger _ledger;

  String get _store => _identity.storeId;
  DateTime _nowUtc() => _clock().toUtc();

  static const maxCohorts = 20;

  static String _hash(String kind, Object? payload) => sha256
      .convert(utf8.encode(jsonEncode({'k': kind, 'p': payload})))
      .toString();

  static final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  String? _clean(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  // ------------------------------------------------------------------
  // Opening
  // ------------------------------------------------------------------

  /// Posts the store's opening batch: one immutable cohort per rate and
  /// pool, each with its `opening` event. Allowed once per store; a
  /// repeat of the same operation returns the same batch.
  Future<String> postOpening(OpeningCommand cmd) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('opening', cmd.payload);
      final existing = await (_db.select(
        _db.depositOpeningBatches,
      )..where((b) => b.storeId.equals(_store))).getSingleOrNull();
      if (existing != null) {
        if (existing.operationId == cmd.operationId) {
          if (existing.payloadHash != hash) {
            throw const SaleException(SaleError.operationConflict);
          }
          return existing.id;
        }
        throw const SaleException(SaleError.openingExists);
      }
      if (cmd.operationId.trim().isEmpty) {
        throw const SaleException(SaleError.operationConflict);
      }
      if (!cmd.confirmed) {
        throw const SaleException(SaleError.confirmationRequired);
      }
      if (cmd.cohorts.isEmpty || cmd.cohorts.length > maxCohorts) {
        throw const SaleException(SaleError.invalidQuantity);
      }
      final now = _nowUtc();
      final today = BusinessDate.of(now);
      final date = cmd.businessDate ?? today;
      if (!_datePattern.hasMatch(date) || date.compareTo(today) > 0) {
        throw const SaleException(SaleError.invalidQuantity);
      }
      final notes = _clean(cmd.notes);
      if ((notes?.length ?? 0) > 500) {
        throw const SaleException(SaleError.textTooLong);
      }
      var total = 0;
      var count = 0;
      final labels = <String>[];
      for (final c in cmd.cohorts) {
        if (c.containers < 1 ||
            c.containers > SaleLimits.maxQuantity * 10 ||
            c.rateCentavos < 1 ||
            c.rateCentavos > 100000) {
          throw const SaleException(SaleError.invalidQuantity);
        }
        if ((_clean(c.reference)?.length ?? 0) > 60 ||
            (_clean(c.notes)?.length ?? 0) > 200) {
          throw const SaleException(SaleError.textTooLong);
        }
        labels.add(await _containerLabel(c.containerItemId));
        total += c.amountCentavos;
        count += c.containers;
      }
      if (total > SaleLimits.maxTotalCentavos) {
        throw const SaleException(SaleError.amountTooLarge);
      }
      final nowMs = now.millisecondsSinceEpoch;
      final batchId = _uuid.v4();
      await _db
          .into(_db.depositOpeningBatches)
          .insert(
            DepositOpeningBatchesCompanion.insert(
              id: batchId,
              storeId: _store,
              deviceId: _identity.deviceId,
              operationId: cmd.operationId,
              payloadHash: hash,
              businessDate: date,
              postedAtUtc: nowMs,
              cohortCount: cmd.cohorts.length,
              totalContainers: count,
              totalCentavos: total,
              notes: Value(notes),
            ),
          );
      await _record(SyncEntityType.depositOpeningBatch, batchId);
      for (final (i, c) in cmd.cohorts.indexed) {
        final cohortId = _uuid.v4();
        await _db
            .into(_db.depositOpeningCohorts)
            .insert(
              DepositOpeningCohortsCompanion.insert(
                id: cohortId,
                storeId: _store,
                batchId: batchId,
                cohortNo: i + 1,
                containerItemId: c.containerItemId,
                containerLabel: labels[i],
                rateCentavos: c.rateCentavos,
                openingContainers: c.containers,
                reference: Value(_clean(c.reference)),
                notes: Value(_clean(c.notes)),
              ),
            );
        await _record(SyncEntityType.depositOpeningCohort, cohortId);
        await _event(
          cohortId: cohortId,
          operationId: '${cmd.operationId}/c${i + 1}',
          hash: hash,
          kind: 'opening',
          containers: c.containers,
          rate: c.rateCentavos,
          date: date,
          now: nowMs,
        );
      }
      return batchId;
    }),
  );

  Future<String> _containerLabel(String itemId) async {
    final item =
        await (_db.select(_db.inventoryItems)..where(
              (i) =>
                  i.id.equals(itemId) &
                  i.storeId.equals(_store) &
                  i.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (item == null || item.itemKind != 'container' || !item.active) {
      throw const SaleException(SaleError.depositSetupNeeded);
    }
    return item.label ?? '';
  }

  // ------------------------------------------------------------------
  // Adjustments, refunds, undo
  // ------------------------------------------------------------------

  Future<DepositOpeningCohortRow> _cohort(String id) async {
    final c =
        await (_db.select(_db.depositOpeningCohorts)
              ..where((c) => c.id.equals(id) & c.storeId.equals(_store)))
            .getSingleOrNull();
    if (c == null) throw const SaleException(SaleError.notFound);
    return c;
  }

  Future<int> _outstanding(String cohortId) async =>
      (await _db
              .customSelect(
                'SELECT COALESCE(SUM(containers), 0) AS n FROM '
                'deposit_opening_events WHERE cohort_id = ?',
                variables: [Variable.withString(cohortId)],
              )
              .getSingle())
          .read<int>('n');

  Future<String?> _replay(String operationId, String hash) async {
    if (operationId.trim().isEmpty) {
      throw const SaleException(SaleError.operationConflict);
    }
    final e =
        await (_db.select(_db.depositOpeningEvents)..where(
              (e) =>
                  e.storeId.equals(_store) & e.operationId.equals(operationId),
            ))
            .getSingleOrNull();
    if (e == null) return null;
    if (e.payloadHash != hash) {
      throw const SaleException(SaleError.operationConflict);
    }
    return e.id;
  }

  /// An audited correction of a cohort's count, either way. The bottles
  /// owed never go below zero (so never below what was refunded).
  Future<String> adjust({
    required String operationId,
    required String cohortId,
    required int containers,
    required String reason,
  }) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('adjust', {
        'c': cohortId,
        'n': containers,
        'r': reason.trim(),
      });
      final replay = await _replay(operationId, hash);
      if (replay != null) return replay;
      final why = _reason(reason);
      if (containers == 0 || containers.abs() > SaleLimits.maxQuantity * 10) {
        throw const SaleException(SaleError.invalidQuantity);
      }
      final c = await _cohort(cohortId);
      if (await _outstanding(c.id) + containers < 0) {
        throw const SaleException(SaleError.liabilityNegative);
      }
      final now = _nowUtc();
      return _event(
        cohortId: c.id,
        operationId: operationId,
        hash: hash,
        kind: 'adjustment',
        containers: containers,
        rate: c.rateCentavos,
        reason: why,
        date: BusinessDate.of(now),
        now: now.millisecondsSinceEpoch,
      );
    }),
  );

  /// Refunds [containers] bottles of an opening cohort at its original
  /// rate: empties in (unknown cost), liability down, money out.
  Future<String> refund({
    required String operationId,
    required String cohortId,
    required int containers,
    required PaymentMethod method,
    required bool bottlesReceived,
    required bool moneyGiven,
  }) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('refund', {
        'c': cohortId,
        'n': containers,
        'm': method.code,
      });
      final replay = await _replay(operationId, hash);
      if (replay != null) return replay;
      if (!bottlesReceived || !moneyGiven) {
        throw const SaleException(SaleError.confirmationRequired);
      }
      if (containers < 1) throw const SaleException(SaleError.invalidQuantity);
      final c = await _cohort(cohortId);
      if (containers > await _outstanding(c.id)) {
        throw const SaleException(SaleError.refundExceedsRemaining);
      }
      final now = _nowUtc();
      final date = BusinessDate.of(now);
      final String docId;
      try {
        docId = (await _ledger.postSaleStock(
          operationId: 'opening-refund/$operationId',
          type: InventoryDocType.depositRefund,
          issues: const [],
          receipts: [
            SaleStockLine(itemId: c.containerItemId, quantity: containers),
          ],
          businessDate: date,
        )).documentId;
      } on InventoryException {
        throw SaleException(
          SaleError.depositSetupNeeded,
          itemName: c.containerLabel,
        );
      }
      return _event(
        cohortId: c.id,
        operationId: operationId,
        hash: hash,
        kind: 'refund',
        containers: -containers,
        rate: c.rateCentavos,
        method: method,
        documentId: docId,
        date: date,
        now: now.millisecondsSinceEpoch,
      );
    }),
  );

  /// Undoes one opening refund exactly: the empties leave again (refused
  /// when that pool has moved since), the liability returns and the
  /// customer pays the refund back.
  Future<String> undoRefund({
    required String operationId,
    required String refundEventId,
    required String reason,
    required bool bottlesReturned,
    required bool moneyReturned,
  }) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('undo', {'e': refundEventId, 'r': reason.trim()});
      final replay = await _replay(operationId, hash);
      if (replay != null) return replay;
      final why = _reason(reason);
      if (!bottlesReturned || !moneyReturned) {
        throw const SaleException(SaleError.confirmationRequired);
      }
      final refund =
          await (_db.select(_db.depositOpeningEvents)..where(
                (e) =>
                    e.id.equals(refundEventId) &
                    e.storeId.equals(_store) &
                    e.kind.equals('refund'),
              ))
              .getSingleOrNull();
      if (refund == null) throw const SaleException(SaleError.notFound);
      final undone = await (_db.select(
        _db.depositOpeningEvents,
      )..where((e) => e.reversesEventId.equals(refund.id))).getSingleOrNull();
      if (undone != null) {
        throw const SaleException(SaleError.alreadyReversed);
      }
      final String docId;
      try {
        docId = (await _ledger.reverse(
          operationId: 'opening-refund-undo/$operationId',
          documentId: refund.inventoryDocumentId!,
          fromSales: true,
        )).documentId;
      } on InventoryException catch (e) {
        throw SaleException(
          e.code == InventoryError.reversalUnsafe
              ? SaleError.reversalUnsafe
              : SaleError.depositSetupNeeded,
        );
      }
      final now = _nowUtc();
      return _event(
        cohortId: refund.cohortId,
        operationId: operationId,
        hash: hash,
        kind: 'refund_undo',
        containers: -refund.containers,
        rate: refund.rateCentavos,
        method: PaymentMethod.fromCode(refund.paymentMethod!),
        documentId: docId,
        reason: why,
        reverses: refund.id,
        date: BusinessDate.of(now),
        now: now.millisecondsSinceEpoch,
      );
    }),
  );

  static String _reason(String reason) {
    final r = reason.trim();
    if (r.isEmpty) throw const SaleException(SaleError.reasonRequired);
    if (r.length > 200) throw const SaleException(SaleError.textTooLong);
    return r;
  }

  Future<String> _event({
    required String cohortId,
    required String operationId,
    required String hash,
    required String kind,
    required int containers,
    required int rate,
    required String date,
    required int now,
    PaymentMethod? method,
    String? documentId,
    String? reason,
    String? reverses,
  }) async {
    final id = _uuid.v4();
    await _db
        .into(_db.depositOpeningEvents)
        .insert(
          DepositOpeningEventsCompanion.insert(
            id: id,
            storeId: _store,
            deviceId: _identity.deviceId,
            cohortId: cohortId,
            operationId: operationId,
            payloadHash: hash,
            kind: kind,
            containers: containers,
            rateCentavos: rate,
            amountCentavos: containers * rate,
            paymentMethod: Value(method?.code),
            reason: Value(reason),
            businessDate: date,
            postedAtUtc: now,
            inventoryDocumentId: Value(documentId),
            reversesEventId: Value(reverses),
          ),
        );
    await _record(SyncEntityType.depositOpeningEvent, id);
    return id;
  }

  // ------------------------------------------------------------------
  // Queries
  // ------------------------------------------------------------------

  /// The opening batch, or null when none was entered (skipping is
  /// simply not entering one).
  Future<DepositOpeningBatchRow?> batch() => (_db.select(
    _db.depositOpeningBatches,
  )..where((b) => b.storeId.equals(_store))).getSingleOrNull();

  static const _cohortSql = '''
SELECT c.id, c.cohort_no, c.container_item_id, c.container_label,
  c.rate_centavos, c.opening_containers, c.reference,
  COALESCE((SELECT SUM(e.containers) FROM deposit_opening_events e
    WHERE e.cohort_id = c.id), 0) AS owed,
  COALESCE((SELECT -SUM(e.containers) FROM deposit_opening_events e
    WHERE e.cohort_id = c.id AND e.kind = 'refund' AND NOT EXISTS
    (SELECT 1 FROM deposit_opening_events u WHERE u.reverses_event_id = e.id)
  ), 0) AS refunded
FROM deposit_opening_cohorts c WHERE c.store_id = ?1 ORDER BY c.cohort_no
''';

  OpeningCohortView _cohortView(QueryRow r) => OpeningCohortView(
    id: r.read<String>('id'),
    cohortNo: r.read<int>('cohort_no'),
    containerItemId: r.read<String>('container_item_id'),
    containerLabel: r.read<String>('container_label'),
    rateCentavos: r.read<int>('rate_centavos'),
    openingContainers: r.read<int>('opening_containers'),
    outstandingContainers: r.read<int>('owed'),
    refundedContainers: r.read<int>('refunded'),
    reference: r.read<String?>('reference'),
  );

  Future<List<OpeningCohortView>> cohorts() async => [
    for (final r
        in await _db
            .customSelect(_cohortSql, variables: [Variable.withString(_store)])
            .get())
      _cohortView(r),
  ];

  Stream<List<OpeningCohortView>> watchCohorts() => _db
      .customSelect(
        _cohortSql,
        variables: [Variable.withString(_store)],
        readsFrom: {_db.depositOpeningCohorts, _db.depositOpeningEvents},
      )
      .watch()
      .map((rows) => [for (final r in rows) _cohortView(r)]);

  Stream<List<OpeningEventView>> watchEvents(String cohortId) => _db
      .customSelect(
        'SELECT e.*, EXISTS (SELECT 1 FROM deposit_opening_events u WHERE '
        'u.reverses_event_id = e.id) AS undone FROM deposit_opening_events e '
        'WHERE e.cohort_id = ?1 AND e.store_id = ?2 ORDER BY e.posted_at_utc',
        variables: [Variable.withString(cohortId), Variable.withString(_store)],
        readsFrom: {_db.depositOpeningEvents},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            OpeningEventView(
              id: r.read<String>('id'),
              kind: r.read<String>('kind'),
              containers: r.read<int>('containers'),
              amountCentavos: r.read<int>('amount_centavos'),
              businessDate: r.read<String>('business_date'),
              paymentMethod: r.read<String?>('payment_method'),
              reason: r.read<String?>('reason'),
              undone: r.read<bool>('undone'),
            ),
        ],
      );

  // ------------------------------------------------------------------
  // Outbox
  // ------------------------------------------------------------------

  Future<void> _record(String entityType, String id) async {
    if (!_sync.enabled) return;
    final Map<String, Object?> payload = switch (entityType) {
      SyncEntityType.depositOpeningBatch => (await (_db.select(
        _db.depositOpeningBatches,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.depositOpeningCohort => (await (_db.select(
        _db.depositOpeningCohorts,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      _ => (await (_db.select(
        _db.depositOpeningEvents,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
    };
    await _sync.record(
      entityType: entityType,
      entityId: id,
      operationType: SyncOperationType.create,
      payload: payload,
    );
  }
}
