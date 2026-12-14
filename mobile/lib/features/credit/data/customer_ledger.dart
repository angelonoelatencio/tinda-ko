import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import '../domain/credit_models.dart';

/// What cancelling one credit sale involves (read-only).
class CreditCancelPlan {
  const CreditCancelPlan({
    required this.obligationId,
    required this.customerId,
    required this.creditCentavos,
    required this.outstandingCentavos,
    required this.noncashCentavos,
    required this.repayments,
  });

  final String obligationId;
  final String customerId;

  /// Financed at checkout.
  final int creditCentavos;

  /// Still owed: cancelled, never refunded.
  final int outstandingCentavos;

  /// Downward corrections still applied (blocks the cancellation).
  final int noncashCentavos;

  /// Repayment money applied to this sale, refunded per original method.
  final List<RepaymentShare> repayments;

  int get repaidCentavos => repayments.fold(0, (s, r) => s + r.amountCentavos);
}

/// The part of one repayment that paid for a given sale.
class RepaymentShare {
  const RepaymentShare({
    required this.repaymentId,
    required this.method,
    required this.amountCentavos,
    required this.businessDate,
  });

  final String repaymentId;
  final String method;
  final int amountCentavos;
  final String businessDate;
}

/// The palista's posting core, without its own lock or transaction: the
/// caller (a repository holding the app [WriteLock] inside one Drift
/// transaction) decides the boundary, as [InventoryLedger] does for stock.
///
/// It is the only writer of debt events, obligations, allocations and the
/// cached customer balance, so `balance = Σ events = Σ outstanding` holds
/// after every posting.
class CustomerLedger {
  CustomerLedger(this._db, this._identity, {OutboxWriter? outbox, Uuid? uuid})
    : _uuid = uuid ?? const Uuid(),
      _sync = SyncRecorder(_db, _identity, outbox: outbox);

  final AppDatabase _db;
  final LocalIdentity _identity;
  final Uuid _uuid;
  final SyncRecorder _sync;

  String get _store => _identity.storeId;

  // ------------------------------------------------------------------
  // Reads
  // ------------------------------------------------------------------

  Future<CustomerRow?> customer(String id) =>
      (_db.select(_db.customers)
            ..where((c) => c.id.equals(id) & c.storeId.equals(_store)))
          .getSingleOrNull();

  /// The customer, refused when missing or archived.
  Future<CustomerRow> activeCustomer(String id) async {
    final c = await customer(id);
    if (c == null) throw const CreditException(CreditError.notFound);
    if (c.archivedAtUtc != null) {
      throw const CreditException(CreditError.customerArchived);
    }
    return c;
  }

  static const _openSql = '''
SELECT o.id, o.business_date, o.sequence, o.amount_centavos
  - COALESCE((SELECT SUM(a.amount_centavos) FROM customer_debt_allocations a
    WHERE a.obligation_id = o.id), 0) AS outstanding
FROM customer_debt_obligations o WHERE o.customer_id = ?1
ORDER BY o.business_date, o.sequence
''';

  /// Obligations of [customerId] with something still owed, oldest first.
  Future<List<OpenObligation>> openObligations(String customerId) async => [
    for (final r
        in await _db
            .customSelect(
              _openSql,
              variables: [Variable.withString(customerId)],
            )
            .get())
      if (r.read<int>('outstanding') > 0)
        OpenObligation(
          id: r.read<String>('id'),
          businessDate: r.read<String>('business_date'),
          sequence: r.read<int>('sequence'),
          outstandingCentavos: r.read<int>('outstanding'),
        ),
  ];

  Future<int> _nextSequence() async =>
      (await _db
              .customSelect(
                'SELECT COALESCE(MAX(sequence), 0) + 1 AS n '
                'FROM customer_debt_events WHERE store_id = ?',
                variables: [Variable.withString(_store)],
              )
              .getSingle())
          .read<int>('n');

  /// An earlier event with [operationId], for idempotent replays: its ID
  /// when the content hash matches, a conflict otherwise, null when new.
  Future<CustomerDebtEventRow?> replay(String operationId, String hash) async {
    if (operationId.trim().isEmpty) {
      throw const CreditException(CreditError.operationConflict);
    }
    final e =
        await (_db.select(_db.customerDebtEvents)..where(
              (e) =>
                  e.storeId.equals(_store) & e.operationId.equals(operationId),
            ))
            .getSingleOrNull();
    if (e != null && e.payloadHash != hash) {
      throw const CreditException(CreditError.operationConflict);
    }
    return e;
  }

  /// What cancelling the credit sale [saleId] would involve; null for a
  /// paid sale.
  Future<CreditCancelPlan?> cancelPlan(String saleId) async {
    final o = await (_db.select(
      _db.customerDebtObligations,
    )..where((o) => o.saleId.equals(saleId))).getSingleOrNull();
    if (o == null) return null;
    final rows = await _db
        .customSelect(
          'SELECT e.kind, p.id AS repayment_id, p.method, p.business_date, '
          'SUM(a.amount_centavos) AS amount FROM customer_debt_allocations a '
          'JOIN customer_debt_events u ON u.id = a.event_id '
          'JOIN customer_debt_events e ON e.id = '
          'COALESCE(u.reverses_event_id, u.id) '
          'LEFT JOIN customer_repayments p ON p.event_id = e.id '
          'WHERE a.obligation_id = ?1 '
          'GROUP BY e.id ORDER BY MIN(e.sequence)',
          variables: [Variable.withString(o.id)],
        )
        .get();
    var noncash = 0;
    var reduced = 0;
    final shares = <RepaymentShare>[];
    for (final r in rows) {
      final amount = r.read<int>('amount');
      reduced += amount;
      if (amount == 0) continue;
      switch (r.read<String>('kind')) {
        case 'repayment':
          shares.add(
            RepaymentShare(
              repaymentId: r.read<String>('repayment_id'),
              method: r.read<String>('method'),
              amountCentavos: amount,
              businessDate: r.read<String>('business_date'),
            ),
          );
        case 'correction_down':
          noncash += amount;
        default:
          // A sale_cancel allocation: the sale is already cancelled.
          break;
      }
    }
    return CreditCancelPlan(
      obligationId: o.id,
      customerId: o.customerId,
      creditCentavos: o.amountCentavos,
      outstandingCentavos: o.amountCentavos - reduced,
      noncashCentavos: noncash,
      repayments: shares,
    );
  }

  // ------------------------------------------------------------------
  // Writes (inside the caller's transaction)
  // ------------------------------------------------------------------

  /// Posts a debt increase that creates an obligation (sale credit, opening
  /// debt, upward correction). Returns the event ID.
  Future<String> postObligation({
    required String customerId,
    required DebtEventKind kind,
    required int amountCentavos,
    required String operationId,
    required String payloadHash,
    required String businessDate,
    required int nowMs,
    String? reason,
    String? saleId,
    String? originalDate,
    String? dueDate,
  }) async {
    assert(
      kind == DebtEventKind.saleCredit ||
          kind == DebtEventKind.opening ||
          kind == DebtEventKind.correctionUp,
    );
    if (amountCentavos <= 0) {
      throw const CreditException(CreditError.invalidAmount);
    }
    final seq = await _nextSequence();
    final eventId = await _event(
      customerId: customerId,
      kind: kind,
      amount: amountCentavos,
      operationId: operationId,
      payloadHash: payloadHash,
      sequence: seq,
      businessDate: businessDate,
      nowMs: nowMs,
      reason: reason,
      saleId: saleId,
    );
    final id = _uuid.v4();
    await _db
        .into(_db.customerDebtObligations)
        .insert(
          CustomerDebtObligationsCompanion.insert(
            id: id,
            storeId: _store,
            customerId: customerId,
            eventId: eventId,
            kind: switch (kind) {
              DebtEventKind.saleCredit => ObligationKind.sale.code,
              DebtEventKind.opening => ObligationKind.opening.code,
              _ => ObligationKind.correction.code,
            },
            saleId: Value(saleId),
            amountCentavos: amountCentavos,
            businessDate: businessDate,
            originalDate: Value(originalDate),
            dueDate: Value(dueDate),
            sequence: seq,
            postedAtUtc: nowMs,
          ),
        );
    await _record(SyncEntityType.customerDebtObligation, id);
    await _addBalance(customerId, amountCentavos);
    return eventId;
  }

  /// Posts a reduction (repayment, downward correction, sale cancellation)
  /// spread over [allocations]. Returns the event ID; [afterEvent] runs
  /// between the event and its allocations (e.g. the repayment row).
  Future<String> postReduction({
    required String customerId,
    required DebtEventKind kind,
    required List<Allocation> allocations,
    required String operationId,
    required String payloadHash,
    required String businessDate,
    required int nowMs,
    String? reason,
    String? saleId,
    String? reversalId,
    String? returnId,
    Future<void> Function(String eventId)? afterEvent,
  }) async {
    final total = allocations.fold(0, (s, a) => s + a.amountCentavos);
    if (total <= 0 || allocations.any((a) => a.amountCentavos <= 0)) {
      throw const CreditException(CreditError.invalidAmount);
    }
    final eventId = await _event(
      customerId: customerId,
      kind: kind,
      amount: -total,
      operationId: operationId,
      payloadHash: payloadHash,
      sequence: await _nextSequence(),
      businessDate: businessDate,
      nowMs: nowMs,
      reason: reason,
      saleId: saleId,
      reversalId: reversalId,
      returnId: returnId,
    );
    if (afterEvent != null) await afterEvent(eventId);
    for (final (i, a) in allocations.indexed) {
      final id = _uuid.v4();
      await _db
          .into(_db.customerDebtAllocations)
          .insert(
            CustomerDebtAllocationsCompanion.insert(
              id: id,
              storeId: _store,
              customerId: customerId,
              obligationId: a.obligationId,
              eventId: eventId,
              lineNo: i + 1,
              amountCentavos: a.amountCentavos,
            ),
          );
      await _record(SyncEntityType.customerDebtAllocation, id);
    }
    await _addBalance(customerId, -total);
    return eventId;
  }

  /// Undoes the reduction [original] (a repayment or downward correction):
  /// a positive event and one negative allocation per original allocation.
  /// Returns the undo event ID.
  Future<String> postUndo({
    required CustomerDebtEventRow original,
    required DebtEventKind kind,
    required String operationId,
    required String payloadHash,
    required String businessDate,
    required int nowMs,
    required String reason,
  }) async {
    final allocations =
        await (_db.select(_db.customerDebtAllocations)
              ..where((a) => a.eventId.equals(original.id))
              ..orderBy([(a) => OrderingTerm.asc(a.lineNo)]))
            .get();
    final eventId = await _event(
      customerId: original.customerId,
      kind: kind,
      amount: -original.amountCentavos,
      operationId: operationId,
      payloadHash: payloadHash,
      sequence: await _nextSequence(),
      businessDate: businessDate,
      nowMs: nowMs,
      reason: reason,
      reversesEventId: original.id,
    );
    for (final a in allocations) {
      final id = _uuid.v4();
      await _db
          .into(_db.customerDebtAllocations)
          .insert(
            CustomerDebtAllocationsCompanion.insert(
              id: id,
              storeId: _store,
              customerId: a.customerId,
              obligationId: a.obligationId,
              eventId: eventId,
              lineNo: a.lineNo,
              amountCentavos: -a.amountCentavos,
              reversesAllocationId: Value(a.id),
            ),
          );
      await _record(SyncEntityType.customerDebtAllocation, id);
    }
    await _addBalance(original.customerId, -original.amountCentavos);
    return eventId;
  }

  /// True when an obligation [original] allocated to belongs to a sale that
  /// was reversed or returned since.
  Future<bool> touchesCancelledSale(String eventId) async =>
      await _db
          .customSelect(
            'SELECT 1 FROM customer_debt_allocations a '
            'JOIN customer_debt_obligations o ON o.id = a.obligation_id '
            'WHERE a.event_id = ?1 AND o.sale_id IS NOT NULL AND (EXISTS '
            '(SELECT 1 FROM sale_reversals r WHERE r.sale_id = o.sale_id) '
            'OR EXISTS (SELECT 1 FROM sale_returns t '
            'WHERE t.sale_id = o.sale_id)) LIMIT 1',
            variables: [Variable.withString(eventId)],
          )
          .getSingleOrNull() !=
      null;

  /// Cancels the remaining debt of a credit sale and refunds the repayment
  /// money applied to it, by each repayment's method. Returns what was
  /// refunded from repayments.
  Future<int> cancelSale({
    required CreditCancelPlan plan,
    required String saleId,
    required String operationId,
    required String payloadHash,
    required String businessDate,
    required int nowMs,
    String? reversalId,
    String? returnId,
  }) async {
    if (plan.noncashCentavos > 0) {
      throw const CreditException(CreditError.noncashBlocksCancel);
    }
    if (plan.outstandingCentavos > 0) {
      await postReduction(
        customerId: plan.customerId,
        kind: DebtEventKind.saleCancel,
        allocations: [Allocation(plan.obligationId, plan.outstandingCentavos)],
        operationId: operationId,
        payloadHash: payloadHash,
        businessDate: businessDate,
        nowMs: nowMs,
        saleId: saleId,
        reversalId: reversalId,
        returnId: returnId,
      );
    }
    for (final r in plan.repayments) {
      await refund(
        repaymentId: r.repaymentId,
        kind: 'sale_cancel',
        method: r.method,
        amountCentavos: r.amountCentavos,
        businessDate: businessDate,
        nowMs: nowMs,
        saleId: saleId,
        reversalId: reversalId,
        returnId: returnId,
      );
    }
    return plan.repaidCentavos;
  }

  /// Records money given back from a repayment (original method).
  Future<String> refund({
    required String repaymentId,
    required String kind,
    required String method,
    required int amountCentavos,
    required String businessDate,
    required int nowMs,
    String? eventId,
    String? saleId,
    String? reversalId,
    String? returnId,
  }) async {
    final id = _uuid.v4();
    await _db
        .into(_db.customerRepaymentRefunds)
        .insert(
          CustomerRepaymentRefundsCompanion.insert(
            id: id,
            storeId: _store,
            repaymentId: repaymentId,
            kind: kind,
            method: method,
            amountCentavos: amountCentavos,
            eventId: Value(eventId),
            saleId: Value(saleId),
            reversalId: Value(reversalId),
            returnId: Value(returnId),
            businessDate: businessDate,
            postedAtUtc: nowMs,
          ),
        );
    await _record(SyncEntityType.customerRepaymentRefund, id);
    return id;
  }

  Future<String> _event({
    required String customerId,
    required DebtEventKind kind,
    required int amount,
    required String operationId,
    required String payloadHash,
    required int sequence,
    required String businessDate,
    required int nowMs,
    String? reason,
    String? saleId,
    String? reversalId,
    String? returnId,
    String? reversesEventId,
  }) async {
    final id = _uuid.v4();
    await _db
        .into(_db.customerDebtEvents)
        .insert(
          CustomerDebtEventsCompanion.insert(
            id: id,
            storeId: _store,
            deviceId: _identity.deviceId,
            customerId: customerId,
            operationId: operationId,
            payloadHash: payloadHash,
            sequence: sequence,
            kind: kind.code,
            amountCentavos: amount,
            businessDate: businessDate,
            postedAtUtc: nowMs,
            reason: Value(reason),
            saleId: Value(saleId),
            reversalId: Value(reversalId),
            returnId: Value(returnId),
            reversesEventId: Value(reversesEventId),
          ),
        );
    await _record(SyncEntityType.customerDebtEvent, id);
    return id;
  }

  /// Keeps the cached balance (never negative: the CHECK refuses it).
  Future<void> _addBalance(String customerId, int delta) async {
    await _db.customUpdate(
      'UPDATE customers SET balance_centavos = balance_centavos + ?1 '
      'WHERE id = ?2 AND store_id = ?3',
      variables: [
        Variable.withInt(delta),
        Variable.withString(customerId),
        Variable.withString(_store),
      ],
      updates: {_db.customers},
    );
  }

  /// Outbox entry for a credit row (real store only).
  Future<void> record(String entityType, String id) => _record(entityType, id);

  Future<void> _record(String entityType, String id) async {
    if (!_sync.enabled) return;
    final Map<String, Object?> payload = switch (entityType) {
      SyncEntityType.customer => (await (_db.select(
        _db.customers,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.customerDebtEvent => (await (_db.select(
        _db.customerDebtEvents,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.customerDebtObligation => (await (_db.select(
        _db.customerDebtObligations,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.customerRepayment => (await (_db.select(
        _db.customerRepayments,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.customerDebtAllocation => (await (_db.select(
        _db.customerDebtAllocations,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      _ => (await (_db.select(
        _db.customerRepaymentRefunds,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
    };
    await _sync.record(
      entityType: entityType,
      entityId: id,
      operationType: entityType == SyncEntityType.customer
          ? (payload['version'] == 1
                ? SyncOperationType.create
                : SyncOperationType.update)
          : SyncOperationType.create,
      payload: payload,
    );
  }
}
