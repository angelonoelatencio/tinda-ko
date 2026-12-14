import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../credit/data/customer_ledger.dart';
import '../../credit/domain/credit_models.dart';
import '../../inventory/data/inventory_ledger.dart';
import '../../inventory/domain/inventory_models.dart';
import '../domain/business_date.dart';
import '../domain/payment.dart';
import '../domain/sale_models.dart';
import '../domain/sale_quote.dart';
import '../domain/sale_records.dart';
import 'sales_catalog.dart';
import 'sales_integrity.dart';

/// The cart on this phone (one open draft per store).
class SaleDraft {
  const SaleDraft({
    required this.id,
    required this.operationId,
    required this.lines,
  });

  final String id;

  /// The checkout's idempotency key: stable until the sale is posted.
  final String operationId;
  final List<CartLine> lines;
}

/// "Bayaran": post the cart as a sale.
class CheckoutCommand {
  const CheckoutCommand({
    required this.operationId,
    required this.lines,
    required this.expectedTotalCentavos,
    required this.payment,
    this.draftId,
    this.zeroConfirmed = false,
    this.credit,
  });

  final String operationId;
  final List<CartLine> lines;

  /// "Ilista / Utang" (Day 5): the customer and the initial payment. When
  /// set, [payment] is ignored (the initial tender is in [credit]).
  final CreditInput? credit;

  /// The total the attendant saw; a different re-quote is refused.
  final int expectedTotalCentavos;
  final PaymentInput payment;
  final String? draftId;
  final bool zeroConfirmed;

  Object? get payload => {
    'l': [for (final l in lines) l.toCommandJson()],
    't': expectedTotalCentavos,
    'p': payment.toJson(),
    'z': zeroConfirmed,
    // Only credit checkouts carry the key, so a paid checkout keeps its
    // Day 4 hash (a retry across the upgrade still replays).
    if (credit != null) 'cr': credit!.toJson(),
  };
}

/// "Isauli ang Deposito": refund bottles of one earlier sale line.
class RefundCommand {
  const RefundCommand({
    required this.operationId,
    required this.saleLineId,
    required this.containers,
    required this.method,
    required this.bottlesReceived,
    required this.moneyGiven,
  });

  final String operationId;
  final String saleLineId;
  final int containers;
  final PaymentMethod method;

  /// The attendant has the empty bottles in hand.
  final bool bottlesReceived;

  /// The attendant gave the money back (cash, or their own GCash transfer).
  final bool moneyGiven;

  Object? get payload => {
    'line': saleLineId,
    'n': containers,
    'm': method.code,
  };
}

/// "Bawiin ang Benta" (full reversal of a sale) or the undo of a refund.
class ReversalCommand {
  const ReversalCommand({
    required this.operationId,
    required this.targetId,
    required this.reason,
    required this.goodsReturned,
    required this.moneyReturned,
  });

  final String operationId;

  /// The sale (or the refund) to undo.
  final String targetId;
  final String reason;

  /// Goods (and any empty bottles) physically back where they belong.
  final bool goodsReturned;

  /// Money physically back with whoever paid it.
  final bool moneyReturned;

  Object? payload(String kind) => {
    'k': kind,
    'id': targetId,
    'r': reason.trim(),
  };
}

/// "Ibalik ang Binili": a compensating return of a whole sale (Day 4.1).
class ReturnCommand {
  const ReturnCommand({
    required this.operationId,
    required this.saleId,
    required this.reason,
    required this.dispositions,
    required this.goodsHandled,
    required this.moneyReturned,
    this.depositsReviewed = false,
  });

  final String operationId;
  final String saleId;
  final String reason;

  /// For every stock pool the sale took from: back in stock or not.
  final Map<String, ReturnDisposition> dispositions;

  /// Goods are back in the store, or confirmed not recoverable (used
  /// services, consumed supplies, damaged goods).
  final bool goodsHandled;

  /// Money physically given back with the original method.
  final bool moneyReturned;

  /// The seller reviewed what happens to bottle deposits and empties.
  final bool depositsReviewed;

  Object? get payload => {
    'sale': saleId,
    'r': reason.trim(),
    'd': {
      for (final k in dispositions.keys.toList()..sort())
        k: dispositions[k]!.code,
    },
  };
}

/// The point of sale's ledger: drafts, checkout, deposit refunds and
/// reversals, history and daily totals.
///
/// Every posting runs under the app's [WriteLock] in **one** Drift
/// transaction: the sale (or refund/reversal) header and lines, payment,
/// deposit events, the inventory document and movements (through the
/// lock-free [InventoryLedger]), cached balances and outbox entries commit
/// together or not at all. Each posting is idempotent by operation ID.
class SalesRepository {
  SalesRepository(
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
       ),
       _credit = CustomerLedger(_db, _identity, outbox: outbox, uuid: uuid),
       catalog = SalesCatalog(_db, _identity.storeId);

  final AppDatabase _db;
  final LocalIdentity _identity;
  final WriteLock _lock;
  final Uuid _uuid;
  final DateTime Function() _clock;
  final SyncRecorder _sync;
  final InventoryLedger _ledger;
  final CustomerLedger _credit;
  final SalesCatalog catalog;

  String get _store => _identity.storeId;
  DateTime _nowUtc() => _clock().toUtc();

  static String _hash(String kind, Object? payload) => sha256
      .convert(utf8.encode(jsonEncode({'k': kind, 'p': payload})))
      .toString();

  // --------------------------------------------------------------------
  // Drafts (local only; no outbox)
  // --------------------------------------------------------------------

  /// The open cart, created empty when there is none.
  Future<SaleDraft> openDraft() => _lock.run(
    () => _db.transaction(() async {
      final open = await _openDraftRow();
      if (open != null) return _toDraft(open);
      final now = _nowUtc().millisecondsSinceEpoch;
      final id = _uuid.v4();
      final op = _uuid.v4();
      await _db
          .into(_db.saleDrafts)
          .insert(
            SaleDraftsCompanion.insert(
              id: id,
              storeId: _store,
              operationId: op,
              status: 'open',
              linesJson: '[]',
              createdAtUtc: now,
              updatedAtUtc: now,
            ),
          );
      return SaleDraft(id: id, operationId: op, lines: const []);
    }),
  );

  Future<SaleDraftRow?> _openDraftRow() =>
      (_db.select(_db.saleDrafts)
            ..where((d) => d.storeId.equals(_store) & d.status.equals('open')))
          .getSingleOrNull();

  static SaleDraft _toDraft(SaleDraftRow r) => SaleDraft(
    id: r.id,
    operationId: r.operationId,
    lines: [
      for (final j in jsonDecode(r.linesJson) as List)
        CartLine.fromJson((j as Map).cast<String, Object?>()),
    ],
  );

  /// Saves the cart lines of the open draft [draftId]. A completed or
  /// discarded draft is never changed.
  Future<void> saveDraft(String draftId, List<CartLine> lines) => _lock.run(
    () async {
      await (_db.update(_db.saleDrafts)..where(
            (d) =>
                d.id.equals(draftId) &
                d.storeId.equals(_store) &
                d.status.equals('open'),
          ))
          .write(
            SaleDraftsCompanion(
              linesJson: Value(jsonEncode([for (final l in lines) l.toJson()])),
              updatedAtUtc: Value(_nowUtc().millisecondsSinceEpoch),
            ),
          );
    },
  );

  /// Clears the cart: the draft is closed with no stock, money or outbox
  /// effect, and a new empty one (with a new operation ID) is opened.
  Future<SaleDraft> discardDraft(String draftId) async {
    await _lock.run(
      () =>
          (_db.update(_db.saleDrafts)..where(
                (d) =>
                    d.id.equals(draftId) &
                    d.storeId.equals(_store) &
                    d.status.equals('open'),
              ))
              .write(
                SaleDraftsCompanion(
                  status: const Value('discarded'),
                  updatedAtUtc: Value(_nowUtc().millisecondsSinceEpoch),
                ),
              ),
    );
    return openDraft();
  }

  // --------------------------------------------------------------------
  // Quote (read-only)
  // --------------------------------------------------------------------

  /// Prices [lines] against the current catalog and stock. Read-only.
  Future<SaleQuote> quote(List<CartLine> lines) async =>
      SaleQuote.build(lines, await catalog.load(lines.map((l) => l.variantId)));

  // --------------------------------------------------------------------
  // Checkout
  // --------------------------------------------------------------------

  /// Posts a sale atomically. A retry with the same operation ID and the
  /// same content returns the first result; different content is refused.
  Future<SaleResult> checkout(CheckoutCommand cmd) =>
      _lock.run(() => _db.transaction(() => _checkout(cmd)));

  Future<SaleResult> _checkout(CheckoutCommand cmd) async {
    final hash = _hash('sale', cmd.payload);
    final existing =
        await (_db.select(_db.sales)..where(
              (s) =>
                  s.storeId.equals(_store) &
                  s.operationId.equals(cmd.operationId),
            ))
            .getSingleOrNull();
    if (existing != null) {
      if (existing.payloadHash != hash) {
        throw const SaleException(SaleError.operationConflict);
      }
      final pay =
          await (_db.select(_db.salePayments)..where(
                (p) => p.saleId.equals(existing.id) & p.kind.equals('sale'),
              ))
              .getSingleOrNull();
      await _completeDraft(cmd.draftId, existing.id);
      return SaleResult(
        saleId: existing.id,
        receiptNumber: existing.receiptNumber,
        totalCentavos: existing.totalCentavos,
        changeCentavos: pay?.changeCentavos,
        creditCentavos: existing.creditCentavos,
        replayed: true,
      );
    }
    if (cmd.operationId.trim().isEmpty) {
      throw const SaleException(SaleError.operationConflict);
    }

    // Authoritative re-quote inside the transaction.
    final snapshot = await catalog.load(cmd.lines.map((l) => l.variantId));
    final quote = SaleQuote.build(cmd.lines, snapshot);
    if (quote.totalCentavos != cmd.expectedTotalCentavos) {
      throw const SaleException(SaleError.quoteChanged);
    }
    final now = _nowUtc();
    final nowMs = now.millisecondsSinceEpoch;
    final date = BusinessDate.of(now);

    // Money now: the whole total (paid sale), or the initial payment of a
    // credit sale (Day 5), validated before any write.
    final credit = cmd.credit;
    final _Settled payment;
    var financed = 0;
    if (credit == null) {
      final p = SettledPayment.settle(
        quote.totalCentavos,
        cmd.payment,
        zeroConfirmed: cmd.zeroConfirmed,
      );
      payment = _Settled(
        method: p.method.code,
        net: p.netCentavos,
        tendered: p.tenderedCentavos,
        change: p.changeCentavos,
        reference: p.reference,
      );
    } else {
      final customer = await _credit.activeCustomer(credit.customerId);
      if (credit.paidCentavos < 0) {
        throw const CreditException(CreditError.invalidAmount);
      }
      financed = quote.totalCentavos - credit.paidCentavos;
      if (financed <= 0) {
        throw const CreditException(CreditError.nothingToCredit);
      }
      if (credit.paidCentavos < quote.depositCentavos) {
        throw const CreditException(CreditError.depositMustBePaid);
      }
      if (!CreditMath.withinLimit(
        customer.balanceCentavos,
        financed,
        customer.creditLimitCentavos,
      )) {
        throw const CreditException(CreditError.creditLimitExceeded);
      }
      final due = credit.dueDate;
      if (due != null &&
          (!CreditMath.validDate(due) || due.compareTo(date) < 0)) {
        throw const CreditException(CreditError.invalidDate);
      }
      if (credit.paidCentavos == 0) {
        payment = const _Settled(method: 'credit', net: 0);
      } else {
        final input = credit.payment;
        if (input == null) {
          throw const CreditException(CreditError.invalidAmount);
        }
        final p = SettledApplied.settle(credit.paidCentavos, input);
        payment = _Settled(
          method: p.method.code,
          net: p.appliedCentavos,
          tendered: p.tenderedCentavos,
          change: p.changeCentavos,
          reference: p.reference,
        );
      }
    }

    // Stock: one sale document (issues in intent order, then empties).
    String? docId;
    final costs = <(int, int?), (int, int)>{};
    if (quote.intents.isNotEmpty || quote.receipts.isNotEmpty) {
      final PostResult posted;
      try {
        posted = await _ledger.postSaleStock(
          operationId: 'sale/${cmd.operationId}',
          type: InventoryDocType.sale,
          issues: [
            for (final t in quote.intents)
              SaleStockLine(
                itemId: t.itemId,
                quantity: t.quantity,
                variantId: t.variantId,
              ),
          ],
          receipts: [
            for (final r in quote.receipts)
              SaleStockLine(
                itemId: r.itemId,
                quantity: r.quantity,
                variantId: r.variantId,
              ),
          ],
          businessDate: date,
        );
      } on InventoryException catch (e) {
        throw _fromInventory(e);
      }
      docId = posted.documentId;
      final moves =
          await (_db.select(_db.inventoryMovements)
                ..where((m) => m.documentId.equals(docId!))
                ..orderBy([(m) => OrderingTerm.asc(m.lineNo)]))
              .get();
      for (final (k, t) in quote.intents.indexed) {
        final m = moves[k];
        final key = (t.lineIndex, t.addonIndex);
        final (v, u) = costs[key] ?? (0, 0);
        costs[key] = (v - m.valueDelta, u - m.unknownCostDelta);
      }
    }

    final receipt =
        (await _db
                .customSelect(
                  'SELECT COALESCE(MAX(receipt_number), 0) + 1 AS n '
                  'FROM sales WHERE store_id = ?',
                  variables: [Variable.withString(_store)],
                )
                .getSingle())
            .read<int>('n');
    final saleId = _uuid.v4();
    var costKnown = 0;
    var incomplete = false;
    for (final l in quote.lines) {
      for (final key in [
        (quote.lines.indexOf(l), null),
        for (var k = 0; k < l.addons.length; k++) (quote.lines.indexOf(l), k),
      ]) {
        final c = costs[key];
        if (c == null) {
          incomplete = true;
        } else {
          costKnown += c.$1;
          if (c.$2 > 0) incomplete = true;
        }
      }
    }
    await _db
        .into(_db.sales)
        .insert(
          SalesCompanion.insert(
            id: saleId,
            storeId: _store,
            deviceId: _identity.deviceId,
            operationId: cmd.operationId,
            payloadHash: hash,
            receiptNumber: receipt,
            businessDate: date,
            postedAtUtc: nowMs,
            merchandiseCentavos: quote.merchandiseCentavos,
            serviceCentavos: quote.serviceCentavos,
            chargeCentavos: quote.chargeCentavos,
            depositCentavos: quote.depositCentavos,
            totalCentavos: quote.totalCentavos,
            paymentMethod: payment.method,
            lineCount: quote.lines.length,
            costKnownCentavos: costKnown,
            costIncomplete: incomplete,
            inventoryDocumentId: Value(docId),
            customerId: Value(credit?.customerId),
            creditCentavos: Value(financed),
          ),
        );
    await _record(SyncEntityType.sale, saleId);

    var lineNo = 0;
    final depositLines = <(String, QuotedLine)>[];
    for (final (i, l) in quote.lines.indexed) {
      final itemId = _uuid.v4();
      final c = costs[(i, null)];
      await _insertLine(
        id: itemId,
        saleId: saleId,
        lineNo: ++lineNo,
        info: l.info,
        quantity: l.cart.quantity,
        unitPrice: l.unitPriceCentavos,
        amount: l.amountCentavos,
        serviceQuantity: l.info.quoted ? l.cart.serviceQuantity : null,
        cost: c,
        deposit: l,
      );
      if (l.containersCharged > 0) depositLines.add((itemId, l));
      for (final (k, a) in l.addons.indexed) {
        await _insertLine(
          id: _uuid.v4(),
          saleId: saleId,
          lineNo: ++lineNo,
          parentLineId: itemId,
          info: a.info,
          quantity: a.units,
          unitPrice: a.unitPriceCentavos,
          amount: a.amountCentavos,
          cost: costs[(i, k)],
        );
      }
    }
    for (final (lineId, l) in depositLines) {
      await _depositEvent(
        saleId: saleId,
        lineId: lineId,
        kind: 'collected',
        containers: l.containersCharged,
        amount: l.depositCentavos,
        date: date,
        now: nowMs,
      );
    }
    // No payment row for a credit sale with nothing paid now: credit is
    // not money.
    if (payment.method != 'credit') {
      await _payment(
        saleId: saleId,
        kind: 'sale',
        method: PaymentMethod.fromCode(payment.method),
        net: payment.net,
        tendered: payment.tendered,
        change: payment.change,
        reference: payment.reference,
        date: date,
        now: nowMs,
      );
    }
    if (credit != null) {
      await _credit.postObligation(
        customerId: credit.customerId,
        kind: DebtEventKind.saleCredit,
        amountCentavos: financed,
        operationId: 'sale/${cmd.operationId}',
        payloadHash: hash,
        businessDate: date,
        nowMs: nowMs,
        saleId: saleId,
        dueDate: credit.dueDate,
      );
    }
    await _completeDraft(cmd.draftId, saleId);
    return SaleResult(
      saleId: saleId,
      receiptNumber: receipt,
      totalCentavos: quote.totalCentavos,
      changeCentavos: payment.change,
      creditCentavos: financed,
    );
  }

  Future<void> _completeDraft(String? draftId, String saleId) async {
    if (draftId == null) return;
    await (_db.update(_db.saleDrafts)..where(
          (d) =>
              d.id.equals(draftId) &
              d.storeId.equals(_store) &
              d.status.equals('open'),
        ))
        .write(
          SaleDraftsCompanion(
            status: const Value('completed'),
            saleId: Value(saleId),
            updatedAtUtc: Value(_nowUtc().millisecondsSinceEpoch),
          ),
        );
  }

  static SaleException _fromInventory(InventoryException e) =>
      SaleException(switch (e.code) {
        InventoryError.insufficientStock => SaleError.insufficientStock,
        InventoryError.reversalUnsafe => SaleError.reversalUnsafe,
        InventoryError.alreadyReversed => SaleError.alreadyReversed,
        InventoryError.operationConflict => SaleError.operationConflict,
        InventoryError.tooLarge => SaleError.amountTooLarge,
        _ => SaleError.stockSetupNeeded,
      });

  Future<void> _insertLine({
    required String id,
    required String saleId,
    required int lineNo,
    required SellableInfo info,
    required int quantity,
    required int unitPrice,
    required int amount,
    String? parentLineId,
    int? serviceQuantity,
    (int, int)? cost,
    QuotedLine? deposit,
  }) async {
    final hasDeposit = deposit != null && deposit.containersRequired > 0;
    await _db
        .into(_db.saleLines)
        .insert(
          SaleLinesCompanion.insert(
            id: id,
            storeId: _store,
            saleId: saleId,
            lineNo: lineNo,
            role: parentLineId == null ? 'item' : 'addon',
            parentLineId: Value(parentLineId),
            variantId: info.variantId,
            productId: info.productId,
            productName: info.productName,
            variantLabel: info.variantLabel,
            sku: info.sku,
            barcode: Value(info.barcode),
            kind: info.kind.code,
            chargeClass: Value(info.chargeClass?.code),
            quantity: quantity,
            pricingMode: Value(info.pricing?.mode.code),
            serviceQuantity: Value(serviceQuantity),
            unitPriceCentavos: unitPrice,
            amountCentavos: amount,
            depositRuleId: Value(hasDeposit ? info.deposit!.id : null),
            containerItemId: Value(hasDeposit ? info.container!.itemId : null),
            containerLabel: Value(
              hasDeposit ? info.deposit!.containerLabel : null,
            ),
            depositRateCentavos: Value(
              hasDeposit ? deposit.depositRateCentavos : 0,
            ),
            containersRequired: Value(
              hasDeposit ? deposit.containersRequired : 0,
            ),
            emptiesAccepted: Value(hasDeposit ? deposit.emptiesAccepted : 0),
            containersCharged: Value(
              hasDeposit ? deposit.containersCharged : 0,
            ),
            depositCentavos: Value(hasDeposit ? deposit.depositCentavos : 0),
            costKnownCentavos: Value(cost?.$1 ?? 0),
            costUnknownQuantity: Value(cost?.$2 ?? 0),
            costRecorded: cost != null,
          ),
        );
    await _record(SyncEntityType.saleLine, id);
  }

  Future<void> _depositEvent({
    required String saleId,
    required String lineId,
    required String kind,
    required int containers,
    required int amount,
    required String date,
    required int now,
    String? refundId,
    String? reversalId,
    String? returnId,
  }) async {
    final id = _uuid.v4();
    await _db
        .into(_db.depositEvents)
        .insert(
          DepositEventsCompanion.insert(
            id: id,
            storeId: _store,
            saleId: saleId,
            saleLineId: lineId,
            kind: kind,
            refundId: Value(refundId),
            reversalId: Value(reversalId),
            returnId: Value(returnId),
            containers: containers,
            amountCentavos: amount,
            businessDate: date,
            postedAtUtc: now,
          ),
        );
    await _record(SyncEntityType.depositEvent, id);
  }

  Future<void> _payment({
    required String saleId,
    required String kind,
    required PaymentMethod method,
    required int net,
    required String date,
    required int now,
    int? tendered,
    int? change,
    String? reference,
    String? refundId,
    String? reversalId,
    String? returnId,
  }) async {
    final id = _uuid.v4();
    await _db
        .into(_db.salePayments)
        .insert(
          SalePaymentsCompanion.insert(
            id: id,
            storeId: _store,
            saleId: saleId,
            kind: kind,
            refundId: Value(refundId),
            reversalId: Value(reversalId),
            returnId: Value(returnId),
            method: method.code,
            tenderedCentavos: Value(tendered),
            changeCentavos: Value(change),
            netCentavos: net,
            reference: Value(reference),
            businessDate: date,
            postedAtUtc: now,
          ),
        );
    await _record(SyncEntityType.salePayment, id);
  }

  // --------------------------------------------------------------------
  // Deposit refunds
  // --------------------------------------------------------------------

  /// Refunds [RefundCommand.containers] bottles of one sale line at the
  /// line's original rate: empties in, deposit liability down, money out,
  /// atomically. Partial refunds are allowed; never more than remains.
  Future<String> refundDeposit(RefundCommand cmd) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('refund', cmd.payload);
      final existing =
          await (_db.select(_db.depositRefunds)..where(
                (r) =>
                    r.storeId.equals(_store) &
                    r.operationId.equals(cmd.operationId),
              ))
              .getSingleOrNull();
      if (existing != null) {
        if (existing.payloadHash != hash) {
          throw const SaleException(SaleError.operationConflict);
        }
        return existing.id;
      }
      if (!cmd.bottlesReceived || !cmd.moneyGiven) {
        throw const SaleException(SaleError.confirmationRequired);
      }
      final line =
          await (_db.select(_db.saleLines)..where(
                (l) => l.id.equals(cmd.saleLineId) & l.storeId.equals(_store),
              ))
              .getSingleOrNull();
      if (line == null) throw const SaleException(SaleError.notFound);
      if (line.containersCharged == 0 || line.containerItemId == null) {
        throw const SaleException(SaleError.nothingToRefund);
      }
      await _checkNotCancelled(line.saleId);
      final remaining = await _refundable(line);
      if (cmd.containers < 1) {
        throw const SaleException(SaleError.invalidQuantity);
      }
      if (cmd.containers > remaining) {
        throw const SaleException(SaleError.refundExceedsRemaining);
      }
      final amount = cmd.containers * line.depositRateCentavos;
      final now = _nowUtc();
      final nowMs = now.millisecondsSinceEpoch;
      final date = BusinessDate.of(now);
      final PostResult doc;
      try {
        doc = await _ledger.postSaleStock(
          operationId: 'refund/${cmd.operationId}',
          type: InventoryDocType.depositRefund,
          issues: const [],
          receipts: [
            SaleStockLine(
              itemId: line.containerItemId!,
              quantity: cmd.containers,
              variantId: line.variantId,
            ),
          ],
          businessDate: date,
        );
      } on InventoryException {
        throw SaleException(
          SaleError.depositSetupNeeded,
          itemName: line.containerLabel,
        );
      }
      final id = _uuid.v4();
      await _db
          .into(_db.depositRefunds)
          .insert(
            DepositRefundsCompanion.insert(
              id: id,
              storeId: _store,
              deviceId: _identity.deviceId,
              operationId: cmd.operationId,
              payloadHash: hash,
              saleId: line.saleId,
              saleLineId: line.id,
              containers: cmd.containers,
              rateCentavos: line.depositRateCentavos,
              amountCentavos: amount,
              paymentMethod: cmd.method.code,
              businessDate: date,
              postedAtUtc: nowMs,
              inventoryDocumentId: doc.documentId,
            ),
          );
      await _record(SyncEntityType.depositRefund, id);
      await _depositEvent(
        saleId: line.saleId,
        lineId: line.id,
        kind: 'refunded',
        containers: -cmd.containers,
        amount: -amount,
        date: date,
        now: nowMs,
        refundId: id,
      );
      await _payment(
        saleId: line.saleId,
        kind: 'deposit_refund',
        method: cmd.method,
        net: -amount,
        date: date,
        now: nowMs,
        refundId: id,
      );
      return id;
    }),
  );

  Future<bool> _saleReversed(String saleId) async =>
      await (_db.select(
        _db.saleReversals,
      )..where((r) => r.saleId.equals(saleId))).getSingleOrNull() !=
      null;

  /// Bottles of [line] still refundable: charged minus refunds in effect.
  Future<int> _refundable(SaleLineRow line) async {
    final r = await _db
        .customSelect(
          'SELECT COALESCE(SUM(d.containers), 0) AS n FROM deposit_refunds d '
          'WHERE d.sale_line_id = ? AND NOT EXISTS (SELECT 1 FROM '
          'sale_reversals r WHERE r.refund_id = d.id)',
          variables: [Variable.withString(line.id)],
        )
        .getSingle();
    return line.containersCharged - r.read<int>('n');
  }

  // --------------------------------------------------------------------
  // Reversals
  // --------------------------------------------------------------------

  /// Fully reverses a sale on today's business date: stock back exactly
  /// (refused when it has moved since), deposit liability undone, money
  /// returned with the original method. Refunds must be undone first.
  Future<String> reverseSale(ReversalCommand cmd) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('reverse_sale', cmd.payload('sale'));
      final replay = await _replayReversal(cmd.operationId, hash);
      if (replay != null) return replay;
      final reason = _checkReversal(cmd);
      final sale =
          await (_db.select(_db.sales)..where(
                (s) => s.id.equals(cmd.targetId) & s.storeId.equals(_store),
              ))
              .getSingleOrNull();
      if (sale == null) throw const SaleException(SaleError.notFound);
      await _checkNotCancelled(sale.id);
      final activeRefunds = await _db
          .customSelect(
            'SELECT 1 FROM deposit_refunds d WHERE d.sale_id = ? AND NOT '
            'EXISTS (SELECT 1 FROM sale_reversals r WHERE r.refund_id = d.id) '
            'LIMIT 1',
            variables: [Variable.withString(sale.id)],
          )
          .getSingleOrNull();
      if (activeRefunds != null) {
        throw const SaleException(SaleError.hasRefunds);
      }
      final credit = await _creditPlan(sale);
      final now = _nowUtc();
      final nowMs = now.millisecondsSinceEpoch;
      final date = BusinessDate.of(now);
      String? docId;
      if (sale.inventoryDocumentId != null) {
        try {
          docId = (await _ledger.reverse(
            operationId: 'reverse-sale/${cmd.operationId}',
            documentId: sale.inventoryDocumentId!,
            fromSales: true,
          )).documentId;
        } on InventoryException catch (e) {
          throw _fromInventory(e);
        }
      }
      final id = _uuid.v4();
      await _db
          .into(_db.saleReversals)
          .insert(
            SaleReversalsCompanion.insert(
              id: id,
              storeId: _store,
              deviceId: _identity.deviceId,
              operationId: cmd.operationId,
              payloadHash: hash,
              saleId: Value(sale.id),
              reason: reason,
              merchandiseCentavos: sale.merchandiseCentavos,
              serviceCentavos: sale.serviceCentavos,
              chargeCentavos: sale.chargeCentavos,
              depositCentavos: sale.depositCentavos,
              totalCentavos: sale.totalCentavos,
              paymentMethod: sale.paymentMethod,
              businessDate: date,
              postedAtUtc: nowMs,
              inventoryDocumentId: Value(docId),
              paidRefundCentavos: Value(
                sale.totalCentavos - sale.creditCentavos,
              ),
              repaymentRefundCentavos: Value(credit?.repaidCentavos ?? 0),
              creditCancelledCentavos: Value(credit?.outstandingCentavos ?? 0),
            ),
          );
      await _record(SyncEntityType.saleReversal, id);
      final depositLines =
          await (_db.select(_db.saleLines)
                ..where(
                  (l) =>
                      l.saleId.equals(sale.id) &
                      l.containersCharged.isBiggerThanValue(0),
                )
                ..orderBy([(l) => OrderingTerm.asc(l.lineNo)]))
              .get();
      for (final l in depositLines) {
        await _depositEvent(
          saleId: sale.id,
          lineId: l.id,
          kind: 'sale_reversed',
          containers: -l.containersCharged,
          amount: -l.depositCentavos,
          date: date,
          now: nowMs,
          reversalId: id,
        );
      }
      // Only money actually paid at checkout goes back here; nothing for
      // a credit sale with no initial payment.
      if (sale.paymentMethod != 'credit') {
        await _payment(
          saleId: sale.id,
          kind: 'sale_reversal',
          method: PaymentMethod.fromCode(sale.paymentMethod),
          net: sale.creditCentavos - sale.totalCentavos,
          date: date,
          now: nowMs,
          reversalId: id,
        );
      }
      if (credit != null) {
        await _credit.cancelSale(
          plan: credit,
          saleId: sale.id,
          operationId: 'reverse-sale/${cmd.operationId}',
          payloadHash: hash,
          businessDate: date,
          nowMs: nowMs,
          reversalId: id,
        );
      }
      return id;
    }),
  );

  /// Undoes one deposit refund exactly: the empties leave again (refused
  /// when that stock has moved since), the liability returns and the
  /// customer pays the refund back.
  Future<String> reverseRefund(ReversalCommand cmd) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('reverse_refund', cmd.payload('refund'));
      final replay = await _replayReversal(cmd.operationId, hash);
      if (replay != null) return replay;
      final reason = _checkReversal(cmd);
      final refund =
          await (_db.select(_db.depositRefunds)..where(
                (r) => r.id.equals(cmd.targetId) & r.storeId.equals(_store),
              ))
              .getSingleOrNull();
      if (refund == null) throw const SaleException(SaleError.notFound);
      final already = await (_db.select(
        _db.saleReversals,
      )..where((r) => r.refundId.equals(refund.id))).getSingleOrNull();
      if (already != null) {
        throw const SaleException(SaleError.alreadyReversed);
      }
      final now = _nowUtc();
      final nowMs = now.millisecondsSinceEpoch;
      final date = BusinessDate.of(now);
      final String docId;
      try {
        docId = (await _ledger.reverse(
          operationId: 'reverse-refund/${cmd.operationId}',
          documentId: refund.inventoryDocumentId,
          fromSales: true,
        )).documentId;
      } on InventoryException catch (e) {
        throw _fromInventory(e);
      }
      final id = _uuid.v4();
      await _db
          .into(_db.saleReversals)
          .insert(
            SaleReversalsCompanion.insert(
              id: id,
              storeId: _store,
              deviceId: _identity.deviceId,
              operationId: cmd.operationId,
              payloadHash: hash,
              refundId: Value(refund.id),
              reason: reason,
              merchandiseCentavos: 0,
              serviceCentavos: 0,
              chargeCentavos: 0,
              depositCentavos: refund.amountCentavos,
              totalCentavos: refund.amountCentavos,
              paymentMethod: refund.paymentMethod,
              businessDate: date,
              postedAtUtc: nowMs,
              inventoryDocumentId: Value(docId),
              paidRefundCentavos: Value(refund.amountCentavos),
            ),
          );
      await _record(SyncEntityType.saleReversal, id);
      await _depositEvent(
        saleId: refund.saleId,
        lineId: refund.saleLineId,
        kind: 'refund_reversed',
        containers: refund.containers,
        amount: refund.amountCentavos,
        date: date,
        now: nowMs,
        reversalId: id,
      );
      await _payment(
        saleId: refund.saleId,
        kind: 'refund_reversal',
        method: PaymentMethod.fromCode(refund.paymentMethod),
        net: refund.amountCentavos,
        date: date,
        now: nowMs,
        reversalId: id,
      );
      return id;
    }),
  );

  // --------------------------------------------------------------------
  // Compensating returns (Day 4.1)
  // --------------------------------------------------------------------

  Future<bool> _saleReturned(String saleId) async =>
      await (_db.select(
        _db.saleReturns,
      )..where((r) => r.saleId.equals(saleId))).getSingleOrNull() !=
      null;

  /// Refuses when the sale was already reversed or returned: one
  /// cancellation per sale, whichever path. Runs inside the posting
  /// transaction under the write lock, so two attempts serialize.
  Future<void> _checkNotCancelled(String saleId) async {
    if (await _saleReversed(saleId)) {
      throw const SaleException(SaleError.alreadyReversed);
    }
    if (await _saleReturned(saleId)) {
      throw const SaleException(SaleError.alreadyReturned);
    }
  }

  Future<bool> _hasActiveRefunds(String saleId) async =>
      await _db
          .customSelect(
            'SELECT 1 FROM deposit_refunds d WHERE d.sale_id = ? AND NOT '
            'EXISTS (SELECT 1 FROM sale_reversals r WHERE r.refund_id = d.id) '
            'LIMIT 1',
            variables: [Variable.withString(saleId)],
          )
          .getSingleOrNull() !=
      null;

  /// The sale's stock movements with their pools, in posting order.
  Future<List<(InventoryMovementRow, InventoryItemRow?, String)>> _saleMoves(
    String documentId,
  ) async {
    final moves =
        await (_db.select(_db.inventoryMovements)
              ..where((m) => m.documentId.equals(documentId))
              ..orderBy([(m) => OrderingTerm.asc(m.lineNo)]))
            .get();
    return [
      for (final m in moves)
        await () async {
          final item =
              await (_db.select(_db.inventoryItems)..where(
                    (i) =>
                        i.id.equals(m.itemId) &
                        i.storeId.equals(_store) &
                        i.deletedAtUtc.isNull(),
                  ))
                  .getSingleOrNull();
          return (m, item, await _poolName(m.itemId));
        }(),
    ];
  }

  Future<String> _poolName(String itemId) async {
    final r = await _db
        .customSelect(
          'SELECT COALESCE(i.label, p.name, \'\') AS n FROM inventory_items i '
          'LEFT JOIN products p ON p.id = i.product_id WHERE i.id = ?',
          variables: [Variable.withString(itemId)],
        )
        .getSingleOrNull();
    return r?.read<String>('n') ?? '';
  }

  /// Can the exact reversal still run (no later movement on any pool)?
  Future<bool> _exactReversalSafe(String documentId) async =>
      await _db
          .customSelect(
            'SELECT 1 FROM inventory_movements m WHERE m.document_id = ?1 '
            'AND EXISTS (SELECT 1 FROM inventory_movements n WHERE '
            'n.item_id = m.item_id AND n.sequence > m.sequence) LIMIT 1',
            variables: [Variable.withString(documentId)],
          )
          .getSingleOrNull() ==
      null;

  /// What a return of [saleId] would involve; never writes.
  Future<ReturnPlan> returnPlan(String saleId) async {
    final sale =
        await (_db.select(_db.sales)
              ..where((s) => s.id.equals(saleId) & s.storeId.equals(_store)))
            .getSingleOrNull();
    if (sale == null) throw const SaleException(SaleError.notFound);
    ReturnBlock? block;
    String? blockItem;
    final credit = sale.creditCentavos > 0
        ? await _credit.cancelPlan(saleId)
        : null;
    if (await _saleReversed(saleId) || await _saleReturned(saleId)) {
      block = ReturnBlock.cancelled;
    } else if (await _hasActiveRefunds(saleId)) {
      block = ReturnBlock.activeRefunds;
    } else if (credit != null && credit.noncashCentavos > 0) {
      block = ReturnBlock.noncashCredit;
    }
    final stock = <String, ReturnStockItem>{};
    final empties = <String, ReturnEmpties>{};
    var exact = block == null;
    if (sale.inventoryDocumentId != null) {
      exact = exact && await _exactReversalSafe(sale.inventoryDocumentId!);
      for (final (m, item, name) in await _saleMoves(
        sale.inventoryDocumentId!,
      )) {
        if (item == null || !item.active) {
          block ??= ReturnBlock.missingStock;
          blockItem ??= name;
        }
        if (m.quantityDelta < 0) {
          final s = stock[m.itemId];
          stock[m.itemId] = ReturnStockItem(
            itemId: m.itemId,
            name: name,
            quantity: (s?.quantity ?? 0) - m.quantityDelta,
            valueCentavos: (s?.valueCentavos ?? 0) - m.valueDelta,
            unknownQuantity: (s?.unknownQuantity ?? 0) - m.unknownCostDelta,
            canRestock: item?.itemKind != 'supply',
            dimension: item?.dimension ?? 'count',
          );
        } else {
          final onHand = item == null
              ? 0
              : (await (_db.select(
                      _db.inventoryBalances,
                    )..where((b) => b.itemId.equals(m.itemId))).getSingle())
                    .quantity;
          final e = empties[m.itemId];
          empties[m.itemId] = ReturnEmpties(
            itemId: m.itemId,
            name: name,
            quantity: (e?.quantity ?? 0) + m.quantityDelta,
            onHand: onHand,
          );
        }
      }
      for (final e in empties.values) {
        if (!e.enough || stock.containsKey(e.itemId)) {
          block ??= ReturnBlock.notEnoughEmpties;
          blockItem ??= e.name;
        }
      }
    }
    return ReturnPlan(
      saleId: sale.id,
      receiptNumber: sale.receiptNumber,
      totalCentavos: sale.totalCentavos,
      depositCentavos: sale.depositCentavos,
      paymentMethod: sale.paymentMethod,
      stock: stock.values.toList(),
      empties: empties.values.toList(),
      exactReversalPossible: exact,
      block: block,
      blockItem: blockItem,
      credit: credit == null
          ? null
          : CreditRefundPlan(
              customerId: credit.customerId,
              paidCentavos: sale.totalCentavos - sale.creditCentavos,
              creditCentavos: credit.creditCentavos,
              outstandingCentavos: credit.outstandingCentavos,
              noncashCentavos: credit.noncashCentavos,
              repayments: [
                for (final r in credit.repayments)
                  (
                    method: PaymentMethod.fromCode(r.method),
                    amountCentavos: r.amountCentavos,
                    businessDate: r.businessDate,
                  ),
              ],
            ),
    );
  }

  /// Returns a whole sale with a compensating entry dated today (Manila),
  /// for when the exact reversal is unsafe because stock moved since.
  ///
  /// One transaction under the write lock: cancellation check, stock back
  /// at the original cost (or recorded as not recoverable), empties back
  /// to the customer, deposit liability cancelled, money out with the
  /// original method, outbox. The original sale is never changed.
  Future<String> returnSale(ReturnCommand cmd) => _lock.run(
    () => _db.transaction(() async {
      final hash = _hash('return_sale', cmd.payload);
      if (cmd.operationId.trim().isEmpty) {
        throw const SaleException(SaleError.operationConflict);
      }
      final existing =
          await (_db.select(_db.saleReturns)..where(
                (r) =>
                    r.storeId.equals(_store) &
                    r.operationId.equals(cmd.operationId),
              ))
              .getSingleOrNull();
      if (existing != null) {
        if (existing.payloadHash != hash) {
          throw const SaleException(SaleError.operationConflict);
        }
        return existing.id;
      }
      final reason = cmd.reason.trim();
      if (reason.isEmpty) throw const SaleException(SaleError.reasonRequired);
      if (reason.length > 200) {
        throw const SaleException(SaleError.textTooLong);
      }
      if (!cmd.goodsHandled || !cmd.moneyReturned) {
        throw const SaleException(SaleError.confirmationRequired);
      }
      final plan = await returnPlan(cmd.saleId);
      switch (plan.block) {
        case ReturnBlock.cancelled:
          await _checkNotCancelled(cmd.saleId);
        case ReturnBlock.activeRefunds:
          throw const SaleException(SaleError.hasRefunds);
        case ReturnBlock.missingStock:
          throw SaleException(
            SaleError.stockSetupNeeded,
            itemName: plan.blockItem,
          );
        case ReturnBlock.notEnoughEmpties:
          throw SaleException(
            SaleError.returnUnsupported,
            itemName: plan.blockItem,
          );
        case ReturnBlock.noncashCredit:
          throw const CreditException(CreditError.noncashBlocksCancel);
        case null:
          break;
      }
      if (plan.hasDeposits && !cmd.depositsReviewed) {
        throw const SaleException(SaleError.confirmationRequired);
      }
      for (final s in plan.stock) {
        final d = cmd.dispositions[s.itemId];
        if (d == null) {
          throw SaleException(SaleError.dispositionRequired, itemName: s.name);
        }
        if (d == ReturnDisposition.restock && !s.canRestock) {
          throw SaleException(SaleError.cannotRestock, itemName: s.name);
        }
      }
      if (cmd.dispositions.keys.any(
        (k) => !plan.stock.any((s) => s.itemId == k),
      )) {
        throw const SaleException(SaleError.operationConflict);
      }
      final sale = await (_db.select(
        _db.sales,
      )..where((s) => s.id.equals(cmd.saleId))).getSingle();
      final credit = await _creditPlan(sale);
      final now = _nowUtc();
      final nowMs = now.millisecondsSinceEpoch;
      final date = BusinessDate.of(now);

      // Stock: one return document, one movement per stock-changing
      // original movement, in the original order.
      final moves = sale.inventoryDocumentId == null
          ? const <(InventoryMovementRow, InventoryItemRow?, String)>[]
          : await _saleMoves(sale.inventoryDocumentId!);
      final stockLines = <ReturnStockLine>[];
      for (final (m, _, _) in moves) {
        if (m.quantityDelta > 0) {
          stockLines.add(
            ReturnStockLine.issue(
              itemId: m.itemId,
              quantity: m.quantityDelta,
              variantId: m.variantId,
            ),
          );
        } else if (cmd.dispositions[m.itemId] == ReturnDisposition.restock) {
          stockLines.add(
            ReturnStockLine.restock(
              itemId: m.itemId,
              quantity: -m.quantityDelta,
              valueCentavos: -m.valueDelta,
              unknownQuantity: -m.unknownCostDelta,
              variantId: m.variantId,
              sourcePerUnit: m.sourcePerUnit,
            ),
          );
        }
      }
      String? docId;
      var newMoves = const <InventoryMovementRow>[];
      if (stockLines.isNotEmpty) {
        try {
          docId = (await _ledger.postSaleReturnStock(
            operationId: 'return/${cmd.operationId}',
            saleDocumentId: sale.inventoryDocumentId!,
            lines: stockLines,
            businessDate: date,
          )).documentId;
        } on InventoryException catch (e) {
          throw switch (e.code) {
            InventoryError.insufficientStock => const SaleException(
              SaleError.returnUnsupported,
            ),
            _ => _fromInventory(e),
          };
        }
        newMoves =
            await (_db.select(_db.inventoryMovements)
                  ..where((m) => m.documentId.equals(docId!))
                  ..orderBy([(m) => OrderingTerm.asc(m.lineNo)]))
                .get();
      }

      var original = 0;
      var recovered = 0;
      var unrecovered = 0;
      final id = _uuid.v4();
      await _db
          .into(_db.saleReturns)
          .insert(
            SaleReturnsCompanion.insert(
              id: id,
              storeId: _store,
              deviceId: _identity.deviceId,
              operationId: cmd.operationId,
              payloadHash: hash,
              saleId: sale.id,
              reason: reason,
              merchandiseCentavos: sale.merchandiseCentavos,
              serviceCentavos: sale.serviceCentavos,
              chargeCentavos: sale.chargeCentavos,
              depositCentavos: sale.depositCentavos,
              totalCentavos: sale.totalCentavos,
              paymentMethod: sale.paymentMethod,
              originalCostCentavos: 0,
              recoveredCostCentavos: 0,
              unrecoveredCostCentavos: 0,
              costIncomplete: sale.costIncomplete,
              businessDate: date,
              postedAtUtc: nowMs,
              inventoryDocumentId: Value(docId),
              paidRefundCentavos: Value(
                sale.totalCentavos - sale.creditCentavos,
              ),
              repaymentRefundCentavos: Value(credit?.repaidCentavos ?? 0),
              creditCancelledCentavos: Value(credit?.outstandingCentavos ?? 0),
            ),
          );
      final lineIds = <String>[];
      var k = 0;
      for (final (n, (m, _, _)) in moves.indexed) {
        final String disposition;
        InventoryMovementRow? out;
        if (m.quantityDelta > 0) {
          disposition = 'empties_back';
          out = newMoves[k++];
        } else if (cmd.dispositions[m.itemId] == ReturnDisposition.restock) {
          disposition = 'restock';
          out = newMoves[k++];
        } else {
          disposition = 'not_recoverable';
        }
        final issued = m.quantityDelta < 0;
        final value = issued ? -m.valueDelta : 0;
        final unknown = issued ? -m.unknownCostDelta : m.unknownCostDelta;
        if (issued) {
          original += value;
          if (disposition == 'restock') {
            recovered += value;
          } else {
            unrecovered += value;
          }
        }
        final lineId = _uuid.v4();
        lineIds.add(lineId);
        await _db
            .into(_db.saleReturnLines)
            .insert(
              SaleReturnLinesCompanion.insert(
                id: lineId,
                storeId: _store,
                returnId: id,
                lineNo: n + 1,
                movementId: m.id,
                itemId: m.itemId,
                disposition: disposition,
                quantity: m.quantityDelta.abs(),
                originalValueCentavos: value,
                originalUnknownQuantity: issued ? unknown : 0,
                stockQuantityDelta: out?.quantityDelta ?? 0,
                stockValueDelta: out?.valueDelta ?? 0,
                stockUnknownDelta: out?.unknownCostDelta ?? 0,
                unrecoveredValueCentavos: disposition == 'not_recoverable'
                    ? value
                    : 0,
                unrecoveredUnknownQuantity: disposition == 'not_recoverable'
                    ? unknown
                    : 0,
                returnMovementId: Value(out?.id),
              ),
            );
      }
      await (_db.update(_db.saleReturns)..where((r) => r.id.equals(id))).write(
        SaleReturnsCompanion(
          originalCostCentavos: Value(original),
          recoveredCostCentavos: Value(recovered),
          unrecoveredCostCentavos: Value(unrecovered),
        ),
      );
      await _record(SyncEntityType.saleReturn, id);
      for (final l in lineIds) {
        await _record(SyncEntityType.saleReturnLine, l);
      }
      // Deposit liability still outstanding on each line is cancelled.
      final depositLines =
          await (_db.select(_db.saleLines)
                ..where(
                  (l) =>
                      l.saleId.equals(sale.id) &
                      l.containersCharged.isBiggerThanValue(0),
                )
                ..orderBy([(l) => OrderingTerm.asc(l.lineNo)]))
              .get();
      for (final l in depositLines) {
        final owed =
            (await _db
                    .customSelect(
                      'SELECT COALESCE(SUM(containers), 0) AS n FROM '
                      'deposit_events WHERE sale_line_id = ?',
                      variables: [Variable.withString(l.id)],
                    )
                    .getSingle())
                .read<int>('n');
        if (owed == 0) continue;
        await _depositEvent(
          saleId: sale.id,
          lineId: l.id,
          kind: 'sale_returned',
          containers: -owed,
          amount: -owed * l.depositRateCentavos,
          date: date,
          now: nowMs,
          returnId: id,
        );
      }
      // Only money actually received goes back: the initial payment here,
      // repayments applied to the sale through the palista refunds below.
      if (sale.totalCentavos - sale.creditCentavos > 0) {
        await _payment(
          saleId: sale.id,
          kind: 'sale_return',
          method: PaymentMethod.fromCode(sale.paymentMethod),
          net: sale.creditCentavos - sale.totalCentavos,
          date: date,
          now: nowMs,
          returnId: id,
        );
      }
      if (credit != null) {
        await _credit.cancelSale(
          plan: credit,
          saleId: sale.id,
          operationId: 'return/${cmd.operationId}',
          payloadHash: hash,
          businessDate: date,
          nowMs: nowMs,
          returnId: id,
        );
      }
      return id;
    }),
  );

  /// The palista side of cancelling [sale] (null for a paid sale), checked
  /// against `total = paid + repaid + noncash + still owed`. Refused while
  /// a downward correction is still applied to the sale.
  Future<CreditCancelPlan?> _creditPlan(SaleRow sale) async {
    if (sale.creditCentavos == 0) return null;
    final plan = await _credit.cancelPlan(sale.id);
    if (plan == null) throw const CreditException(CreditError.notFound);
    if (plan.noncashCentavos > 0) {
      throw const CreditException(CreditError.noncashBlocksCancel);
    }
    if (!CreditMath.cancellationBalanced(
      totalCentavos: sale.totalCentavos,
      paidCentavos: sale.totalCentavos - sale.creditCentavos,
      repaidCentavos: plan.repaidCentavos,
      noncashCentavos: plan.noncashCentavos,
      outstandingCentavos: plan.outstandingCentavos,
    )) {
      throw StateError('Credit sale ${sale.id} does not balance');
    }
    return plan;
  }

  Future<String?> _replayReversal(String operationId, String hash) async {
    if (operationId.trim().isEmpty) {
      throw const SaleException(SaleError.operationConflict);
    }
    final existing =
        await (_db.select(_db.saleReversals)..where(
              (r) =>
                  r.storeId.equals(_store) & r.operationId.equals(operationId),
            ))
            .getSingleOrNull();
    if (existing == null) return null;
    if (existing.payloadHash != hash) {
      throw const SaleException(SaleError.operationConflict);
    }
    return existing.id;
  }

  static String _checkReversal(ReversalCommand cmd) {
    final reason = cmd.reason.trim();
    if (reason.isEmpty) throw const SaleException(SaleError.reasonRequired);
    if (reason.length > 200) throw const SaleException(SaleError.textTooLong);
    if (!cmd.goodsReturned || !cmd.moneyReturned) {
      throw const SaleException(SaleError.confirmationRequired);
    }
    return reason;
  }

  // --------------------------------------------------------------------
  // Queries
  // --------------------------------------------------------------------

  static const _summarySql = '''
SELECT s.id, s.receipt_number, s.business_date, s.posted_at_utc,
  s.total_centavos, s.payment_method, s.line_count,
  (SELECT l.product_name || ' · ' || l.variant_label FROM sale_lines l
    WHERE l.sale_id = s.id ORDER BY l.line_no LIMIT 1) AS first_item,
  EXISTS (SELECT 1 FROM sale_reversals r WHERE r.sale_id = s.id) AS reversed,
  EXISTS (SELECT 1 FROM sale_returns x WHERE x.sale_id = s.id) AS returned,
  (SELECT COUNT(*) FROM deposit_refunds d WHERE d.sale_id = s.id AND NOT EXISTS
    (SELECT 1 FROM sale_reversals r WHERE r.refund_id = d.id)) AS refunds,
  s.credit_centavos,
  COALESCE((SELECT o.amount_centavos - COALESCE((SELECT SUM(a.amount_centavos)
    FROM customer_debt_allocations a WHERE a.obligation_id = o.id), 0)
    FROM customer_debt_obligations o WHERE o.sale_id = s.id), 0) AS outstanding,
  (SELECT c.display_name FROM customers c WHERE c.id = s.customer_id)
    AS customer_name
FROM sales s WHERE s.store_id = ?1
  AND (?2 IS NULL OR s.business_date = ?2)
  AND (?3 IS NULL OR s.payment_method = ?3)
  AND (?8 = 0 OR s.credit_centavos > 0)
  AND (?4 = '' OR s.receipt_number = ?5 OR EXISTS (SELECT 1 FROM sale_lines l
    WHERE l.sale_id = s.id AND (lower(l.product_name) LIKE ?6 ESCAPE '\\'
    OR lower(l.variant_label) LIKE ?6 ESCAPE '\\')))
ORDER BY s.receipt_number DESC LIMIT ?7
''';

  /// The history, newest first (at most [limit] rows).
  Stream<List<SaleSummary>> watchSales(SaleFilter filter, {int limit = 100}) {
    final q = filter.query.trim().toLowerCase();
    final number = int.tryParse(q.replaceFirst(RegExp('^#'), ''));
    final like =
        '%${q.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
    return _db
        .customSelect(
          _summarySql,
          variables: [
            Variable.withString(_store),
            Variable<String>(filter.date),
            Variable<String>(filter.method?.code),
            Variable.withString(q),
            Variable.withInt(number ?? -1),
            Variable.withString(like),
            Variable.withInt(limit),
            Variable.withInt(filter.creditOnly ? 1 : 0),
          ],
          readsFrom: {
            _db.sales,
            _db.saleLines,
            _db.saleReversals,
            _db.saleReturns,
            _db.depositRefunds,
            _db.customers,
            _db.customerDebtAllocations,
          },
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              SaleSummary(
                id: r.read<String>('id'),
                receiptNumber: r.read<int>('receipt_number'),
                businessDate: r.read<String>('business_date'),
                postedAtUtc: r.read<int>('posted_at_utc'),
                totalCentavos: r.read<int>('total_centavos'),
                method: _method(r.read<String>('payment_method')),
                lineCount: r.read<int>('line_count'),
                firstItem: r.readNullable<String>('first_item') ?? '',
                reversed: r.read<bool>('reversed'),
                returned: r.read<bool>('returned'),
                refunds: r.read<int>('refunds'),
                creditCentavos: r.read<int>('credit_centavos'),
                outstandingCentavos: r.read<int>('outstanding'),
                customerName: r.readNullable<String>('customer_name'),
              ),
          ],
        );
  }

  Stream<SaleDetail?> watchSale(String saleId) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.sales,
          _db.salePayments,
          _db.depositRefunds,
          _db.saleReversals,
          _db.saleReturns,
          _db.customerDebtAllocations,
          _db.customers,
        },
      )
      .watch()
      .asyncMap((_) => getSale(saleId));

  /// `cash`/`gcash`, or null for `credit` (nothing paid at checkout).
  static PaymentMethod? _method(String code) =>
      code == 'credit' ? null : PaymentMethod.fromCode(code);

  Future<SaleDetail?> getSale(String saleId) async {
    final s =
        await (_db.select(_db.sales)
              ..where((s) => s.id.equals(saleId) & s.storeId.equals(_store)))
            .getSingleOrNull();
    if (s == null) return null;
    final lines =
        await (_db.select(_db.saleLines)
              ..where((l) => l.saleId.equals(saleId))
              ..orderBy([(l) => OrderingTerm.asc(l.lineNo)]))
            .get();
    final refunds =
        await (_db.select(_db.depositRefunds)
              ..where((r) => r.saleId.equals(saleId))
              ..orderBy([(r) => OrderingTerm.asc(r.postedAtUtc)]))
            .get();
    final reversals =
        await (_db.select(_db.saleReversals)..where(
              (r) =>
                  r.saleId.equals(saleId) |
                  r.refundId.isIn(refunds.map((f) => f.id)),
            ))
            .get();
    final reversedRefunds = {
      for (final r in reversals)
        if (r.refundId != null) r.refundId!,
    };
    final saleReversal = reversals.where((r) => r.saleId == saleId).firstOrNull;
    final ret = await (_db.select(
      _db.saleReturns,
    )..where((r) => r.saleId.equals(saleId))).getSingleOrNull();
    final payments =
        await (_db.select(_db.salePayments)
              ..where((p) => p.saleId.equals(saleId))
              ..orderBy([(p) => OrderingTerm.asc(p.postedAtUtc)]))
            .get();
    String nameOf(SaleLineRow l) => '${l.productName} · ${l.variantLabel}';
    final byId = {for (final l in lines) l.id: l};
    return SaleDetail(
      id: s.id,
      receiptNumber: s.receiptNumber,
      businessDate: s.businessDate,
      postedAtUtc: s.postedAtUtc,
      merchandiseCentavos: s.merchandiseCentavos,
      serviceCentavos: s.serviceCentavos,
      chargeCentavos: s.chargeCentavos,
      depositCentavos: s.depositCentavos,
      totalCentavos: s.totalCentavos,
      method: _method(s.paymentMethod),
      credit: await _creditView(s),
      costKnownCentavos: s.costKnownCentavos,
      costIncomplete: s.costIncomplete,
      lines: [
        for (final l in lines)
          SaleLineView(
            id: l.id,
            role: l.role,
            parentLineId: l.parentLineId,
            name: nameOf(l),
            kind: SellableKind.fromCode(l.kind),
            quantity: l.quantity,
            unitPriceCentavos: l.unitPriceCentavos,
            amountCentavos: l.amountCentavos,
            pricingMode: l.pricingMode,
            serviceQuantity: l.serviceQuantity,
            containerLabel: l.containerLabel,
            depositRateCentavos: l.depositRateCentavos,
            containersRequired: l.containersRequired,
            emptiesAccepted: l.emptiesAccepted,
            containersCharged: l.containersCharged,
            depositCentavos: l.depositCentavos,
            refundableContainers: saleReversal != null || ret != null
                ? 0
                : l.containersCharged -
                      refunds
                          .where(
                            (r) =>
                                r.saleLineId == l.id &&
                                !reversedRefunds.contains(r.id),
                          )
                          .fold(0, (n, r) => n + r.containers),
            costKnownCentavos: l.costKnownCentavos,
            costUnknownQuantity: l.costUnknownQuantity,
            costRecorded: l.costRecorded,
          ),
      ],
      payments: [
        for (final p in payments)
          SalePaymentView(
            kind: p.kind,
            method: PaymentMethod.fromCode(p.method),
            netCentavos: p.netCentavos,
            postedAtUtc: p.postedAtUtc,
            tenderedCentavos: p.tenderedCentavos,
            changeCentavos: p.changeCentavos,
            reference: p.reference,
          ),
      ],
      refunds: [
        for (final r in refunds)
          RefundView(
            id: r.id,
            saleLineId: r.saleLineId,
            lineName: byId[r.saleLineId] == null
                ? ''
                : nameOf(byId[r.saleLineId]!),
            containers: r.containers,
            amountCentavos: r.amountCentavos,
            method: PaymentMethod.fromCode(r.paymentMethod),
            businessDate: r.businessDate,
            postedAtUtc: r.postedAtUtc,
            reversed: reversedRefunds.contains(r.id),
          ),
      ],
      reversal: saleReversal == null
          ? null
          : ReversalView(
              reason: saleReversal.reason,
              businessDate: saleReversal.businessDate,
              postedAtUtc: saleReversal.postedAtUtc,
              totalCentavos: saleReversal.totalCentavos,
            ),
      saleReturn: ret == null
          ? null
          : ReturnView(
              reason: ret.reason,
              businessDate: ret.businessDate,
              postedAtUtc: ret.postedAtUtc,
              totalCentavos: ret.totalCentavos,
              method: _method(ret.paymentMethod),
              recoveredCostCentavos: ret.recoveredCostCentavos,
              unrecoveredCostCentavos: ret.unrecoveredCostCentavos,
              costIncomplete: ret.costIncomplete,
            ),
    );
  }

  Future<SaleCreditView?> _creditView(SaleRow s) async {
    if (s.customerId == null) return null;
    final r = await _db
        .customSelect(
          'SELECT c.display_name, o.due_date, o.amount_centavos - '
          'COALESCE((SELECT SUM(a.amount_centavos) FROM '
          'customer_debt_allocations a WHERE a.obligation_id = o.id), 0) '
          'AS outstanding, COALESCE((SELECT SUM(f.amount_centavos) FROM '
          'customer_repayment_refunds f WHERE f.sale_id = o.sale_id), 0) '
          'AS refunded, COALESCE((SELECT -SUM(e.amount_centavos) FROM '
          "customer_debt_events e WHERE e.sale_id = o.sale_id AND e.kind = "
          "'sale_cancel'), 0) AS cancelled FROM customer_debt_obligations o "
          'JOIN customers c ON c.id = o.customer_id WHERE o.sale_id = ?1',
          variables: [Variable.withString(s.id)],
        )
        .getSingle();
    return SaleCreditView(
      customerId: s.customerId!,
      customerName: r.read<String>('display_name'),
      creditCentavos: s.creditCentavos,
      outstandingCentavos: r.read<int>('outstanding'),
      dueDate: r.readNullable<String>('due_date'),
      repaymentRefundCentavos: r.read<int>('refunded'),
      cancelledCentavos: r.read<int>('cancelled'),
    );
  }

  /// The sale with receipt number [number], if any.
  Future<String?> saleIdForReceipt(int number) async =>
      (await (_db.select(_db.sales)..where(
                (s) =>
                    s.storeId.equals(_store) & s.receiptNumber.equals(number),
              ))
              .getSingleOrNull())
          ?.id;

  /// Totals of business day [date] (`YYYY-MM-DD`).
  Future<DailyTotals> dailyTotals(String date) async {
    final vars = [Variable.withString(_store), Variable.withString(date)];
    final s = await _db
        .customSelect(
          'SELECT COUNT(*) AS n, COALESCE(SUM(merchandise_centavos), 0) AS m, '
          'COALESCE(SUM(service_centavos), 0) AS sv, '
          'COALESCE(SUM(charge_centavos), 0) AS c FROM sales '
          'WHERE store_id = ?1 AND business_date = ?2',
          variables: vars,
        )
        .getSingle();
    final r = await _db
        .customSelect(
          'SELECT COUNT(*) AS n, COALESCE(SUM(merchandise_centavos + '
          'service_centavos + charge_centavos), 0) AS rev FROM sale_reversals '
          'WHERE store_id = ?1 AND business_date = ?2 AND sale_id IS NOT NULL',
          variables: vars,
        )
        .getSingle();
    final refunds = await _db
        .customSelect(
          'SELECT COUNT(*) AS n FROM deposit_refunds '
          'WHERE store_id = ?1 AND business_date = ?2',
          variables: vars,
        )
        .getSingle();
    final events = {
      for (final e
          in await _db
              .customSelect(
                'SELECT kind, COALESCE(SUM(amount_centavos), 0) AS a '
                'FROM deposit_events WHERE store_id = ?1 AND business_date = ?2 '
                'GROUP BY kind',
                variables: vars,
              )
              .get())
        e.read<String>('kind'): e.read<int>('a'),
    };
    final pay = await _db
        .customSelect(
          "SELECT COALESCE(SUM(CASE WHEN method = 'cash' AND kind = 'sale' "
          'THEN tendered_centavos END), 0) AS tendered, '
          "COALESCE(SUM(CASE WHEN method = 'cash' AND kind = 'sale' "
          'THEN change_centavos END), 0) AS change, '
          "COALESCE(SUM(CASE WHEN method = 'cash' THEN net_centavos END), 0) "
          'AS cash, '
          "COALESCE(SUM(CASE WHEN method = 'gcash' THEN net_centavos END), 0) "
          'AS gcash FROM sale_payments WHERE store_id = ?1 AND business_date = ?2',
          variables: vars,
        )
        .getSingle();
    final ret = await _db
        .customSelect(
          'SELECT COUNT(*) AS n, COALESCE(SUM(merchandise_centavos + '
          'service_centavos + charge_centavos), 0) AS rev, '
          'COALESCE(SUM(recovered_cost_centavos), 0) AS rec, '
          'COALESCE(SUM(unrecovered_cost_centavos), 0) AS unrec, '
          'COALESCE(MAX(cost_incomplete), 0) AS inc FROM sale_returns '
          'WHERE store_id = ?1 AND business_date = ?2',
          variables: vars,
        )
        .getSingle();
    final opening = await _db
        .customSelect(
          "SELECT COALESCE(SUM(CASE WHEN kind = 'refund' THEN 1 ELSE 0 END), 0) "
          'AS n, '
          "COALESCE(SUM(CASE WHEN kind IN ('refund', 'refund_undo') AND "
          "payment_method = 'cash' THEN -amount_centavos END), 0) AS cash, "
          "COALESCE(SUM(CASE WHEN kind IN ('refund', 'refund_undo') AND "
          "payment_method = 'gcash' THEN -amount_centavos END), 0) AS gcash, "
          "COALESCE(SUM(CASE WHEN kind = 'adjustment' THEN amount_centavos "
          'END), 0) AS adj FROM deposit_opening_events '
          'WHERE store_id = ?1 AND business_date = ?2',
          variables: vars,
        )
        .getSingle();
    // Liabilities still owed at the end of [date] (events up to that day).
    final owed = await _db
        .customSelect(
          'SELECT (SELECT COALESCE(SUM(amount_centavos), 0) FROM deposit_events '
          'WHERE store_id = ?1 AND business_date <= ?2) AS sale_owed, '
          '(SELECT COALESCE(SUM(amount_centavos), 0) FROM '
          'deposit_opening_events WHERE store_id = ?1 AND business_date <= ?2) '
          'AS opening_owed',
          variables: vars,
        )
        .getSingle();
    final credit = await _db
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM sales WHERE store_id = ?1 AND '
          'business_date = ?2 AND credit_centavos > 0) AS n, '
          '(SELECT COALESCE(SUM(merchandise_centavos + service_centavos + '
          'charge_centavos), 0) FROM sales WHERE store_id = ?1 AND '
          'business_date = ?2 AND credit_centavos > 0) AS rev, '
          "(SELECT COALESCE(SUM(CASE WHEN kind = 'sale_credit' THEN "
          "amount_centavos END), 0) FROM customer_debt_events WHERE "
          'store_id = ?1 AND business_date = ?2) AS issued, '
          "(SELECT COALESCE(SUM(CASE WHEN kind = 'opening' THEN "
          'amount_centavos END), 0) FROM customer_debt_events WHERE '
          'store_id = ?1 AND business_date = ?2) AS opening, '
          "(SELECT COALESCE(SUM(CASE WHEN kind IN ('correction_up', "
          "'correction_down', 'correction_undo') THEN amount_centavos END), 0) "
          'FROM customer_debt_events WHERE store_id = ?1 AND '
          'business_date = ?2) AS corr, '
          "(SELECT COALESCE(-SUM(CASE WHEN kind = 'sale_cancel' THEN "
          'amount_centavos END), 0) FROM customer_debt_events WHERE '
          'store_id = ?1 AND business_date = ?2) AS cancelled, '
          "(SELECT COALESCE(SUM(CASE WHEN method = 'cash' THEN amount_centavos "
          'END), 0) FROM customer_repayments WHERE store_id = ?1 AND '
          'business_date = ?2) AS col_cash, '
          "(SELECT COALESCE(SUM(CASE WHEN method = 'gcash' THEN "
          'amount_centavos END), 0) FROM customer_repayments WHERE '
          'store_id = ?1 AND business_date = ?2) AS col_gcash, '
          "(SELECT COALESCE(SUM(CASE WHEN method = 'cash' THEN amount_centavos "
          'END), 0) FROM customer_repayment_refunds WHERE store_id = ?1 AND '
          'business_date = ?2) AS ref_cash, '
          "(SELECT COALESCE(SUM(CASE WHEN method = 'gcash' THEN "
          'amount_centavos END), 0) FROM customer_repayment_refunds WHERE '
          'store_id = ?1 AND business_date = ?2) AS ref_gcash, '
          '(SELECT COALESCE(SUM(amount_centavos), 0) FROM customer_debt_events '
          'WHERE store_id = ?1 AND business_date <= ?2) AS owed',
          variables: vars,
        )
        .getSingle();
    return DailyTotals(
      date: date,
      creditSaleCount: credit.read<int>('n'),
      creditSalesRevenueCentavos: credit.read<int>('rev'),
      creditIssuedCentavos: credit.read<int>('issued'),
      openingDebtCentavos: credit.read<int>('opening'),
      debtCorrectionCentavos: credit.read<int>('corr'),
      creditCancelledCentavos: credit.read<int>('cancelled'),
      collectionsCashCentavos: credit.read<int>('col_cash'),
      collectionsGcashCentavos: credit.read<int>('col_gcash'),
      repaymentRefundCashCentavos: credit.read<int>('ref_cash'),
      repaymentRefundGcashCentavos: credit.read<int>('ref_gcash'),
      receivablesOutstandingCentavos: credit.read<int>('owed'),
      returnCount: ret.read<int>('n'),
      returnedRevenueCentavos: ret.read<int>('rev'),
      depositsReturnedCentavos: -(events['sale_returned'] ?? 0),
      returnRecoveredCostCentavos: ret.read<int>('rec'),
      returnUnrecoveredCostCentavos: ret.read<int>('unrec'),
      returnCostIncomplete: ret.read<int>('inc') != 0,
      openingRefundCount: opening.read<int>('n'),
      openingRefundCashCentavos: opening.read<int>('cash'),
      openingRefundGcashCentavos: opening.read<int>('gcash'),
      openingAdjustmentCentavos: opening.read<int>('adj'),
      saleDepositsOutstandingCentavos: owed.read<int>('sale_owed'),
      openingDepositsOutstandingCentavos: owed.read<int>('opening_owed'),
      saleCount: s.read<int>('n'),
      reversalCount: r.read<int>('n'),
      refundCount: refunds.read<int>('n'),
      merchandiseCentavos: s.read<int>('m'),
      serviceCentavos: s.read<int>('sv'),
      chargeCentavos: s.read<int>('c'),
      reversedRevenueCentavos: r.read<int>('rev'),
      depositsCollectedCentavos: events['collected'] ?? 0,
      depositsRefundedCentavos: -(events['refunded'] ?? 0),
      depositsReversedCentavos:
          -(events['sale_reversed'] ?? 0) - (events['refund_reversed'] ?? 0),
      cashTenderedCentavos: pay.read<int>('tendered'),
      cashChangeCentavos: pay.read<int>('change'),
      cashNetCentavos: pay.read<int>('cash'),
      gcashNetCentavos: pay.read<int>('gcash'),
    );
  }

  Stream<DailyTotals> watchDailyTotals(String date) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.sales,
          _db.salePayments,
          _db.depositEvents,
          _db.saleReversals,
          _db.saleReturns,
          _db.depositOpeningEvents,
          _db.customerDebtEvents,
          _db.customerRepayments,
          _db.customerRepaymentRefunds,
        },
      )
      .watch()
      .asyncMap((_) => dailyTotals(date));

  /// Today's business date in the store's time zone.
  String today() => BusinessDate.of(_nowUtc());

  /// IDs of sales, lines or refunds that break a ledger rule (see
  /// [salesInconsistencySql]). Empty when consistent.
  Future<List<String>> reconcile() async => [
    for (final r in await _db.customSelect(salesInconsistencySql).get())
      r.data.values.first! as String,
  ];

  // --------------------------------------------------------------------
  // Outbox
  // --------------------------------------------------------------------

  Future<void> _record(String entityType, String id) async {
    if (!_sync.enabled) return;
    final Map<String, Object?> payload = switch (entityType) {
      SyncEntityType.sale => (await (_db.select(
        _db.sales,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.saleLine => (await (_db.select(
        _db.saleLines,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.depositRefund => (await (_db.select(
        _db.depositRefunds,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.saleReversal => (await (_db.select(
        _db.saleReversals,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.salePayment => (await (_db.select(
        _db.salePayments,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.saleReturn => (await (_db.select(
        _db.saleReturns,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      SyncEntityType.saleReturnLine => (await (_db.select(
        _db.saleReturnLines,
      )..where((r) => r.id.equals(id))).getSingle()).toJson(),
      _ => (await (_db.select(
        _db.depositEvents,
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

/// The money taken at checkout: a paid sale's tender, a credit sale's
/// initial payment, or nothing (`credit`).
class _Settled {
  const _Settled({
    required this.method,
    required this.net,
    this.tendered,
    this.change,
    this.reference,
  });

  final String method;
  final int net;
  final int? tendered;
  final int? change;
  final String? reference;
}
