import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/text/search_text.dart';
import '../../sales/domain/business_date.dart';
import '../../sales/domain/sale_models.dart';
import '../domain/credit_models.dart';
import '../domain/customer_records.dart';
import 'customer_ledger.dart';

/// The palista: customers, opening debts, repayments, corrections and
/// undo. Every posting runs under the app's [WriteLock] in one Drift
/// transaction (debt event, obligation/allocations, repayment, refund,
/// cached balance and outbox commit together) and is idempotent by
/// operation ID + content hash. Customer PII is never logged.
class CustomerRepository {
  CustomerRepository(
    this._db,
    this._identity, {
    OutboxWriter? outbox,
    WriteLock? lock,
    Uuid? uuid,
    DateTime Function()? clock,
  }) : _lock = lock ?? WriteLock(),
       _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now,
       _ledger = CustomerLedger(_db, _identity, outbox: outbox, uuid: uuid);

  final AppDatabase _db;
  final LocalIdentity _identity;
  final WriteLock _lock;
  final Uuid _uuid;
  final DateTime Function() _clock;
  final CustomerLedger _ledger;

  String get _store => _identity.storeId;
  DateTime _nowUtc() => _clock().toUtc();

  /// Today's Manila business date.
  String today() => BusinessDate.of(_nowUtc());

  static String _hash(String kind, Object? payload) => sha256
      .convert(utf8.encode(jsonEncode({'k': kind, 'p': payload})))
      .toString();

  // ------------------------------------------------------------------
  // Customers
  // ------------------------------------------------------------------

  static String? _opt(String? s, int max) {
    final t = s?.trim();
    if (t == null || t.isEmpty) return null;
    if (t.length > max) throw const CreditException(CreditError.textTooLong);
    return t;
  }

  static ({
    String name,
    String? alias,
    String? phone,
    String? notes,
    int? limit,
    int? term,
  })
  _validate(CustomerInput input) {
    final name = input.name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) throw const CreditException(CreditError.nameRequired);
    if (name.length > CustomerLimits.maxName) {
      throw const CreditException(CreditError.textTooLong);
    }
    final limit = input.creditLimitCentavos;
    if (limit != null && (limit < 0 || limit > SaleLimits.maxTotalCentavos)) {
      throw const CreditException(CreditError.invalidLimit);
    }
    final term = input.termDays;
    if (term != null && (term < 1 || term > CustomerLimits.maxTermDays)) {
      throw const CreditException(CreditError.invalidTerm);
    }
    return (
      name: name,
      alias: _opt(input.alias, CustomerLimits.maxAlias),
      phone: _opt(input.phone, CustomerLimits.maxPhone),
      notes: _opt(input.notes, CustomerLimits.maxNotes),
      limit: limit,
      term: term,
    );
  }

  /// Active customers whose name folds to the same text as [name] (a
  /// warning only: duplicates are allowed and never merged).
  Future<int> sameNameCount(String name, {String? excludeId}) async {
    final key = SearchText.normalize(name);
    if (key.isEmpty) return 0;
    final rows =
        await (_db.select(_db.customers)..where(
              (c) =>
                  c.storeId.equals(_store) &
                  c.archivedAtUtc.isNull() &
                  (excludeId == null
                      ? const Constant(true)
                      : c.id.equals(excludeId).not()),
            ))
            .get();
    return rows.where((c) => SearchText.normalize(c.displayName) == key).length;
  }

  /// Registers a customer; returns its ID.
  Future<String> create(CustomerInput input) async {
    final v = _validate(input);
    return _lock.run(
      () => _db.transaction(() async {
        final now = _nowUtc().millisecondsSinceEpoch;
        final id = _uuid.v4();
        await _db
            .into(_db.customers)
            .insert(
              CustomersCompanion.insert(
                id: id,
                storeId: _store,
                displayName: v.name,
                searchText: SearchText.buildKey([v.name, v.alias, v.phone]),
                alias: Value(v.alias),
                phone: Value(v.phone),
                notes: Value(v.notes),
                creditLimitCentavos: Value(v.limit),
                termDays: Value(v.term),
                createdAtUtc: now,
                updatedAtUtc: now,
              ),
            );
        await _ledger.record(SyncEntityType.customer, id);
        return id;
      }),
    );
  }

  /// Saves the owner's edit; refused when [expectedVersion] is stale.
  Future<void> update(
    String id,
    int expectedVersion,
    CustomerInput input,
  ) async {
    final v = _validate(input);
    return _lock.run(
      () => _db.transaction(() async {
        final c = await _ledger.customer(id);
        if (c == null) throw const CreditException(CreditError.notFound);
        if (c.version != expectedVersion) {
          throw const CreditException(CreditError.operationConflict);
        }
        await (_db.update(_db.customers)..where((r) => r.id.equals(id))).write(
          CustomersCompanion(
            displayName: Value(v.name),
            searchText: Value(SearchText.buildKey([v.name, v.alias, v.phone])),
            alias: Value(v.alias),
            phone: Value(v.phone),
            notes: Value(v.notes),
            creditLimitCentavos: Value(v.limit),
            termDays: Value(v.term),
            version: Value(c.version + 1),
            updatedAtUtc: Value(_nowUtc().millisecondsSinceEpoch),
          ),
        );
        await _ledger.record(SyncEntityType.customer, id);
      }),
    );
  }

  /// Archives a customer with a zero balance (history kept, no delete).
  Future<void> archive(String id) => _setArchived(id, archive: true);

  /// Brings an archived customer back to the list.
  Future<void> reactivate(String id) => _setArchived(id, archive: false);

  Future<void> _setArchived(String id, {required bool archive}) => _lock.run(
    () => _db.transaction(() async {
      final c = await _ledger.customer(id);
      if (c == null) throw const CreditException(CreditError.notFound);
      if ((c.archivedAtUtc != null) == archive) return;
      if (archive && c.balanceCentavos != 0) {
        throw const CreditException(CreditError.balanceNotZero);
      }
      final now = _nowUtc().millisecondsSinceEpoch;
      await (_db.update(_db.customers)..where((r) => r.id.equals(id))).write(
        CustomersCompanion(
          archivedAtUtc: Value(archive ? now : null),
          version: Value(c.version + 1),
          updatedAtUtc: Value(now),
        ),
      );
      await _ledger.record(SyncEntityType.customer, id);
    }),
  );

  static const _listSql = '''
SELECT c.id, c.display_name, c.alias, c.balance_centavos,
  c.credit_limit_centavos, c.archived_at_utc,
  EXISTS (SELECT 1 FROM customer_debt_obligations o
    WHERE o.customer_id = c.id AND o.due_date IS NOT NULL AND o.due_date < ?3
    AND o.amount_centavos > COALESCE((SELECT SUM(a.amount_centavos)
      FROM customer_debt_allocations a WHERE a.obligation_id = o.id), 0))
    AS overdue
FROM customers c WHERE c.store_id = ?1
  AND (?2 = '' OR c.search_text LIKE ?4 ESCAPE '\\')
  AND CASE ?5
    WHEN 'owing' THEN c.archived_at_utc IS NULL AND c.balance_centavos > 0
    WHEN 'paidUp' THEN c.archived_at_utc IS NULL AND c.balance_centavos = 0
    WHEN 'archived' THEN c.archived_at_utc IS NOT NULL
    ELSE c.archived_at_utc IS NULL END
ORDER BY c.balance_centavos DESC, c.display_name COLLATE NOCASE, c.id
LIMIT ?6
''';

  /// The palista, biggest debt first, then by name.
  Stream<List<CustomerSummary>> watchCustomers({
    CustomerFilter filter = CustomerFilter.all,
    String query = '',
    int limit = 200,
  }) {
    final q = SearchText.normalize(query);
    final like =
        '%${q.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
    return _db
        .customSelect(
          _listSql,
          variables: [
            Variable.withString(_store),
            Variable.withString(q),
            Variable.withString(today()),
            Variable.withString(like),
            Variable.withString(filter.name),
            Variable.withInt(limit),
          ],
          readsFrom: {
            _db.customers,
            _db.customerDebtObligations,
            _db.customerDebtAllocations,
          },
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              CustomerSummary(
                id: r.read<String>('id'),
                name: r.read<String>('display_name'),
                alias: r.readNullable<String>('alias'),
                balanceCentavos: r.read<int>('balance_centavos'),
                creditLimitCentavos: r.readNullable<int>(
                  'credit_limit_centavos',
                ),
                archived: r.readNullable<int>('archived_at_utc') != null,
                overdue: r.read<bool>('overdue'),
              ),
          ],
        );
  }

  /// What all active customers owe (dashboard tile).
  Stream<PalistaTotals> watchTotals() => _db
      .customSelect(
        'SELECT COALESCE(SUM(balance_centavos), 0) AS total, '
        'COALESCE(SUM(CASE WHEN balance_centavos > 0 THEN 1 ELSE 0 END), 0) '
        'AS owing FROM customers WHERE store_id = ?1',
        variables: [Variable.withString(_store)],
        readsFrom: {_db.customers},
      )
      .watchSingle()
      .map(
        (r) => PalistaTotals(
          outstandingCentavos: r.read<int>('total'),
          owing: r.read<int>('owing'),
        ),
      );

  Future<CustomerDetail?> getCustomer(String id) async {
    final c = await _ledger.customer(id);
    if (c == null) return null;
    final opening =
        await (_db.select(
              _db.customerDebtObligations,
            )..where((o) => o.customerId.equals(id) & o.kind.equals('opening')))
            .getSingleOrNull();
    return CustomerDetail(
      id: c.id,
      name: c.displayName,
      alias: c.alias,
      phone: c.phone,
      notes: c.notes,
      creditLimitCentavos: c.creditLimitCentavos,
      termDays: c.termDays,
      balanceCentavos: c.balanceCentavos,
      archived: c.archivedAtUtc != null,
      version: c.version,
      hasOpening: opening != null,
    );
  }

  Stream<CustomerDetail?> watchCustomer(String id) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.customers, _db.customerDebtObligations},
      )
      .watch()
      .asyncMap((_) => getCustomer(id));

  // ------------------------------------------------------------------
  // Statement
  // ------------------------------------------------------------------

  static const _obligationsSql = '''
SELECT o.id, o.kind, o.amount_centavos, o.business_date, o.sale_id,
  o.original_date, o.due_date, s.receipt_number,
  o.amount_centavos - COALESCE((SELECT SUM(a.amount_centavos)
    FROM customer_debt_allocations a WHERE a.obligation_id = o.id), 0)
    AS outstanding,
  (EXISTS (SELECT 1 FROM sale_reversals r WHERE r.sale_id = o.sale_id)
    OR EXISTS (SELECT 1 FROM sale_returns t WHERE t.sale_id = o.sale_id))
    AS cancelled
FROM customer_debt_obligations o LEFT JOIN sales s ON s.id = o.sale_id
WHERE o.customer_id = ?1 ORDER BY o.business_date, o.sequence
''';

  static ObligationView _obligation(QueryRow r) => ObligationView(
    id: r.read<String>('id'),
    kind: ObligationKind.fromCode(r.read<String>('kind')),
    amountCentavos: r.read<int>('amount_centavos'),
    outstandingCentavos: r.read<int>('outstanding'),
    businessDate: r.read<String>('business_date'),
    saleId: r.readNullable<String>('sale_id'),
    receiptNumber: r.readNullable<int>('receipt_number'),
    originalDate: r.readNullable<String>('original_date'),
    dueDate: r.readNullable<String>('due_date'),
    cancelled: r.read<bool>('cancelled'),
  );

  Future<List<ObligationView>> obligations(String customerId) async => [
    for (final r
        in await _db
            .customSelect(
              _obligationsSql,
              variables: [Variable.withString(customerId)],
            )
            .get())
      _obligation(r),
  ];

  static const _eventsSql = '''
SELECT e.id, e.kind, e.amount_centavos, e.business_date, e.posted_at_utc,
  e.reason, e.sale_id, s.receipt_number, p.method, o.original_date,
  EXISTS (SELECT 1 FROM customer_debt_events u WHERE u.reverses_event_id = e.id)
    AS undone,
  COALESCE((SELECT SUM(f.amount_centavos) FROM customer_repayment_refunds f
    WHERE f.repayment_id = p.id AND f.kind = 'sale_cancel'), 0) AS refunded,
  EXISTS (SELECT 1 FROM customer_debt_allocations a
    JOIN customer_debt_obligations b ON b.id = a.obligation_id
    WHERE a.event_id = e.id AND b.sale_id IS NOT NULL AND (EXISTS (SELECT 1
    FROM sale_reversals r WHERE r.sale_id = b.sale_id) OR EXISTS (SELECT 1
    FROM sale_returns t WHERE t.sale_id = b.sale_id))) AS touches_cancelled
FROM customer_debt_events e
LEFT JOIN sales s ON s.id = e.sale_id
LEFT JOIN customer_repayments p ON p.event_id = e.id
LEFT JOIN customer_debt_obligations o ON o.event_id = e.id
WHERE e.customer_id = ?1 ORDER BY e.sequence
''';

  /// The statement of [customerId]: lines from [from] (`YYYY-MM-DD`, all
  /// when null) with a running balance, the balance before them, open
  /// obligations and lifetime totals.
  Future<CustomerStatement> statement(String customerId, {String? from}) async {
    final rows = await _db
        .customSelect(_eventsSql, variables: [Variable.withString(customerId)])
        .get();
    var balance = 0;
    var before = 0;
    var credit = 0;
    var opening = 0;
    var repaid = 0;
    var refunded = 0;
    var corrections = 0;
    var cancelled = 0;
    final lines = <StatementLine>[];
    for (final r in rows) {
      final kind = DebtEventKind.fromCode(r.read<String>('kind'));
      final amount = r.read<int>('amount_centavos');
      final undone = r.read<bool>('undone');
      final refund = r.read<int>('refunded');
      final date = r.read<String>('business_date');
      balance += amount;
      switch (kind) {
        case DebtEventKind.saleCredit:
          credit += amount;
        case DebtEventKind.opening:
          opening += amount;
        case DebtEventKind.repayment:
          if (!undone) repaid -= amount;
          refunded += refund;
        case DebtEventKind.correctionUp:
        case DebtEventKind.correctionDown:
        case DebtEventKind.correctionUndo:
          corrections += amount;
        case DebtEventKind.saleCancel:
          cancelled -= amount;
        case DebtEventKind.repaymentUndo:
          break;
      }
      if (from != null && date.compareTo(from) < 0) {
        before = balance;
        continue;
      }
      final method = r.readNullable<String>('method');
      lines.add(
        StatementLine(
          eventId: r.read<String>('id'),
          kind: kind,
          amountCentavos: amount,
          balanceAfterCentavos: balance,
          businessDate: date,
          postedAtUtc: r.read<int>('posted_at_utc'),
          reason: r.readNullable<String>('reason'),
          receiptNumber: r.readNullable<int>('receipt_number'),
          saleId: r.readNullable<String>('sale_id'),
          method: method == null ? null : PaymentMethod.fromCode(method),
          originalDate: r.readNullable<String>('original_date'),
          undone: undone,
          undoable:
              !undone &&
              !r.read<bool>('touches_cancelled') &&
              ((kind == DebtEventKind.repayment && refund == 0) ||
                  kind == DebtEventKind.correctionDown),
          refundedCentavos: refund,
        ),
      );
    }
    return CustomerStatement(
      balanceBeforeCentavos: before,
      lines: lines,
      obligations: [
        for (final o in await obligations(customerId))
          if (o.outstandingCentavos > 0) o,
      ],
      totals: StatementTotals(
        creditCentavos: credit,
        openingCentavos: opening,
        repaidCentavos: repaid,
        refundedCentavos: refunded,
        correctionsCentavos: corrections,
        cancelledCentavos: cancelled,
      ),
    );
  }

  Stream<CustomerStatement> watchStatement(String customerId, {String? from}) =>
      _db
          .customSelect(
            'SELECT 1',
            readsFrom: {
              _db.customerDebtEvents,
              _db.customerDebtAllocations,
              _db.customerRepaymentRefunds,
              _db.saleReversals,
              _db.saleReturns,
            },
          )
          .watch()
          .asyncMap((_) => statement(customerId, from: from));

  // ------------------------------------------------------------------
  // Previews (read-only)
  // ------------------------------------------------------------------

  /// What paying (or reducing) [amountCentavos] would do: FIFO, oldest
  /// first. Refuses more than the balance.
  Future<ReductionPreview> previewReduction(
    String customerId,
    int amountCentavos,
  ) async {
    final c = await _ledger.activeCustomer(customerId);
    final open = await _ledger.openObligations(customerId);
    final plan = CreditMath.fifo(open, amountCentavos);
    final byId = {for (final o in await obligations(customerId)) o.id: o};
    return ReductionPreview(
      balanceCentavos: c.balanceCentavos,
      amountCentavos: amountCentavos,
      allocations: [
        for (final a in plan)
          AllocationView(
            obligation: byId[a.obligationId]!,
            amountCentavos: a.amountCentavos,
          ),
      ],
    );
  }

  // ------------------------------------------------------------------
  // Postings
  // ------------------------------------------------------------------

  /// Records the customer's one opening debt (no sale, cash or stock).
  /// May exceed the credit limit (new credit is then blocked).
  Future<String> postOpening(OpeningDebtCommand cmd) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('opening_debt', cmd.payload);
      final prior = await _ledger.replay(cmd.operationId, hash);
      if (prior != null) return prior.id;
      if (!cmd.confirmed) {
        throw const CreditException(CreditError.confirmationRequired);
      }
      _checkAmount(cmd.amountCentavos);
      final note = _opt(cmd.note, CustomerLimits.maxReason);
      final date = today();
      final original = cmd.originalDate;
      if (original != null &&
          (!CreditMath.validDate(original) || original.compareTo(date) > 0)) {
        throw const CreditException(CreditError.invalidDate);
      }
      await _ledger.activeCustomer(cmd.customerId);
      final exists =
          await (_db.select(_db.customerDebtObligations)..where(
                (o) =>
                    o.customerId.equals(cmd.customerId) &
                    o.kind.equals('opening'),
              ))
              .getSingleOrNull();
      if (exists != null) {
        throw const CreditException(CreditError.openingExists);
      }
      return _ledger.postObligation(
        customerId: cmd.customerId,
        kind: DebtEventKind.opening,
        amountCentavos: cmd.amountCentavos,
        operationId: cmd.operationId,
        payloadHash: hash,
        businessDate: date,
        nowMs: _nowUtc().millisecondsSinceEpoch,
        reason: note,
        originalDate: original,
      );
    }),
  );

  /// Receives money on the debt: FIFO allocation recomputed under the lock
  /// and compared with what the attendant saw. No revenue, no stock.
  Future<RepaymentResult> repay(RepaymentCommand cmd) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('repayment', cmd.payload);
      final prior = await _ledger.replay(cmd.operationId, hash);
      if (prior != null) {
        final p = await (_db.select(
          _db.customerRepayments,
        )..where((p) => p.eventId.equals(prior.id))).getSingle();
        final c = await _ledger.customer(p.customerId);
        return RepaymentResult(
          repaymentId: p.id,
          amountCentavos: p.amountCentavos,
          method: PaymentMethod.fromCode(p.method),
          balanceAfterCentavos: c!.balanceCentavos,
          changeCentavos: p.changeCentavos,
          replayed: true,
        );
      }
      _checkAmount(cmd.amountCentavos);
      final settled = SettledApplied.settle(cmd.amountCentavos, cmd.payment);
      final c = await _ledger.activeCustomer(cmd.customerId);
      final plan = CreditMath.fifo(
        await _ledger.openObligations(cmd.customerId),
        cmd.amountCentavos,
      );
      _checkExpected(plan, cmd.expected);
      final now = _nowUtc();
      final nowMs = now.millisecondsSinceEpoch;
      final date = BusinessDate.of(now);
      final id = _uuid.v4();
      await _ledger.postReduction(
        customerId: c.id,
        kind: DebtEventKind.repayment,
        allocations: plan,
        operationId: cmd.operationId,
        payloadHash: hash,
        businessDate: date,
        nowMs: nowMs,
        afterEvent: (eventId) async {
          await _db
              .into(_db.customerRepayments)
              .insert(
                CustomerRepaymentsCompanion.insert(
                  id: id,
                  storeId: _store,
                  deviceId: _identity.deviceId,
                  customerId: c.id,
                  eventId: eventId,
                  method: settled.method.code,
                  amountCentavos: settled.appliedCentavos,
                  tenderedCentavos: Value(settled.tenderedCentavos),
                  changeCentavos: Value(settled.changeCentavos),
                  reference: Value(settled.reference),
                  businessDate: date,
                  postedAtUtc: nowMs,
                ),
              );
          await _ledger.record(SyncEntityType.customerRepayment, id);
        },
      );
      return RepaymentResult(
        repaymentId: id,
        amountCentavos: settled.appliedCentavos,
        method: settled.method,
        balanceAfterCentavos: c.balanceCentavos - settled.appliedCentavos,
        changeCentavos: settled.changeCentavos,
      );
    }),
  );

  /// Owner correction with a reason: up = a new obligation (not a sale),
  /// down = a noncash reduction allocated FIFO (never above the balance).
  Future<String> correct(CorrectionCommand cmd) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('correction', cmd.payload);
      final prior = await _ledger.replay(cmd.operationId, hash);
      if (prior != null) return prior.id;
      _checkAmount(cmd.amountCentavos);
      final reason = _reason(cmd.reason);
      final c = await _ledger.activeCustomer(cmd.customerId);
      final date = today();
      final nowMs = _nowUtc().millisecondsSinceEpoch;
      if (cmd.increase) {
        return _ledger.postObligation(
          customerId: c.id,
          kind: DebtEventKind.correctionUp,
          amountCentavos: cmd.amountCentavos,
          operationId: cmd.operationId,
          payloadHash: hash,
          businessDate: date,
          nowMs: nowMs,
          reason: reason,
        );
      }
      final plan = CreditMath.fifo(
        await _ledger.openObligations(c.id),
        cmd.amountCentavos,
      );
      _checkExpected(plan, cmd.expected);
      return _ledger.postReduction(
        customerId: c.id,
        kind: DebtEventKind.correctionDown,
        allocations: plan,
        operationId: cmd.operationId,
        payloadHash: hash,
        businessDate: date,
        nowMs: nowMs,
        reason: reason,
      );
    }),
  );

  /// Undoes a repayment (debt back, money refunded by its original method)
  /// or a downward correction (debt back). Refused when a sale it paid for
  /// was cancelled, when part of it was already refunded, or when done.
  /// The debt comes back even above the credit limit.
  Future<String> undo(DebtUndoCommand cmd) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('debt_undo', cmd.payload);
      final prior = await _ledger.replay(cmd.operationId, hash);
      if (prior != null) return prior.id;
      final reason = _reason(cmd.reason);
      final e =
          await (_db.select(_db.customerDebtEvents)..where(
                (e) => e.id.equals(cmd.eventId) & e.storeId.equals(_store),
              ))
              .getSingleOrNull();
      if (e == null) throw const CreditException(CreditError.notFound);
      final kind = DebtEventKind.fromCode(e.kind);
      if (kind != DebtEventKind.repayment &&
          kind != DebtEventKind.correctionDown) {
        throw const CreditException(CreditError.notFound);
      }
      final done = await (_db.select(
        _db.customerDebtEvents,
      )..where((u) => u.reversesEventId.equals(e.id))).getSingleOrNull();
      if (done != null) throw const CreditException(CreditError.alreadyUndone);
      if (await _ledger.touchesCancelledSale(e.id)) {
        throw const CreditException(CreditError.obligationCancelled);
      }
      CustomerRepaymentRow? repayment;
      if (kind == DebtEventKind.repayment) {
        if (!cmd.moneyReturned) {
          throw const CreditException(CreditError.confirmationRequired);
        }
        repayment = await (_db.select(
          _db.customerRepayments,
        )..where((p) => p.eventId.equals(e.id))).getSingle();
        final refunds = await (_db.select(
          _db.customerRepaymentRefunds,
        )..where((f) => f.repaymentId.equals(repayment!.id))).get();
        if (refunds.isNotEmpty) {
          throw const CreditException(CreditError.repaymentRefunded);
        }
      }
      final now = _nowUtc();
      final nowMs = now.millisecondsSinceEpoch;
      final date = BusinessDate.of(now);
      final undoId = await _ledger.postUndo(
        original: e,
        kind: kind == DebtEventKind.repayment
            ? DebtEventKind.repaymentUndo
            : DebtEventKind.correctionUndo,
        operationId: cmd.operationId,
        payloadHash: hash,
        businessDate: date,
        nowMs: nowMs,
        reason: reason,
      );
      if (repayment != null) {
        await _ledger.refund(
          repaymentId: repayment.id,
          kind: 'undo',
          method: repayment.method,
          amountCentavos: repayment.amountCentavos,
          businessDate: date,
          nowMs: nowMs,
          eventId: undoId,
        );
      }
      return undoId;
    }),
  );

  static void _checkAmount(int amount) {
    if (amount <= 0) throw const CreditException(CreditError.invalidAmount);
    if (amount > SaleLimits.maxTotalCentavos) {
      throw const CreditException(CreditError.amountTooLarge);
    }
  }

  static String _reason(String raw) {
    final r = raw.trim();
    if (r.isEmpty) throw const CreditException(CreditError.reasonRequired);
    if (r.length > CustomerLimits.maxReason) {
      throw const CreditException(CreditError.textTooLong);
    }
    return r;
  }

  static void _checkExpected(List<Allocation> actual, List<Allocation> seen) {
    if (actual.length != seen.length) {
      throw const CreditException(CreditError.previewChanged);
    }
    for (var i = 0; i < actual.length; i++) {
      if (actual[i] != seen[i]) {
        throw const CreditException(CreditError.previewChanged);
      }
    }
  }
}
