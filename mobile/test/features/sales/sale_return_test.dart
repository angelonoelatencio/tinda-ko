import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/sync/outbox_writer.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/inventory/domain/inventory_models.dart';
import 'package:tindako/features/inventory/domain/stock_math.dart';
import 'package:tindako/features/products/domain/product_models.dart';
import 'package:tindako/features/sales/data/sales_repository.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';
import 'package:tindako/features/sales/domain/sale_records.dart';

import '../../support/sales_fixture.dart';
import '../../support/test_database.dart';

// Day 4.1 compensating returns. Synthetic store data only.

class _FailOnWriter extends OutboxWriter {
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

  Future<StockState> balance(String itemId) async =>
      (await f.inv.getItem(itemId))!.balance;

  Future<void> receive(String itemId, int q, int cost) => f.inv.post(
    (l) => l.receive(
      operationId: f.nextOp(),
      lines: [
        ReceiptLine(itemId: itemId, quantity: q, cost: EnteredCost.known(cost)),
      ],
    ),
  );

  Future<String> ret(
    String saleId,
    Map<String, ReturnDisposition> d, {
    String? op,
    String reason = 'Sira ang pakete',
    bool goods = true,
    bool money = true,
    bool deposits = false,
  }) => f.sales.returnSale(
    ReturnCommand(
      operationId: op ?? f.nextOp(),
      saleId: saleId,
      reason: reason,
      dispositions: d,
      goodsHandled: goods,
      moneyReturned: money,
      depositsReviewed: deposits,
    ),
  );

  ReversalCommand reversal(String id) => ReversalCommand(
    operationId: f.nextOp(),
    targetId: id,
    reason: 'Mali',
    goodsReturned: true,
    moneyReturned: true,
  );

  /// Opening 20 at ₱10; A sells 2 at ₱15, then B sells 3 (plan §5).
  Future<({String pool, String a, String b})> worked() async {
    final sardines = await f.item('Sardinas', policy: StockPolicy.tracked);
    final pool = await f.pool(sardines);
    await f.open(pool, 20, cost: 20000);
    final a = await f.sell([f.line(sardines.v, q: 2)]);
    final b = await f.sell([f.line(sardines.v, q: 3)]);
    return (pool: pool, a: a.saleId, b: b.saleId);
  }

  group('worked example (plan §5)', () {
    test('return after a later sale and receipt: ₱290 for 27 units', () async {
      final w = await worked();
      expect(
        await balance(w.pool),
        const StockState(quantity: 15, unknown: 0, value: 15000),
      );
      await expectLater(
        f.sales.reverseSale(reversal(w.a)),
        _sale(SaleError.reversalUnsafe),
        reason: 'B moved the pool after A',
      );
      final plan = await f.sales.returnPlan(w.a);
      expect(plan.exactReversalPossible, isFalse);
      expect(plan.block, isNull);
      expect(plan.stock.single.quantity, 2);
      expect(plan.stock.single.valueCentavos, 2000);

      await receive(w.pool, 10, 12000);
      expect(
        await balance(w.pool),
        const StockState(quantity: 25, unknown: 0, value: 27000),
      );
      final bRowsBefore = await (db.select(
        db.sales,
      )..where((s) => s.id.equals(w.b))).getSingle();

      final id = await ret(w.a, {w.pool: ReturnDisposition.restock});
      expect(
        await balance(w.pool),
        const StockState(quantity: 27, unknown: 0, value: 29000),
      );
      final r = await (db.select(
        db.saleReturns,
      )..where((x) => x.id.equals(id))).getSingle();
      expect(
        (r.totalCentavos, r.originalCostCentavos, r.recoveredCostCentavos),
        (3000, 2000, 2000),
      );
      expect((r.unrecoveredCostCentavos, r.businessDate), (0, '2026-12-12'));
      final pay = await (db.select(
        db.salePayments,
      )..where((p) => p.returnId.equals(id))).getSingle();
      expect(
        (pay.kind, pay.method, pay.netCentavos),
        ('sale_return', 'cash', -3000),
      );
      final line = await db.select(db.saleReturnLines).getSingle();
      expect(
        (line.disposition, line.stockQuantityDelta, line.stockValueDelta),
        ('restock', 2, 2000),
      );
      // Sale B and sale A themselves are untouched.
      expect(
        await (db.select(db.sales)..where((s) => s.id.equals(w.b))).getSingle(),
        bRowsBefore,
      );
      expect(await f.sales.reconcile(), isEmpty);
      expect(await f.inv.reconcile(), isEmpty);
    });

    test('unusable goods: no restock, cost kept as unrecovered', () async {
      final w = await worked();
      final id = await ret(w.a, {w.pool: ReturnDisposition.notRecoverable});
      expect(
        await balance(w.pool),
        const StockState(quantity: 15, unknown: 0, value: 15000),
      );
      final r = await (db.select(
        db.saleReturns,
      )..where((x) => x.id.equals(id))).getSingle();
      expect((r.recoveredCostCentavos, r.unrecoveredCostCentavos), (0, 2000));
      expect(r.inventoryDocumentId, isNull, reason: 'no stock moved');
      final line = await db.select(db.saleReturnLines).getSingle();
      expect(
        (line.disposition, line.returnMovementId),
        ('not_recoverable', null),
      );
      expect(await f.sales.reconcile(), isEmpty);
    });

    test('unknown cost stays unknown, never assumed zero', () async {
      final noodles = await f.item('Noodles', policy: StockPolicy.tracked);
      final pool = await f.pool(noodles);
      await f.open(pool, 10); // cost unknown
      final s = await f.sell([f.line(noodles.v, q: 2)]);
      await f.sell([f.line(noodles.v)]);
      final id = await ret(s.saleId, {pool: ReturnDisposition.restock});
      expect(
        await balance(pool),
        const StockState(quantity: 9, unknown: 9, value: 0),
      );
      final r = await (db.select(
        db.saleReturns,
      )..where((x) => x.id.equals(id))).getSingle();
      expect((r.originalCostCentavos, r.costIncomplete), (0, true));
      final line = await db.select(db.saleReturnLines).getSingle();
      expect(line.originalUnknownQuantity, 2);
    });
  });

  group('one cancellation per sale', () {
    test('return, then reversal, return or refund are refused', () async {
      final w = await worked();
      const op = 'ret-1';
      final id = await ret(w.a, {w.pool: ReturnDisposition.restock}, op: op);
      expect(
        await ret(w.a, {w.pool: ReturnDisposition.restock}, op: op),
        id,
        reason: 'same operation replays',
      );
      await expectLater(
        ret(w.a, {w.pool: ReturnDisposition.notRecoverable}, op: op),
        _sale(SaleError.operationConflict),
      );
      await expectLater(
        ret(w.a, {w.pool: ReturnDisposition.restock}),
        _sale(SaleError.alreadyReturned),
      );
      await expectLater(
        f.sales.reverseSale(reversal(w.a)),
        _sale(SaleError.alreadyReturned),
      );
      expect(await db.select(db.saleReturns).get(), hasLength(1));
    });

    test('an exactly reversed sale cannot also be returned', () async {
      final w = await worked();
      await f.sales.reverseSale(reversal(w.b));
      await expectLater(
        ret(w.b, {w.pool: ReturnDisposition.restock}),
        _sale(SaleError.alreadyReversed),
      );
      expect((await f.sales.returnPlan(w.b)).block, ReturnBlock.cancelled);
    });

    test('concurrent return and reversal: exactly one wins', () async {
      final w = await worked();
      final results = await Future.wait([
        ret(w.b, {
          w.pool: ReturnDisposition.restock,
        }).then((_) => 'return', onError: (_) => 'refused'),
        f.sales
            .reverseSale(reversal(w.b))
            .then((_) => 'reversal', onError: (_) => 'refused'),
      ]);
      expect(results.where((r) => r != 'refused'), hasLength(1));
      expect(await f.sales.reconcile(), isEmpty);
    });

    test('a refund of a returned sale is refused', () async {
      final coke = await f.item('Softdrink', policy: StockPolicy.tracked);
      final full = await f.pool(coke);
      await f.open(full, 24, cost: 24000);
      final empties = await f.containerPool('Bote');
      await f.open(empties, 0);
      await f.deposit(coke.v, empties);
      final s = await f.sell([f.line(coke.v, q: 2)]);
      await ret(s.saleId, {full: ReturnDisposition.restock}, deposits: true);
      final line = await (db.select(
        db.saleLines,
      )..where((l) => l.saleId.equals(s.saleId))).getSingle();
      await expectLater(
        f.sales.refundDeposit(
          RefundCommand(
            operationId: f.nextOp(),
            saleLineId: line.id,
            containers: 1,
            method: PaymentMethod.cash,
            bottlesReceived: true,
            moneyGiven: true,
          ),
        ),
        _sale(SaleError.alreadyReturned),
      );
    });
  });

  group('checks', () {
    test('reason, confirmations and every disposition are required', () async {
      final w = await worked();
      await expectLater(
        ret(w.a, {w.pool: ReturnDisposition.restock}, reason: '  '),
        _sale(SaleError.reasonRequired),
      );
      await expectLater(
        ret(w.a, {w.pool: ReturnDisposition.restock}, money: false),
        _sale(SaleError.confirmationRequired),
      );
      await expectLater(
        ret(w.a, {w.pool: ReturnDisposition.restock}, goods: false),
        _sale(SaleError.confirmationRequired),
      );
      await expectLater(ret(w.a, {}), _sale(SaleError.dispositionRequired));
      await expectLater(ret('nope', {}), _sale(SaleError.notFound));
      expect(await db.select(db.saleReturns).get(), isEmpty);
    });

    test('service supplies are used up: never restocked', () async {
      final print = await f.item('Printing', kind: SellableKind.service);
      final paper = await f.supply('Bond paper');
      await f.open(paper, 100, cost: 10000);
      await f.linkSupply(print.v, paper, 1);
      final s = await f.sell([f.line(print.v, q: 3)]);
      final plan = await f.sales.returnPlan(s.saleId);
      expect(plan.stock.single.canRestock, isFalse);
      await expectLater(
        ret(s.saleId, {paper: ReturnDisposition.restock}),
        _sale(SaleError.cannotRestock),
      );
      await ret(s.saleId, {paper: ReturnDisposition.notRecoverable});
      expect((await balance(paper)).quantity, 97);
      final r = await db.select(db.saleReturns).getSingle();
      expect(r.unrecoveredCostCentavos, 300);
    });

    test('shared pool: two sizes restock once each, never twice', () async {
      final rice = await f.item(
        'Bigas',
        unit: BaseUnit.gram,
        sizes: [('1/4 kilo', 250, 1500), ('1 kilo', 1000, 5800)],
      );
      final pool = await f.pool(rice, dimension: StockDimension.mass);
      await f.open(pool, 10000, cost: 50000);
      final s = await f.sell([
        f.line(rice.variants[0]),
        f.line(rice.variants[1]),
      ]);
      await f.sell([f.line(rice.variants[0])]);
      final plan = await f.sales.returnPlan(s.saleId);
      expect(plan.stock.single.quantity, 1250);
      await ret(s.saleId, {pool: ReturnDisposition.restock});
      expect((await balance(pool)).quantity, 10000 - 250);
      expect(await db.select(db.saleReturnLines).get(), hasLength(2));
      expect(await f.inv.reconcile(), isEmpty);
    });

    test('GCash sale is refunded with GCash (no cash fallback)', () async {
      final w = await worked();
      final g = await f.sell([
        f.line(
          (await f.products.getProduct(
            (await db.select(db.products).getSingle()).id,
          ))!.variants.single.id,
        ),
      ], gcash: true);
      await f.sell([
        f.line((await db.select(db.productVariants).getSingle()).id),
      ]);
      final id = await ret(g.saleId, {w.pool: ReturnDisposition.restock});
      final pay = await (db.select(
        db.salePayments,
      )..where((p) => p.returnId.equals(id))).getSingle();
      expect((pay.method, pay.netCentavos), ('gcash', -1500));
    });

    test('dated by its own Manila day; the sale day is unchanged', () async {
      final w = await worked();
      now = DateTime.utc(2026, 12, 12, 16, 30); // 00:30 on 13 Dec, Manila
      final id = await ret(w.a, {w.pool: ReturnDisposition.restock});
      final r = await (db.select(
        db.saleReturns,
      )..where((x) => x.id.equals(id))).getSingle();
      expect(r.businessDate, '2026-12-13');
      final sale = await (db.select(
        db.sales,
      )..where((s) => s.id.equals(w.a))).getSingle();
      expect(sale.businessDate, '2026-12-12');
    });
  });

  group('bottle deposits and empties', () {
    Future<({Made coke, String full, String empties})> drinks() async {
      final coke = await f.item('Softdrink', policy: StockPolicy.tracked);
      final full = await f.pool(coke);
      await f.open(full, 24, cost: 24000);
      final empties = await f.containerPool('Bote');
      await f.open(empties, 0);
      await f.deposit(coke.v, empties);
      return (coke: coke, full: full, empties: empties);
    }

    test(
      'empties go back, liability is cancelled, money includes deposit',
      () async {
        final d = await drinks();
        // 2 bottles, 1 empty brought: ₱30 + ₱5 deposit.
        final s = await f.sell([f.line(d.coke.v, q: 2, empties: 1)]);
        await f.sell([f.line(d.coke.v)]); // later sale: exact reversal unsafe
        final plan = await f.sales.returnPlan(s.saleId);
        expect(plan.hasDeposits, isTrue);
        expect(plan.empties.single.quantity, 1);
        await expectLater(
          ret(s.saleId, {d.full: ReturnDisposition.restock}),
          _sale(SaleError.confirmationRequired),
          reason: 'deposit consequences must be reviewed',
        );
        final id = await ret(s.saleId, {
          d.full: ReturnDisposition.restock,
        }, deposits: true);
        expect((await balance(d.empties)).quantity, 0);
        expect((await balance(d.full)).quantity, 23);
        final ev = await (db.select(
          db.depositEvents,
        )..where((e) => e.returnId.equals(id))).getSingle();
        expect(
          (ev.kind, ev.containers, ev.amountCentavos),
          ('sale_returned', -1, -500),
        );
        final pay = await (db.select(
          db.salePayments,
        )..where((p) => p.returnId.equals(id))).getSingle();
        expect(pay.netCentavos, -3500);
        expect(await f.sales.reconcile(), isEmpty);
      },
    );

    test('empties already gone: return refused with an explanation', () async {
      final d = await drinks();
      final s = await f.sell([f.line(d.coke.v, q: 2, empties: 1)]);
      await f.inv.post(
        (l) => l.adjust(
          operationId: f.nextOp(),
          itemId: d.empties,
          quantity: -1,
          reason: AdjustmentReason.loss,
        ),
      );
      final plan = await f.sales.returnPlan(s.saleId);
      expect(plan.block, ReturnBlock.notEnoughEmpties);
      await expectLater(
        ret(s.saleId, {d.full: ReturnDisposition.restock}, deposits: true),
        _sale(SaleError.returnUnsupported),
      );
      expect(await db.select(db.saleReturns).get(), isEmpty);
    });

    test('an active deposit refund blocks the return until undone', () async {
      final d = await drinks();
      final s = await f.sell([f.line(d.coke.v, q: 2)]);
      final line = await (db.select(
        db.saleLines,
      )..where((l) => l.saleId.equals(s.saleId))).getSingle();
      final refund = await f.sales.refundDeposit(
        RefundCommand(
          operationId: f.nextOp(),
          saleLineId: line.id,
          containers: 1,
          method: PaymentMethod.cash,
          bottlesReceived: true,
          moneyGiven: true,
        ),
      );
      await expectLater(
        ret(s.saleId, {d.full: ReturnDisposition.restock}, deposits: true),
        _sale(SaleError.hasRefunds),
      );
      await f.sales.reverseRefund(reversal(refund));
      await ret(s.saleId, {d.full: ReturnDisposition.restock}, deposits: true);
      expect(await f.sales.reconcile(), isEmpty);
    });
  });

  group('atomicity', () {
    Future<List<Object>> footprint() async => [
      for (final t in <TableInfo>[
        db.saleReturns,
        db.saleReturnLines,
        db.salePayments,
        db.depositEvents,
        db.inventoryDocuments,
        db.inventoryMovements,
        db.syncOutbox,
      ])
        (await db.select(t).get()).length,
      for (final b in await db.select(db.inventoryBalances).get())
        (b.quantity, b.valueCentavos),
    ];

    for (final stage in [
      SyncEntityType.inventoryDocument,
      SyncEntityType.inventoryMovement,
      SyncEntityType.saleReturn,
      SyncEntityType.saleReturnLine,
      SyncEntityType.depositEvent,
      SyncEntityType.salePayment,
    ]) {
      test('a failure at $stage leaves no trace', () async {
        final coke = await f.item('Softdrink', policy: StockPolicy.tracked);
        final full = await f.pool(coke);
        await f.open(full, 24, cost: 24000);
        final empties = await f.containerPool('Bote');
        await f.open(empties, 0);
        await f.deposit(coke.v, empties);
        final s = await f.sell([f.line(coke.v, q: 2, empties: 1)]);
        final before = await footprint();
        outbox.failOn = stage;
        await expectLater(
          ret(s.saleId, {full: ReturnDisposition.restock}, deposits: true),
          throwsA(anything),
        );
        expect(await footprint(), before);
        outbox.failOn = null;
        await ret(s.saleId, {full: ReturnDisposition.restock}, deposits: true);
        expect(await f.sales.reconcile(), isEmpty);
      });
    }

    test(
      'outbox order: document, movements, return, lines, deposit, payment',
      () async {
        final w = await worked();
        final before = (await db.select(db.syncOutbox).get()).length;
        await ret(w.a, {w.pool: ReturnDisposition.restock});
        final entries = await (db.select(
          db.syncOutbox,
        )..orderBy([(o) => OrderingTerm.asc(o.sequence)])).get();
        final added = entries.skip(before).toList();
        expect(added.map((e) => e.entityType), [
          'inventory_document',
          'inventory_movement',
          'sale_return',
          'sale_return_line',
          'sale_payment',
        ]);
        expect(
          added.every((e) => e.payloadVersion == OutboxWriter.payloadVersion),
          isTrue,
        );
      },
    );

    test('the demo store returns without outbox entries', () async {
      final demo = await openSeededDemo();
      addTearDown(demo.db.close);
      final g = SalesFixture(demo.db, demo.identity);
      final candy = await g.item('Candy', policy: StockPolicy.untracked);
      final s = await g.sell([g.line(candy.v)]);
      final before = (await demo.db.select(demo.db.syncOutbox).get()).length;
      await g.sales.returnSale(
        ReturnCommand(
          operationId: 'demo-return',
          saleId: s.saleId,
          reason: 'Test',
          dispositions: const {},
          goodsHandled: true,
          moneyReturned: true,
        ),
      );
      expect((await demo.db.select(demo.db.syncOutbox).get()).length, before);
      expect(await demo.db.select(demo.db.saleReturns).get(), hasLength(1));
    });
  });
}
