import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/sync/outbox_writer.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/inventory/domain/inventory_models.dart';
import 'package:tindako/features/products/domain/product_models.dart';
import 'package:tindako/features/sales/data/sales_repository.dart';
import 'package:tindako/features/sales/domain/payment.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';
import 'package:tindako/features/sales/domain/sale_records.dart';

import '../../support/sales_fixture.dart';
import '../../support/test_database.dart';

// Synthetic store data only.

class _FailOnWriter extends OutboxWriter {
  _FailOnWriter();
  String? failOn;

  @override
  Future<void> enqueue(
    AppDatabase db, {
    required String storeId,
    required String deviceId,
    required String entityType,
    required String entityId,
    required String operationType,
    required Map<String, Object?> payload,
  }) async {
    if (entityType == failOn) throw StateError('injected outbox failure');
    await super.enqueue(
      db,
      storeId: storeId,
      deviceId: deviceId,
      entityType: entityType,
      entityId: entityId,
      operationType: operationType,
      payload: payload,
    );
  }
}

Matcher _sale(SaleError e) =>
    throwsA(isA<SaleException>().having((x) => x.code, 'code', e));

void main() {
  late AppDatabase db;
  late LocalIdentity identity;
  late SalesFixture f;
  late _FailOnWriter outbox;
  // Manila 10:00 on 12 Dec 2026.
  var now = DateTime.utc(2026, 12, 12, 2);

  setUp(() async {
    now = DateTime.utc(2026, 12, 12, 2);
    db = openMemoryDatabase();
    identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
    outbox = _FailOnWriter();
    f = SalesFixture(db, identity, outbox: outbox, clock: () => now);
  });
  tearDown(() => db.close());

  Future<int> count(TableInfo t) async => (await db.select(t).get()).length;

  /// Row counts of every table a posting writes, plus all balances.
  Future<List<Object>> footprint() async => [
    for (final t in <TableInfo>[
      db.sales,
      db.saleLines,
      db.salePayments,
      db.depositEvents,
      db.depositRefunds,
      db.saleReversals,
      db.inventoryDocuments,
      db.inventoryMovements,
      db.syncOutbox,
    ])
      await count(t),
    for (final b in await db.select(db.inventoryBalances).get())
      '${b.itemId}:${b.quantity}/${b.unknownCostQuantity}/${b.valueCentavos}/v${b.version}',
  ];

  Future<void> consistent() async {
    expect(await f.sales.reconcile(), isEmpty, reason: 'sales ledger');
    expect(await f.inv.reconcile(), isEmpty, reason: 'stock ledger');
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  }

  /// Softdrink ₱15 with a ₱5 bottle deposit; 24 full, empties pool at 0.
  Future<({Made coke, String full, String empties})> softdrink() async {
    final coke = await f.item('Softdrink 8oz', policy: StockPolicy.tracked);
    final full = await f.pool(coke);
    await f.open(full, 24, cost: 24 * 1000);
    final empties = await f.containerPool('Bote 8oz');
    await f.open(empties, 0);
    await f.deposit(coke.v, empties);
    return (coke: coke, full: full, empties: empties);
  }

  group('checkout', () {
    test('cash ₱100 for two drinks with one empty: ₱35, change ₱65', () async {
      final s = await softdrink();
      final r = await f.sell([
        f.line(s.coke.v, q: 2, empties: 1),
      ], tendered: 10000);
      expect(
        (r.totalCentavos, r.changeCentavos, r.receiptNumber),
        (3500, 6500, 1),
      );

      final sale = await db.select(db.sales).getSingle();
      expect(
        (sale.merchandiseCentavos, sale.depositCentavos, sale.totalCentavos),
        (3000, 500, 3500),
      );
      expect(sale.costKnownCentavos, 2000, reason: '2 × ₱10 average cost');
      expect(sale.costIncomplete, isFalse);
      final pay = await db.select(db.salePayments).getSingle();
      expect(
        (pay.method, pay.tenderedCentavos, pay.changeCentavos, pay.netCentavos),
        ('cash', 10000, 6500, 3500),
      );
      final event = await db.select(db.depositEvents).getSingle();
      expect(
        (event.kind, event.containers, event.amountCentavos),
        ('collected', 1, 500),
      );
      expect(await f.onHand(s.full), 22, reason: 'two full drinks out');
      expect(
        await f.onHand(s.empties),
        1,
        reason: 'one empty physically received',
      );
      final empties = (await f.inv.getItem(s.empties))!.balance;
      expect(empties.unknown, 1, reason: 'an empty has no known cost');
      await consistent();
    });

    test('GCash: exact amount, no change, reference kept', () async {
      final s = await softdrink();
      final r = await f.sell([f.line(s.coke.v)], gcash: true);
      expect(r.changeCentavos, isNull);
      final pay = await db.select(db.salePayments).getSingle();
      expect(
        (
          pay.method,
          pay.tenderedCentavos,
          pay.changeCentavos,
          pay.netCentavos,
          pay.reference,
        ),
        ('gcash', null, null, 2000, 'REF123'),
      );
    });

    test(
      'outbox order: stock document, movements, sale, lines, deposit, payment',
      () async {
        final s = await softdrink();
        final before = await count(db.syncOutbox);
        await f.sell([f.line(s.coke.v, q: 2, empties: 1)]);
        final entries = await (db.select(
          db.syncOutbox,
        )..orderBy([(o) => OrderingTerm.asc(o.sequence)])).get();
        expect(entries.skip(before).map((e) => e.entityType).toList(), [
          'inventory_document',
          'inventory_movement',
          'inventory_movement',
          'sale',
          'sale_line',
          'deposit_event',
          'sale_payment',
        ]);
        expect(
          entries
              .skip(before)
              .every((e) => e.payloadVersion == OutboxWriter.payloadVersion),
          isTrue,
        );
        final salePayload = jsonDecode(
          entries.firstWhere((e) => e.entityType == 'sale').payloadJson,
        ) as Map;
        expect(salePayload['totalCentavos'], 3500);
        // No secrets or GCash credentials can be in a payload: only rows.
        expect(
          entries.map((e) => e.payloadJson).join(),
          isNot(contains('password')),
        );
      },
    );

    test('shared oil: 2 × 250 mL + 1 × 500 mL deducts 1,000 mL once', () async {
      final oil = await f.item(
        'Cooking Oil',
        unit: BaseUnit.milliliter,
        policy: StockPolicy.bulkShared,
        sizes: [('250 mL', 250, 2400), ('500 mL', 500, 4600)],
      );
      final pool = await f.pool(oil);
      await f.open(pool, 5000, cost: 39000);
      await f.sell([f.line(oil.variants[0], q: 2), f.line(oil.variants[1])]);
      expect(await f.onHand(pool), 4000);
      final lines = await db.select(db.saleLines).get();
      expect(
        lines.map((l) => l.costKnownCentavos).fold(0, (a, b) => a + b),
        7800,
        reason: '1,000 of 5,000 mL of a ₱390 container',
      );
      await consistent();
    });

    test(
      'repacked oil takes finished stock only; ₱24 − ₱19.50 = ₱4.50',
      () async {
        final oil = await f.item(
          'Cooking Oil',
          unit: BaseUnit.milliliter,
          policy: StockPolicy.bulkShared,
          sizes: [('5 L', 5000, 40000), ('250 mL bote', 250, 2400)],
        );
        final bulk = await f.poolFor(oil, oil.variants[0], 5000);
        await f.open(bulk, 5000, cost: 39000);
        final finished = await f.inv.post(
          (l) => l.createProductPool(
            productId: oil.productId,
            sizes: [(variantId: oil.variants[1], perUnit: 1)],
            kind: InventoryItemKind.finished,
            dimension: StockDimension.count,
            label: 'repacked 250 mL',
          ),
        );
        await f.open(finished, 0);
        await f.inv.post(
          (l) => l.repack(
            operationId: f.nextOp(),
            sourceItemId: bulk,
            sourceQuantity: 1000,
            outputs: [
              RepackLine(
                itemId: finished,
                quantity: 4,
                sourcePerUnit: 250,
                variantId: oil.variants[1],
              ),
            ],
          ),
        );
        final bulkBefore = await f.onHand(bulk);
        await f.sell([f.line(oil.variants[1])]);
        expect(await f.onHand(finished), 3);
        expect(
          await f.onHand(bulk),
          bulkBefore,
          reason: 'bulk not taken again',
        );
        final line = await db.select(db.saleLines).getSingle();
        expect(line.costKnownCentavos, 1950);
        expect(line.amountCentavos - line.costKnownCentavos, 450);
      },
    );

    test('Pancit + paluto + plate: ₱22 and the plate is taken once', () async {
      final pancit = await f.item('Pancit Canton', policy: StockPolicy.tracked);
      final noodles = await f.pool(pancit);
      await f.open(noodles, 10, cost: 1000);
      final paluto = await f.item(
        'Paluto',
        price: 500,
        kind: SellableKind.service,
      );
      final plate = await f.item(
        'Plato',
        price: 200,
        policy: StockPolicy.tracked,
      );
      final plates = await f.pool(plate);
      await f.open(plates, 5, cost: 250);
      await f.addon(pancit, paluto.v, max: 1);
      await f.addon(pancit, plate.v, max: 1);
      final r = await f.sell([
        f.line(pancit.v, addons: {paluto.v: 1, plate.v: 1}),
      ]);
      expect(r.totalCentavos, 2200);
      expect(await f.onHand(plates), 4);
      expect(await f.onHand(noodles), 9);
      final lines = await (db.select(
        db.saleLines,
      )..orderBy([(l) => OrderingTerm.asc(l.lineNo)])).get();
      expect(lines.map((l) => (l.role, l.kind, l.amountCentavos)).toList(), [
        ('item', 'merchandise', 1500),
        ('addon', 'service', 500),
        ('addon', 'merchandise', 200),
      ]);
      expect(
        lines[1].costRecorded,
        isFalse,
        reason: 'labour has no stock cost',
      );
      final sale = await db.select(db.sales).getSingle();
      expect(sale.costIncomplete, isTrue);
      await consistent();
    });

    test(
      'printing 3 pages × ₱5 takes 3 sheets; charging 30 min = ₱5',
      () async {
        final printing = await f.item(
          'Printing',
          price: 500,
          kind: SellableKind.service,
          pricing: ServicePricingConfig(
            mode: ServicePricingMode.perQuantity,
            unitId: f.unit('page'),
          ),
        );
        final paper = await f.supply('Bond paper');
        await f.open(paper, 100, cost: 5000);
        await f.linkSupply(printing.v, paper, 1);
        final charging = await f.item(
          'Charging',
          price: 1000,
          kind: SellableKind.service,
          pricing: ServicePricingConfig(
            mode: ServicePricingMode.perDuration,
            unitId: f.unit('hour'),
          ),
        );
        final r = await f.sell([
          f.line(printing.v, sq: 3),
          f.line(charging.v, sq: 30),
        ]);
        expect(r.totalCentavos, 2000);
        expect(await f.onHand(paper), 97);
        final sale = await db.select(db.sales).getSingle();
        expect(sale.serviceCentavos, 2000);
        await consistent();
      },
    );

    test('insufficient stock: refused with no writes at all', () async {
      final s = await softdrink();
      final before = await footprint();
      await expectLater(
        f.sell([f.line(s.coke.v, q: 25)]),
        _sale(SaleError.insufficientStock),
      );
      expect(await footprint(), before);
    });

    test(
      'a price change after the quote is refused (re-quote needed)',
      () async {
        final s = await softdrink();
        final lines = [f.line(s.coke.v)];
        final seen = (await f.sales.quote(lines)).totalCentavos;
        final p = (await f.products.getProduct(s.coke.productId))!;
        await f.products.updateProduct(
          p.id,
          expectedVersion: p.version,
          input: ProductInput(
            name: p.name,
            sku: p.sku,
            baseUnit: p.baseUnit,
            stockPolicy: p.stockPolicy,
            variants: [
              VariantInput(
                id: p.variants.single.id,
                expectedVersion: p.variants.single.version,
                label: p.variants.single.label,
                baseQuantity: 1,
                sellingPriceCentavos: 1600,
              ),
            ],
          ),
        );
        final before = await footprint();
        await expectLater(
          f.sales.checkout(
            CheckoutCommand(
              operationId: 'stale',
              lines: lines,
              expectedTotalCentavos: seen,
              payment: CashInput(seen),
            ),
          ),
          _sale(SaleError.quoteChanged),
        );
        expect(await footprint(), before);
      },
    );

    test(
      'double tap / retry: one sale, one payment, one stock document',
      () async {
        final s = await softdrink();
        final lines = [f.line(s.coke.v, q: 2)];
        final results = await Future.wait([
          f.sell(lines, op: 'tap'),
          f.sell(lines, op: 'tap'),
        ]);
        expect(results.map((r) => r.saleId).toSet(), hasLength(1));
        expect(results.where((r) => r.replayed), hasLength(1));
        final again = await f.sell(lines, op: 'tap');
        expect(again.replayed, isTrue);
        expect(await count(db.sales), 1);
        expect(await count(db.salePayments), 1);
        expect(
          await (db.select(
            db.inventoryDocuments,
          )..where((d) => d.docType.equals('sale'))).get(),
          hasLength(1),
        );
        expect(await f.onHand(s.full), 22);
        // Same key, different cart: refused.
        await expectLater(
          f.sell([f.line(s.coke.v, q: 3)], op: 'tap'),
          _sale(SaleError.operationConflict),
        );
      },
    );

    for (final stage in [
      'inventory_document',
      'inventory_movement',
      'sale',
      'sale_line',
      'deposit_event',
      'sale_payment',
    ]) {
      test('outbox failure at $stage rolls the whole sale back', () async {
        final s = await softdrink();
        final draft = await f.sales.openDraft();
        final lines = [f.line(s.coke.v, q: 2, empties: 1)];
        await f.sales.saveDraft(draft.id, lines);
        final before = await footprint();
        outbox.failOn = stage;
        await expectLater(
          f.sell(lines, op: draft.operationId, draftId: draft.id),
          throwsA(isA<StateError>()),
        );
        outbox.failOn = null;
        expect(await footprint(), before);
        final still = await f.sales.openDraft();
        expect(still.id, draft.id, reason: 'the cart is kept for a retry');
        // The retry with the same key now posts exactly once.
        final r = await f.sell(lines, op: draft.operationId, draftId: draft.id);
        expect(r.replayed, isFalse);
        await consistent();
      });
    }

    test('a zero total needs confirmation; free items post with ₱0', () async {
      final freebie = await f.item(
        'Sample',
        price: 0,
        policy: StockPolicy.untracked,
      );
      await expectLater(
        f.sales.checkout(
          CheckoutCommand(
            operationId: 'z',
            lines: [f.line(freebie.v)],
            expectedTotalCentavos: 0,
            payment: const CashInput(0),
          ),
        ),
        _sale(SaleError.zeroTotalNotConfirmed),
      );
      final r = await f.sell([f.line(freebie.v)]);
      expect(r.totalCentavos, 0);
    });

    test('items of no store or deleted items cannot be sold', () async {
      await expectLater(
        f.sell([f.line('11111111-1111-4111-8111-111111111111')]),
        _sale(SaleError.unavailable),
      );
    });

    test(
      'a tracked item with no stock set up is refused with guidance',
      () async {
        final soap = await f.item('Sabon', policy: StockPolicy.tracked);
        await expectLater(
          f.sell([f.line(soap.v)]),
          _sale(SaleError.stockSetupNeeded),
        );
        final candy = await f.item(
          'Candy',
          policy: StockPolicy.untracked,
          price: 100,
        );
        expect((await f.sell([f.line(candy.v, q: 3)])).totalCentavos, 300);
      },
    );

    test('history keeps the snapshot when the catalog changes later', () async {
      final s = await softdrink();
      final r = await f.sell([f.line(s.coke.v)]);
      final p = (await f.products.getProduct(s.coke.productId))!;
      await f.products.updateProduct(
        p.id,
        expectedVersion: p.version,
        input: ProductInput(
          name: 'Renamed',
          sku: p.sku,
          baseUnit: p.baseUnit,
          stockPolicy: p.stockPolicy,
          variants: [
            VariantInput(
              id: p.variants.single.id,
              expectedVersion: p.variants.single.version,
              label: 'Big',
              baseQuantity: 1,
              sellingPriceCentavos: 9900,
            ),
          ],
        ),
      );
      final d = (await f.sales.getSale(r.saleId))!;
      expect(d.lines.single.name, 'Softdrink 8oz · 1 pc');
      expect(d.lines.single.unitPriceCentavos, 1500);
      expect(d.totalCentavos, 2000);
    });

    test('the demo store writes no outbox entries', () async {
      final demo = await openSeededDemo();
      addTearDown(demo.db.close);
      final g = SalesFixture(demo.db, demo.identity);
      final candy = await g.item('Candy', policy: StockPolicy.untracked);
      final before = (await demo.db.select(demo.db.syncOutbox).get()).length;
      await g.sell([g.line(candy.v)]);
      expect((await demo.db.select(demo.db.syncOutbox).get()).length, before);
      expect(await demo.db.select(demo.db.sales).get(), hasLength(1));
    });

    test('a sale stock document cannot be undone from Inventory', () async {
      final s = await softdrink();
      await f.sell([f.line(s.coke.v)]);
      final sale = await db.select(db.sales).getSingle();
      await expectLater(
        f.inv.post(
          (l) => l.reverse(
            operationId: 'x',
            documentId: sale.inventoryDocumentId!,
          ),
        ),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryError.ownedBySales,
          ),
        ),
      );
    });
  });

  group('drafts', () {
    test('the cart survives a restart and posts once', () async {
      final s = await softdrink();
      final draft = await f.sales.openDraft();
      final lines = [f.line(s.coke.v, q: 2)];
      await f.sales.saveDraft(draft.id, lines);
      // "Restart": a new repository on the same database.
      final again = await SalesFixture(db, identity).sales.openDraft();
      expect(again.id, draft.id);
      expect(again.operationId, draft.operationId);
      expect(again.lines.single.quantity, 2);
      final r = await f.sell(lines, op: again.operationId, draftId: again.id);
      final next = await f.sales.openDraft();
      expect(next.id, isNot(draft.id));
      expect(next.operationId, isNot(draft.operationId));
      expect(next.lines, isEmpty);
      // A retry of the completed checkout after restart returns the same sale.
      final retry = await f.sell(
        lines,
        op: draft.operationId,
        draftId: draft.id,
      );
      expect((retry.saleId, retry.replayed), (r.saleId, true));
      expect(await count(db.sales), 1);
    });

    test('discarding a cart has no stock, money or outbox effect', () async {
      final s = await softdrink();
      final draft = await f.sales.openDraft();
      await f.sales.saveDraft(draft.id, [f.line(s.coke.v, q: 3)]);
      final before = await footprint();
      final fresh = await f.sales.discardDraft(draft.id);
      expect(fresh.lines, isEmpty);
      expect(fresh.operationId, isNot(draft.operationId));
      expect(await footprint(), before);
    });
  });

  group('deposit refunds', () {
    Future<(String saleId, String lineId)> soldTwo(
      ({Made coke, String full, String empties}) s,
    ) async {
      final r = await f.sell([f.line(s.coke.v, q: 2)]);
      final line = await (db.select(
        db.saleLines,
      )..where((l) => l.saleId.equals(r.saleId))).getSingle();
      return (r.saleId, line.id);
    }

    RefundCommand refund(String lineId, int n, {String? op}) => RefundCommand(
      operationId: op ?? f.nextOp(),
      saleLineId: lineId,
      containers: n,
      method: PaymentMethod.cash,
      bottlesReceived: true,
      moneyGiven: true,
    );

    test(
      'refund of the remaining bottle: ₱5 back, empty +1, revenue unchanged',
      () async {
        final s = await softdrink();
        final (saleId, lineId) = await soldTwo(s);
        final today = await f.sales.dailyTotals('2026-12-12');
        await f.sales.refundDeposit(refund(lineId, 1));
        expect(await f.onHand(s.empties), 1);
        final pay = await (db.select(
          db.salePayments,
        )..where((p) => p.kind.equals('deposit_refund'))).getSingle();
        expect((pay.method, pay.netCentavos), ('cash', -500));
        final after = await f.sales.dailyTotals('2026-12-12');
        expect(after.netRevenueCentavos, today.netRevenueCentavos);
        expect(after.depositsRefundedCentavos, 500);
        expect(after.netDepositLiabilityCentavos, 500);
        final d = (await f.sales.getSale(saleId))!;
        expect(d.lines.single.refundableContainers, 1);
        await consistent();
      },
    );

    test('repeat refunds: same key replays, over-refund is refused', () async {
      final s = await softdrink();
      final (_, lineId) = await soldTwo(s);
      final a = await f.sales.refundDeposit(refund(lineId, 1, op: 'r1'));
      final before = await footprint();
      expect(await f.sales.refundDeposit(refund(lineId, 1, op: 'r1')), a);
      expect(await footprint(), before, reason: 'replay writes nothing');
      await expectLater(
        f.sales.refundDeposit(refund(lineId, 2)),
        _sale(SaleError.refundExceedsRemaining),
      );
      await f.sales.refundDeposit(refund(lineId, 1));
      await expectLater(
        f.sales.refundDeposit(refund(lineId, 1)),
        _sale(SaleError.refundExceedsRemaining),
      );
      expect(await f.onHand(s.empties), 2);
      await consistent();
    });

    test('the seller must confirm bottles and money', () async {
      final s = await softdrink();
      final (_, lineId) = await soldTwo(s);
      await expectLater(
        f.sales.refundDeposit(
          RefundCommand(
            operationId: 'c',
            saleLineId: lineId,
            containers: 1,
            method: PaymentMethod.cash,
            bottlesReceived: true,
            moneyGiven: false,
          ),
        ),
        _sale(SaleError.confirmationRequired),
      );
    });

    test('a line without a deposit has nothing to refund', () async {
      final candy = await f.item('Candy', policy: StockPolicy.untracked);
      final r = await f.sell([f.line(candy.v)]);
      final line = await (db.select(
        db.saleLines,
      )..where((l) => l.saleId.equals(r.saleId))).getSingle();
      await expectLater(
        f.sales.refundDeposit(refund(line.id, 1)),
        _sale(SaleError.nothingToRefund),
      );
    });
  });

  group('reversals', () {
    ReversalCommand rev(String id, {String? op}) => ReversalCommand(
      operationId: op ?? f.nextOp(),
      targetId: id,
      reason: 'Customer returned the items',
      goodsReturned: true,
      moneyReturned: true,
    );

    test('exact reversal restores stock, money and deposit', () async {
      final s = await softdrink();
      final r = await f.sell([f.line(s.coke.v, q: 2, empties: 1)]);
      final stockBefore = (await f.inv.getItem(s.full))!.balance;
      await f.sales.reverseSale(rev(r.saleId));
      expect(await f.onHand(s.full), 24);
      expect((await f.inv.getItem(s.full))!.balance.value, 24000);
      expect(stockBefore.quantity, 22);
      expect(await f.onHand(s.empties), 0, reason: 'the empty went back');
      final pay = await (db.select(
        db.salePayments,
      )..where((p) => p.kind.equals('sale_reversal'))).getSingle();
      expect(pay.netCentavos, -3500);
      final d = (await f.sales.getSale(r.saleId))!;
      expect(d.reversed, isTrue);
      expect(d.reversal!.reason, 'Customer returned the items');
      await expectLater(
        f.sales.reverseSale(rev(r.saleId)),
        _sale(SaleError.alreadyReversed),
      );
      await consistent();
    });

    test(
      'after a later stock movement the whole reversal is refused',
      () async {
        final s = await softdrink();
        final r = await f.sell([f.line(s.coke.v)]);
        await f.sell([f.line(s.coke.v)]);
        final before = await footprint();
        await expectLater(
          f.sales.reverseSale(rev(r.saleId)),
          _sale(SaleError.reversalUnsafe),
        );
        expect(await footprint(), before);
      },
    );

    test(
      'a sale with a refund in effect needs the refund undone first',
      () async {
        final s = await softdrink();
        final r = await f.sell([f.line(s.coke.v, q: 2)]);
        final line = await (db.select(
          db.saleLines,
        )..where((l) => l.saleId.equals(r.saleId))).getSingle();
        final refundId = await f.sales.refundDeposit(
          RefundCommand(
            operationId: 'rf',
            saleLineId: line.id,
            containers: 1,
            method: PaymentMethod.gcash,
            bottlesReceived: true,
            moneyGiven: true,
          ),
        );
        await expectLater(
          f.sales.reverseSale(rev(r.saleId)),
          _sale(SaleError.hasRefunds),
        );
        await f.sales.reverseRefund(rev(refundId));
        expect(await f.onHand(s.empties), 0);
        final back = await (db.select(
          db.salePayments,
        )..where((p) => p.kind.equals('refund_reversal'))).getSingle();
        expect((back.method, back.netCentavos), ('gcash', 500));
        await f.sales.reverseSale(rev(r.saleId));
        expect(await f.onHand(s.full), 24);
        await consistent();
      },
    );

    test('a reason and both confirmations are required', () async {
      final candy = await f.item('Candy', policy: StockPolicy.untracked);
      final r = await f.sell([f.line(candy.v)]);
      await expectLater(
        f.sales.reverseSale(
          ReversalCommand(
            operationId: 'a',
            targetId: r.saleId,
            reason: '  ',
            goodsReturned: true,
            moneyReturned: true,
          ),
        ),
        _sale(SaleError.reasonRequired),
      );
      await expectLater(
        f.sales.reverseSale(
          ReversalCommand(
            operationId: 'b',
            targetId: r.saleId,
            reason: 'mistake',
            goodsReturned: true,
            moneyReturned: false,
          ),
        ),
        _sale(SaleError.confirmationRequired),
      );
    });
  });

  group('daily totals', () {
    test('a reversal counts on its own day; the original day stays', () async {
      final candy = await f.item(
        'Candy',
        policy: StockPolicy.untracked,
        price: 1000,
      );
      // 23:59 Manila on 12 Dec.
      now = DateTime.utc(2026, 12, 12, 15, 59);
      final r = await f.sell([f.line(candy.v, q: 2)], tendered: 5000);
      // 00:01 Manila on 13 Dec.
      now = DateTime.utc(2026, 12, 12, 16, 1);
      await f.sell([f.line(candy.v)], gcash: true);
      await f.sales.reverseSale(
        ReversalCommand(
          operationId: 'rv',
          targetId: r.saleId,
          reason: 'wrong item',
          goodsReturned: true,
          moneyReturned: true,
        ),
      );
      final d12 = await f.sales.dailyTotals('2026-12-12');
      expect(
        (d12.saleCount, d12.grossRevenueCentavos, d12.reversedRevenueCentavos),
        (1, 2000, 0),
      );
      expect(
        (d12.cashTenderedCentavos, d12.cashChangeCentavos, d12.cashNetCentavos),
        (5000, 3000, 2000),
      );
      final d13 = await f.sales.dailyTotals('2026-12-13');
      expect(
        (d13.saleCount, d13.grossRevenueCentavos, d13.reversedRevenueCentavos),
        (1, 1000, 2000),
      );
      expect(d13.netRevenueCentavos, -1000);
      expect((d13.cashNetCentavos, d13.gcashNetCentavos), (-2000, 1000));
      expect(d13.reversalCount, 1);
    });

    test('deposits are liabilities, never revenue', () async {
      final s = await softdrink();
      await f.sell([f.line(s.coke.v, q: 2)]);
      final t = await f.sales.dailyTotals(f.sales.today());
      expect(t.grossRevenueCentavos, 3000);
      expect(t.depositsCollectedCentavos, 1000);
      expect(t.netDepositLiabilityCentavos, 1000);
      expect(t.cashNetCentavos, 4000);
    });

    test('history search by receipt number and item', () async {
      final candy = await f.item('Candy', policy: StockPolicy.untracked);
      final gum = await f.item('Bubble Gum', policy: StockPolicy.untracked);
      await f.sell([f.line(candy.v)]);
      await f.sell([f.line(gum.v)], gcash: true);
      final all = await f.sales.watchSales(const SaleFilter()).first;
      expect(all.map((s) => s.receiptNumber), [2, 1]);
      expect(
        (await f.sales.watchSales(const SaleFilter(query: '000001')).first)
            .single
            .firstItem,
        startsWith('Candy'),
      );
      expect(
        (await f.sales.watchSales(const SaleFilter(query: 'bubble')).first)
            .single
            .receiptNumber,
        2,
      );
      expect(
        (await f.sales
                .watchSales(const SaleFilter(method: PaymentMethod.gcash))
                .first)
            .single
            .receiptNumber,
        2,
      );
    });
  });
}
