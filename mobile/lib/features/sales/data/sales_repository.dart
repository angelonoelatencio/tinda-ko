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
  });

  final String operationId;
  final List<CartLine> lines;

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
       catalog = SalesCatalog(_db, _identity.storeId);

  final AppDatabase _db;
  final LocalIdentity _identity;
  final WriteLock _lock;
  final Uuid _uuid;
  final DateTime Function() _clock;
  final SyncRecorder _sync;
  final InventoryLedger _ledger;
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
              .getSingle();
      await _completeDraft(cmd.draftId, existing.id);
      return SaleResult(
        saleId: existing.id,
        receiptNumber: existing.receiptNumber,
        totalCentavos: existing.totalCentavos,
        changeCentavos: pay.changeCentavos,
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
    final payment = SettledPayment.settle(
      quote.totalCentavos,
      cmd.payment,
      zeroConfirmed: cmd.zeroConfirmed,
    );

    final now = _nowUtc();
    final nowMs = now.millisecondsSinceEpoch;
    final date = BusinessDate.of(now);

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
            paymentMethod: payment.method.code,
            lineCount: quote.lines.length,
            costKnownCentavos: costKnown,
            costIncomplete: incomplete,
            inventoryDocumentId: Value(docId),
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
    await _payment(
      saleId: saleId,
      kind: 'sale',
      method: payment.method,
      net: payment.netCentavos,
      tendered: payment.tenderedCentavos,
      change: payment.changeCentavos,
      reference: payment.reference,
      date: date,
      now: nowMs,
    );
    await _completeDraft(cmd.draftId, saleId);
    return SaleResult(
      saleId: saleId,
      receiptNumber: receipt,
      totalCentavos: quote.totalCentavos,
      changeCentavos: payment.changeCentavos,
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
      if (await _saleReversed(line.saleId)) {
        throw const SaleException(SaleError.alreadyReversed);
      }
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
      if (await _saleReversed(sale.id)) {
        throw const SaleException(SaleError.alreadyReversed);
      }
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
      await _payment(
        saleId: sale.id,
        kind: 'sale_reversal',
        method: PaymentMethod.fromCode(sale.paymentMethod),
        net: -sale.totalCentavos,
        date: date,
        now: nowMs,
        reversalId: id,
      );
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
  (SELECT COUNT(*) FROM deposit_refunds d WHERE d.sale_id = s.id AND NOT EXISTS
    (SELECT 1 FROM sale_reversals r WHERE r.refund_id = d.id)) AS refunds
FROM sales s WHERE s.store_id = ?1
  AND (?2 IS NULL OR s.business_date = ?2)
  AND (?3 IS NULL OR s.payment_method = ?3)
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
          ],
          readsFrom: {
            _db.sales,
            _db.saleLines,
            _db.saleReversals,
            _db.depositRefunds,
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
                method: PaymentMethod.fromCode(
                  r.read<String>('payment_method'),
                ),
                lineCount: r.read<int>('line_count'),
                firstItem: r.readNullable<String>('first_item') ?? '',
                reversed: r.read<bool>('reversed'),
                refunds: r.read<int>('refunds'),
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
        },
      )
      .watch()
      .asyncMap((_) => getSale(saleId));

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
      method: PaymentMethod.fromCode(s.paymentMethod),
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
            refundableContainers: saleReversal != null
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
    return DailyTotals(
      date: date,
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
