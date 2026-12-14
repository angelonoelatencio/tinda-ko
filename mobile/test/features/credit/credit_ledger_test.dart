import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/sync/outbox_writer.dart';
import 'package:tindako/features/credit/domain/credit_models.dart';
import 'package:tindako/features/credit/domain/customer_records.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/sales/data/sales_repository.dart';
import 'package:tindako/features/sales/domain/payment.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';
import 'package:tindako/features/sales/domain/sale_records.dart';

import '../../support/sales_fixture.dart';
import '../../support/test_database.dart';

// Day 5 palista / pautang. Synthetic store data only; no customer PII.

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

Matcher _credit(CreditError e) =>
    throwsA(isA<CreditException>().having((x) => x.code, 'code', e));

void main() {
  group('domain', () {
    const a = OpenObligation(
      id: 'a',
      businessDate: '2026-12-02',
      sequence: 5,
      outstandingCentavos: 3000,
    );
    const b = OpenObligation(
      id: 'b',
      businessDate: '2026-12-01',
      sequence: 9,
      outstandingCentavos: 2000,
    );
    const c = OpenObligation(
      id: 'c',
      businessDate: '2026-12-02',
      sequence: 2,
      outstandingCentavos: 1000,
    );

    test('FIFO: oldest business date, then sequence; exact split', () {
      expect(CreditMath.fifo([a, b, c], 4500), const [
        Allocation('b', 2000),
        Allocation('c', 1000),
        Allocation('a', 1500),
      ]);
      expect(
        CreditMath.fifo([
          a,
          b,
          c,
        ], 6000).fold(0, (s, x) => s + x.amountCentavos),
        6000,
      );
    });

    test('FIFO refuses zero, negative and more than owed', () {
      expect(() => CreditMath.fifo([a], 0), _credit(CreditError.invalidAmount));
      expect(
        () => CreditMath.fifo([a], -1),
        _credit(CreditError.invalidAmount),
      );
      expect(
        () => CreditMath.fifo([a, b], 5001),
        _credit(CreditError.exceedsBalance),
      );
      expect(() => CreditMath.fifo([], 1), _credit(CreditError.exceedsBalance));
    });

    test('limits: null unlimited, 0 no credit, equality allowed', () {
      expect(CreditMath.withinLimit(1000000, 999999, null), isTrue);
      expect(CreditMath.withinLimit(0, 1, 0), isFalse);
      expect(CreditMath.withinLimit(18000, 2000, 20000), isTrue);
      expect(CreditMath.withinLimit(18000, 3000, 20000), isFalse);
    });

    test('cancellation equation and dates', () {
      expect(
        CreditMath.cancellationBalanced(
          totalCentavos: 10000,
          paidCentavos: 2000,
          repaidCentavos: 3000,
          noncashCentavos: 0,
          outstandingCentavos: 5000,
        ),
        isTrue,
      );
      expect(
        CreditMath.cancellationBalanced(
          totalCentavos: 10000,
          paidCentavos: 2000,
          repaidCentavos: 3000,
          noncashCentavos: 0,
          outstandingCentavos: 4999,
        ),
        isFalse,
      );
      expect(CreditMath.addDays('2026-12-25', 7), '2027-01-01');
      expect(CreditMath.validDate('2026-02-29'), isFalse);
      expect(CreditMath.validDate('2028-02-29'), isTrue);
      expect(CreditMath.validDate('2026-1-01'), isFalse);
    });

    test('initial payment: change from cash, exact GCash, no shortfall', () {
      final cash = SettledApplied.settle(4000, const CashInput(5000));
      expect((cash.appliedCentavos, cash.changeCentavos), (4000, 1000));
      expect(
        () => SettledApplied.settle(4000, const CashInput(3999)),
        _credit(CreditError.paymentInsufficient),
      );
      expect(
        () => SettledApplied.settle(100, const GcashInput(confirmed: false)),
        _credit(CreditError.gcashNotConfirmed),
      );
      expect(
        SettledApplied.settle(100, const GcashInput(confirmed: true)).method,
        PaymentMethod.gcash,
      );
      expect(
        () => SettledApplied.settle(1000000001, const CashInput(1000000001)),
        _credit(CreditError.amountTooLarge),
      );
    });
  });

  group('repository', () {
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

    Future<int> count(String table) async =>
        (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle())
            .read<int>('n');

    Future<int> balance(String customerId) async =>
        (await f.customers.getCustomer(customerId))!.balanceCentavos;

    Future<void> consistent() async =>
        expect(await f.sales.reconcile(), isEmpty);

    /// A tracked ₱[price] item with 50 in stock.
    Future<({String v, String pool})> stocked(String name, int price) async {
      final m = await f.item(name, price: price, policy: StockPolicy.tracked);
      final pool = await f.pool(m);
      await f.open(pool, 50, cost: 50 * price ~/ 2);
      return (v: m.v, pool: pool);
    }

    test('matrix: credit ₱100, +₱50, cash ₱60, GCash ₱30', () async {
      final kape = await stocked('Kape', 10000);
      final tinapay = await stocked('Tinapay', 5000);
      final ana = await f.customer('Ana');

      final s1 = await f.sellOnCredit(ana, [f.line(kape.v)]);
      expect(s1.creditCentavos, 10000);
      expect(await balance(ana), 10000);
      expect(await f.onHand(kape.pool), 49, reason: 'stock deducted');
      final sale = (await f.sales.getSale(s1.saleId))!;
      expect(sale.method, isNull, reason: 'nothing paid: no method');
      expect(sale.payments, isEmpty, reason: 'no payment row for credit');
      expect(sale.settlement, SaleSettlement.credit);

      await f.sellOnCredit(ana, [f.line(tinapay.v)]);
      expect(await balance(ana), 15000);

      final r = await f.repay(ana, 6000, tendered: 10000);
      expect((r.changeCentavos, r.balanceAfterCentavos), (4000, 9000));
      expect(
        (await f.sales.getSale(s1.saleId))!.settlement,
        SaleSettlement.partlyPaid,
        reason: 'FIFO: the oldest sale is paid first',
      );
      await f.repay(ana, 3000, gcash: true);
      expect(await balance(ana), 6000);

      final t = await f.sales.dailyTotals('2026-12-12');
      expect(t.grossRevenueCentavos, 15000, reason: 'revenue once, at sale');
      expect(t.creditSaleCount, 2);
      expect(t.creditIssuedCentavos, 15000);
      expect(t.cashNetCentavos, 0, reason: 'no sale cash');
      expect(t.collectionsCashCentavos, 6000);
      expect(t.collectionsGcashCentavos, 3000);
      expect(t.cashMovementCentavos, 6000);
      expect(t.gcashMovementCentavos, 3000);
      expect(t.receivablesOutstandingCentavos, 6000);
      await consistent();
    });

    test(
      'initial cash ₱40 of ₱100 with ₱50 tendered: debt 60, change 10',
      () async {
        final kape = await stocked('Kape', 10000);
        final ana = await f.customer('Ana');
        final s = await f.sellOnCredit(
          ana,
          [f.line(kape.v)],
          paid: 4000,
          tendered: 5000,
        );
        expect((s.creditCentavos, s.changeCentavos), (6000, 1000));
        final sale = (await f.sales.getSale(s.saleId))!;
        expect(sale.method, PaymentMethod.cash);
        expect(sale.salePayment!.netCentavos, 4000);
        expect(await balance(ana), 6000);
        final t = await f.sales.dailyTotals('2026-12-12');
        expect((t.cashNetCentavos, t.cashChangeCentavos), (4000, 1000));
        await consistent();
      },
    );

    test('full payment and zero credit are refused: use Cash/GCash', () async {
      final kape = await stocked('Kape', 10000);
      final ana = await f.customer('Ana');
      await expectLater(
        f.sellOnCredit(ana, [f.line(kape.v)], paid: 10000),
        _credit(CreditError.nothingToCredit),
      );
      expect(await count('sales'), 0);
    });

    test(
      'limit ₱200: ₱180 + ₱30 refused with no writes; + ₱20 accepted',
      () async {
        final big = await stocked('Bigas', 18000);
        final c30 = await stocked('Asukal', 3000);
        final c20 = await stocked('Asin', 2000);
        final ana = await f.customer('Ana', limit: 20000);
        await f.sellOnCredit(ana, [f.line(big.v)]);
        final sales = await count('sales');
        final events = await count('customer_debt_events');
        await expectLater(
          f.sellOnCredit(ana, [f.line(c30.v)]),
          _credit(CreditError.creditLimitExceeded),
        );
        expect(await count('sales'), sales);
        expect(await count('customer_debt_events'), events);
        expect(await f.onHand(c30.pool), 50, reason: 'stock untouched');
        await f.sellOnCredit(ana, [f.line(c20.v)]);
        expect(await balance(ana), 20000, reason: 'equality allowed');

        final zero = await f.customer('Ben', limit: 0);
        await expectLater(
          f.sellOnCredit(zero, [f.line(c20.v)]),
          _credit(CreditError.creditLimitExceeded),
        );
        await consistent();
      },
    );

    test(
      'two simultaneous credit sales cannot pass the limit together',
      () async {
        final c15 = await stocked('Gatas', 1500);
        final ana = await f.customer('Ana', limit: 2000);
        final results = await Future.wait([
          f
              .sellOnCredit(ana, [f.line(c15.v)])
              .then((_) => 'ok', onError: (_) => 'no'),
          f
              .sellOnCredit(ana, [f.line(c15.v)])
              .then((_) => 'ok', onError: (_) => 'no'),
        ]);
        expect(results..sort(), ['no', 'ok']);
        expect(await balance(ana), 1500);
        await consistent();
      },
    );

    test(
      'opening debt ₱250: no sale, cash or stock; once per customer; may '
      'exceed the limit, which then blocks credit but not repayment',
      () async {
        final c20 = await stocked('Asin', 2000);
        final ana = await f.customer('Ana', limit: 20000);
        final op = f.nextOp();
        OpeningDebtCommand cmd(String op, {int amount = 25000}) =>
            OpeningDebtCommand(
              operationId: op,
              customerId: ana,
              amountCentavos: amount,
              confirmed: true,
              originalDate: '2026-11-03',
              note: 'Lumang palista p.4',
            );
        final id = await f.customers.postOpening(cmd(op));
        expect(await f.customers.postOpening(cmd(op)), id, reason: 'replay');
        await expectLater(
          f.customers.postOpening(cmd(op, amount: 1)),
          _credit(CreditError.operationConflict),
        );
        await expectLater(
          f.customers.postOpening(cmd(f.nextOp())),
          _credit(CreditError.openingExists),
        );
        expect(await balance(ana), 25000);
        expect(await count('sales'), 0);
        expect(await count('sale_payments'), 0);
        expect(await f.onHand(c20.pool), 50);
        final t = await f.sales.dailyTotals('2026-12-12');
        expect(t.openingDebtCentavos, 25000);
        expect(t.grossRevenueCentavos, 0);
        expect(t.cashMovementCentavos, 0);
        await expectLater(
          f.sellOnCredit(ana, [f.line(c20.v)]),
          _credit(CreditError.creditLimitExceeded),
        );
        await f.repay(ana, 7000);
        await f.sellOnCredit(ana, [f.line(c20.v)]);
        expect(await balance(ana), 20000);
        final st = await f.customers.statement(ana);
        expect(st.lines.first.kind, DebtEventKind.opening);
        expect(st.lines.first.originalDate, '2026-11-03');
        expect(st.lines.map((l) => l.balanceAfterCentavos), [
          25000,
          18000,
          20000,
        ]);
        await expectLater(
          f.customers.postOpening(
            OpeningDebtCommand(
              operationId: f.nextOp(),
              customerId: await f.customer('Ben'),
              amountCentavos: 100,
              confirmed: true,
              originalDate: '2026-12-13',
            ),
          ),
          _credit(CreditError.invalidDate),
          reason: 'no future notebook date',
        );
        await consistent();
      },
    );

    test('bottle deposit must be paid now; only goods are financed', () async {
      final soft = await f.item(
        'Softdrink',
        price: 3000,
        policy: StockPolicy.tracked,
      );
      final pool = await f.pool(soft);
      await f.open(pool, 10, cost: 15000);
      final bote = await f.containerPool('Bote');
      await f.deposit(soft.v, bote);
      final ana = await f.customer('Ana');
      await expectLater(
        f.sellOnCredit(ana, [f.line(soft.v)]),
        _credit(CreditError.depositMustBePaid),
      );
      await expectLater(
        f.sellOnCredit(ana, [f.line(soft.v)], paid: 499),
        _credit(CreditError.depositMustBePaid),
      );
      final s = await f.sellOnCredit(ana, [f.line(soft.v)], paid: 500);
      expect(s.creditCentavos, 3000);
      expect(await balance(ana), 3000);
      final t = await f.sales.dailyTotals('2026-12-12');
      expect(t.grossRevenueCentavos, 3000);
      expect(t.depositsCollectedCentavos, 500);
      expect(t.cashNetCentavos, 500);
      await consistent();
    });

    test('repayment above the balance or with a stale preview is refused '
        'with no writes', () async {
      final kape = await stocked('Kape', 7000);
      final asin = await stocked('Asin', 3000);
      final ana = await f.customer('Ana');
      await f.sellOnCredit(ana, [f.line(asin.v)]);
      await f.sellOnCredit(ana, [f.line(kape.v)]);
      await expectLater(
        f.customers.previewReduction(ana, 10001),
        _credit(CreditError.exceedsBalance),
      );
      final stale = await f.customers.previewReduction(ana, 5000);
      await f.repay(ana, 2000);
      final events = await count('customer_debt_events');
      await expectLater(
        f.customers.repay(
          RepaymentCommand(
            operationId: f.nextOp(),
            customerId: ana,
            amountCentavos: 5000,
            payment: const CashInput(5000),
            expected: stale.plain,
          ),
        ),
        _credit(CreditError.previewChanged),
      );
      await expectLater(
        f.customers.repay(
          RepaymentCommand(
            operationId: f.nextOp(),
            customerId: ana,
            amountCentavos: 8001,
            payment: const CashInput(9000),
            expected: const [],
          ),
        ),
        _credit(CreditError.exceedsBalance),
      );
      expect(await count('customer_debt_events'), events);
      expect(await balance(ana), 8000);
    });

    test('a repayment spanning two sales is allocated oldest first and sums '
        'to the payment', () async {
      final kape = await stocked('Kape', 3000);
      final ana = await f.customer('Ana');
      final s1 = await f.sellOnCredit(ana, [f.line(kape.v)]);
      now = now.add(const Duration(days: 1));
      final s2 = await f.sellOnCredit(ana, [f.line(kape.v, q: 2)]);
      final p = await f.customers.previewReduction(ana, 4000);
      expect(
        [
          for (final a in p.allocations)
            (a.obligation.saleId, a.amountCentavos),
        ],
        [(s1.saleId, 3000), (s2.saleId, 1000)],
      );
      await f.repay(ana, 4000);
      expect(
        (await db
                .customSelect(
                  "SELECT SUM(amount_centavos) AS s FROM customer_debt_allocations",
                )
                .getSingle())
            .read<int>('s'),
        4000,
      );
      expect(
        (await f.sales.getSale(s1.saleId))!.settlement,
        SaleSettlement.settled,
      );
      await consistent();
    });

    test('undo repayment: debt back, money back by method, once', () async {
      final kape = await stocked('Kape', 10000);
      final ana = await f.customer('Ana', limit: 10000);
      await f.sellOnCredit(ana, [f.line(kape.v)]);
      await f.repay(ana, 6000);
      // New credit fills the limit again before the undo.
      await f.sellOnCredit(ana, [f.line(kape.v)], paid: 4000);
      final st = await f.customers.statement(ana);
      final repayment = st.lines.firstWhere(
        (l) => l.kind == DebtEventKind.repayment,
      );
      expect(repayment.undoable, isTrue);
      DebtUndoCommand cmd(String op, {bool money = true}) => DebtUndoCommand(
        operationId: op,
        eventId: repayment.eventId,
        reason: 'Maling suki',
        moneyReturned: money,
      );
      await expectLater(
        f.customers.undo(cmd(f.nextOp(), money: false)),
        _credit(CreditError.confirmationRequired),
      );
      final op = f.nextOp();
      final id = await f.customers.undo(cmd(op));
      expect(await f.customers.undo(cmd(op)), id, reason: 'replay');
      await expectLater(
        f.customers.undo(cmd(f.nextOp())),
        _credit(CreditError.alreadyUndone),
      );
      expect(await balance(ana), 16000, reason: 'over the limit is allowed');
      final t = await f.sales.dailyTotals('2026-12-12');
      expect(t.repaymentRefundCashCentavos, 6000);
      expect(t.collectionsCashCentavos, 6000);
      expect(t.cashMovementCentavos, 4000, reason: '+60 −60 +40 initial');
      expect(t.grossRevenueCentavos, 20000, reason: 'no revenue effect');
      await consistent();
    });

    test(
      'unpaid credit sale return: debt −100, revenue −100, refund 0',
      () async {
        final kape = await stocked('Kape', 10000);
        final ana = await f.customer('Ana');
        final s = await f.sellOnCredit(ana, [f.line(kape.v)]);
        final plan = await f.sales.returnPlan(s.saleId);
        expect(plan.credit!.outstandingCentavos, 10000);
        expect(plan.credit!.paidCentavos, 0);
        await f.sales.returnSale(
          ReturnCommand(
            operationId: f.nextOp(),
            saleId: s.saleId,
            reason: 'Ibinalik',
            dispositions: {kape.pool: ReturnDisposition.restock},
            goodsHandled: true,
            moneyReturned: true,
          ),
        );
        expect(await balance(ana), 0);
        final t = await f.sales.dailyTotals('2026-12-12');
        expect(t.returnedRevenueCentavos, 10000);
        expect(t.netRevenueCentavos, 0);
        expect(t.creditCancelledCentavos, 10000);
        expect(
          t.cashMovementCentavos,
          0,
          reason: 'unpaid debt is not refunded',
        );
        expect(await count('sale_payments'), 0);
        await consistent();
      },
    );

    test('part-paid return: cancels ₱50, refunds ₱20 cash and ₱30 GCash; the '
        'repayment can no longer be undone', () async {
      final kape = await stocked('Kape', 10000);
      final ana = await f.customer('Ana');
      final s = await f.sellOnCredit(ana, [f.line(kape.v)], paid: 2000);
      now = now.add(const Duration(days: 1));
      await f.repay(ana, 3000, gcash: true);
      now = now.add(const Duration(days: 1));
      final plan = await f.sales.returnPlan(s.saleId);
      expect(
        plan.credit!.refundFor(PaymentMethod.cash, plan.paymentMethod),
        2000,
      );
      expect(
        plan.credit!.refundFor(PaymentMethod.gcash, plan.paymentMethod),
        3000,
      );
      expect(plan.credit!.outstandingCentavos, 5000);
      await f.sales.returnSale(
        ReturnCommand(
          operationId: f.nextOp(),
          saleId: s.saleId,
          reason: 'Ibinalik',
          dispositions: {kape.pool: ReturnDisposition.restock},
          goodsHandled: true,
          moneyReturned: true,
        ),
      );
      expect(await balance(ana), 0);
      final t = await f.sales.dailyTotals('2026-12-14');
      expect(t.returnedRevenueCentavos, 10000);
      expect(t.cashMovementCentavos, -2000);
      expect(t.gcashMovementCentavos, -3000);
      expect(t.creditCancelledCentavos, 5000);
      final detail = (await f.sales.getSale(s.saleId))!;
      expect(detail.credit!.repaymentRefundCentavos, 3000);
      expect(detail.credit!.cancelledCentavos, 5000);
      final st = await f.customers.statement(ana);
      final repayment = st.lines.firstWhere(
        (l) => l.kind == DebtEventKind.repayment,
      );
      expect(repayment.undoable, isFalse);
      await expectLater(
        f.customers.undo(
          DebtUndoCommand(
            operationId: f.nextOp(),
            eventId: repayment.eventId,
            reason: 'x',
            moneyReturned: true,
          ),
        ),
        _credit(CreditError.obligationCancelled),
      );
      await consistent();
    });

    test('a repayment spanning two sales is refunded only for the cancelled '
        'sale; its other allocation stays', () async {
      final kape = await stocked('Kape', 3000);
      final asin = await stocked('Asin', 3000);
      final ana = await f.customer('Ana');
      final s1 = await f.sellOnCredit(ana, [f.line(kape.v)]);
      await f.sellOnCredit(ana, [f.line(asin.v)]);
      await f.repay(ana, 4000);
      await f.sales.reverseSale(
        ReversalCommand(
          operationId: f.nextOp(),
          targetId: s1.saleId,
          reason: 'Mali',
          goodsReturned: true,
          moneyReturned: true,
        ),
      );
      expect(await balance(ana), 2000, reason: 'second sale: 30 − 10');
      final t = await f.sales.dailyTotals('2026-12-12');
      expect(t.repaymentRefundCashCentavos, 3000);
      expect(t.creditCancelledCentavos, 0, reason: 's1 was fully repaid');
      await consistent();
    });

    test('exact reversal of an unpaid credit sale cancels the debt', () async {
      final kape = await stocked('Kape', 10000);
      final ana = await f.customer('Ana');
      final s = await f.sellOnCredit(ana, [f.line(kape.v)]);
      await f.sales.reverseSale(
        ReversalCommand(
          operationId: f.nextOp(),
          targetId: s.saleId,
          reason: 'Mali',
          goodsReturned: true,
          moneyReturned: true,
        ),
      );
      expect(await balance(ana), 0);
      expect(await f.onHand(kape.pool), 50);
      final r = await db.select(db.saleReversals).getSingle();
      expect(
        (
          r.paidRefundCentavos,
          r.repaymentRefundCentavos,
          r.creditCancelledCentavos,
        ),
        (0, 0, 10000),
      );
      await consistent();
    });

    test(
      'an active downward correction blocks cancellation until undone',
      () async {
        final kape = await stocked('Kape', 10000);
        final ana = await f.customer('Ana');
        final s = await f.sellOnCredit(ana, [f.line(kape.v)]);
        final p = await f.customers.previewReduction(ana, 1000);
        final corr = await f.customers.correct(
          CorrectionCommand(
            operationId: f.nextOp(),
            customerId: ana,
            amountCentavos: 1000,
            increase: false,
            reason: 'Diskwento ng may-ari',
            expected: p.plain,
          ),
        );
        expect(
          (await f.sales.returnPlan(s.saleId)).block,
          ReturnBlock.noncashCredit,
        );
        await expectLater(
          f.sales.reverseSale(
            ReversalCommand(
              operationId: f.nextOp(),
              targetId: s.saleId,
              reason: 'Mali',
              goodsReturned: true,
              moneyReturned: true,
            ),
          ),
          _credit(CreditError.noncashBlocksCancel),
        );
        await f.customers.undo(
          DebtUndoCommand(
            operationId: f.nextOp(),
            eventId: corr,
            reason: 'Babalik sa dati',
          ),
        );
        expect((await f.sales.returnPlan(s.saleId)).block, isNull);
        await f.sales.reverseSale(
          ReversalCommand(
            operationId: f.nextOp(),
            targetId: s.saleId,
            reason: 'Mali',
            goodsReturned: true,
            moneyReturned: true,
          ),
        );
        expect(await balance(ana), 0);
        await consistent();
      },
    );

    test('corrections: up is a new obligation (no revenue), down never above '
        'the balance; reason required', () async {
      final ana = await f.customer('Ana');
      await expectLater(
        f.customers.correct(
          CorrectionCommand(
            operationId: f.nextOp(),
            customerId: ana,
            amountCentavos: 500,
            increase: true,
            reason: ' ',
          ),
        ),
        _credit(CreditError.reasonRequired),
      );
      await f.customers.correct(
        CorrectionCommand(
          operationId: f.nextOp(),
          customerId: ana,
          amountCentavos: 500,
          increase: true,
          reason: 'Nakalimutang ilista',
        ),
      );
      expect(await balance(ana), 500);
      await expectLater(
        f.customers.previewReduction(ana, 501),
        _credit(CreditError.exceedsBalance),
      );
      final t = await f.sales.dailyTotals('2026-12-12');
      expect((t.debtCorrectionCentavos, t.grossRevenueCentavos), (500, 0));
      await consistent();
    });

    test(
      'duplicate checkout and repayment operations post exactly once',
      () async {
        final kape = await stocked('Kape', 10000);
        final ana = await f.customer('Ana');
        final a = await f.sellOnCredit(ana, [f.line(kape.v)], op: 'same');
        final b = await f.sellOnCredit(ana, [f.line(kape.v)], op: 'same');
        expect(b.replayed, isTrue);
        expect(b.saleId, a.saleId);
        expect(b.creditCentavos, 10000);
        await expectLater(
          f.sellOnCredit(ana, [f.line(kape.v)], op: 'same', paid: 100),
          throwsA(isA<SaleException>()),
        );
        final r1 = await f.repay(ana, 1000, op: 'pay');
        final r2 = await f.repay(ana, 1000, op: 'pay');
        expect(r2.replayed, isTrue);
        expect(r2.repaymentId, r1.repaymentId);
        expect(await balance(ana), 9000);
        expect(await count('customer_repayments'), 1);
      },
    );

    for (final stage in [
      'customer_debt_event',
      'customer_debt_obligation',
      'sale_payment',
    ]) {
      test('a failure at $stage rolls the credit checkout back', () async {
        final kape = await stocked('Kape', 10000);
        final ana = await f.customer('Ana');
        final before = {
          for (final t in ['sales', 'sale_payments', 'customer_debt_events'])
            t: await count(t),
        };
        outbox.failOn = stage;
        await expectLater(
          f.sellOnCredit(ana, [f.line(kape.v)], paid: 1000),
          throwsA(isA<StateError>()),
        );
        outbox.failOn = null;
        for (final e in before.entries) {
          expect(await count(e.key), e.value, reason: e.key);
        }
        expect(await balance(ana), 0);
        expect(await f.onHand(kape.pool), 50);
      });
    }

    for (final stage in [
      'customer_repayment',
      'customer_debt_allocation',
      'customer_repayment_refund',
    ]) {
      test('a failure at $stage rolls the repayment/return back', () async {
        final kape = await stocked('Kape', 10000);
        final ana = await f.customer('Ana');
        final s = await f.sellOnCredit(ana, [f.line(kape.v)]);
        if (stage == 'customer_repayment_refund') await f.repay(ana, 1000);
        final events = await count('customer_debt_events');
        final bal = await balance(ana);
        outbox.failOn = stage;
        await expectLater(
          stage == 'customer_repayment_refund'
              ? f.sales.reverseSale(
                  ReversalCommand(
                    operationId: f.nextOp(),
                    targetId: s.saleId,
                    reason: 'Mali',
                    goodsReturned: true,
                    moneyReturned: true,
                  ),
                )
              : f.repay(ana, 1000),
          throwsA(isA<StateError>()),
        );
        outbox.failOn = null;
        expect(await count('customer_debt_events'), events);
        expect(await balance(ana), bal);
        expect(await count('sale_reversals'), 0);
        await consistent();
      });
    }

    test(
      'a repayment racing a return serializes; ledger stays consistent',
      () async {
        final kape = await stocked('Kape', 10000);
        final ana = await f.customer('Ana');
        final s = await f.sellOnCredit(ana, [f.line(kape.v)]);
        final preview = await f.customers.previewReduction(ana, 4000);
        final results = await Future.wait([
          f.customers
              .repay(
                RepaymentCommand(
                  operationId: f.nextOp(),
                  customerId: ana,
                  amountCentavos: 4000,
                  payment: const CashInput(4000),
                  expected: preview.plain,
                ),
              )
              .then((_) => 'paid', onError: (Object e) => 'refused'),
          f.sales
              .reverseSale(
                ReversalCommand(
                  operationId: f.nextOp(),
                  targetId: s.saleId,
                  reason: 'Mali',
                  goodsReturned: true,
                  moneyReturned: true,
                ),
              )
              .then((_) => 'reversed'),
        ]);
        expect(results.last, 'reversed');
        expect(await balance(ana), 0);
        if (results.first == 'paid') {
          final t = await f.sales.dailyTotals('2026-12-12');
          expect(t.repaymentRefundCashCentavos, 4000, reason: 'money back');
        }
        await consistent();
      },
    );

    test(
      'a repayment after Manila midnight is a collection of the new day',
      () async {
        final kape = await stocked('Kape', 10000);
        final ana = await f.customer('Ana');
        await f.sellOnCredit(ana, [f.line(kape.v)]);
        now = DateTime.utc(2026, 12, 12, 16, 5); // 00:05 on 13 Dec, Manila
        await f.repay(ana, 2500);
        final d12 = await f.sales.dailyTotals('2026-12-12');
        final d13 = await f.sales.dailyTotals('2026-12-13');
        expect(
          (d12.collectionsCashCentavos, d13.collectionsCashCentavos),
          (0, 2500),
        );
        expect(d13.grossRevenueCentavos, 0, reason: 'no revenue twice');
        expect(
          (
            d12.receivablesOutstandingCentavos,
            d13.receivablesOutstandingCentavos,
          ),
          (10000, 7500),
        );
      },
    );

    test('customers: name required, duplicates warned not merged, archive '
        'only at zero, archived cannot buy on credit', () async {
      final kape = await stocked('Kape', 1000);
      await expectLater(f.customer('  '), _credit(CreditError.nameRequired));
      final a = await f.customer('Maria Santos');
      expect(await f.customers.sameNameCount('maria  santos'), 1);
      final b = await f.customer('Maria Santos');
      expect(a, isNot(b));
      await f.sellOnCredit(a, [f.line(kape.v)]);
      await expectLater(
        f.customers.archive(a),
        _credit(CreditError.balanceNotZero),
      );
      await f.customers.archive(b);
      await expectLater(
        f.sellOnCredit(b, [f.line(kape.v)]),
        _credit(CreditError.customerArchived),
      );
      final archived = await f.customers
          .watchCustomers(filter: CustomerFilter.archived)
          .first;
      expect(archived.map((c) => c.id), [b]);
      await f.customers.reactivate(b);
      final owing = await f.customers
          .watchCustomers(filter: CustomerFilter.owing, query: 'MARIA')
          .first;
      expect(owing.map((c) => c.id), [a]);
      final detail = (await f.customers.getCustomer(a))!;
      await f.customers.update(
        a,
        detail.version,
        const CustomerInput(name: 'Maria Santos', alias: 'Aling Maria'),
      );
      await expectLater(
        f.customers.update(a, detail.version, const CustomerInput(name: 'X')),
        _credit(CreditError.operationConflict),
        reason: 'stale version',
      );
      final totals = await f.customers.watchTotals().first;
      expect((totals.outstandingCentavos, totals.owing), (1000, 1));
      await consistent();
    });

    test('outbox: payload v7 entries in dependency order', () async {
      final kape = await stocked('Kape', 10000);
      final ana = await f.customer('Ana');
      final before = await count('sync_outbox');
      await f.sellOnCredit(ana, [f.line(kape.v)]);
      await f.repay(ana, 1000);
      final rows = await (db.select(
        db.syncOutbox,
      )..orderBy([(o) => OrderingTerm.asc(o.sequence)])).get();
      final added = rows.skip(before).toList();
      expect(added.every((e) => e.payloadVersion == 7), isTrue);
      final types = added.map((e) => e.entityType).toList();
      int at(String t) => types.indexOf(t);
      expect(at('sale'), lessThan(at('customer_debt_event')));
      expect(
        at('customer_debt_event'),
        lessThan(at('customer_debt_obligation')),
      );
      expect(
        types.lastIndexOf('customer_debt_event'),
        lessThan(at('customer_repayment')),
      );
      expect(
        at('customer_repayment'),
        lessThan(at('customer_debt_allocation')),
      );
    });

    test('the demo store writes no outbox for the palista', () async {
      final demoDb = openMemoryDatabase();
      final demo = await IdentityService(demoDb)
          .ensureInitialized(defaultStoreName: 'Demo', isDemo: true);
      final g = SalesFixture(demoDb, demo, clock: () => now);
      final m = await g.item(
        'Kape',
        price: 1000,
        policy: StockPolicy.untracked,
      );
      final ana = await g.customer('Ana');
      await g.sellOnCredit(ana, [g.line(m.v)]);
      await g.repay(ana, 500);
      expect(await demoDb.select(demoDb.syncOutbox).get(), isEmpty);
      await demoDb.close();
    });

    test('statement: balance before a period and running balance', () async {
      final kape = await stocked('Kape', 1000);
      final ana = await f.customer('Ana');
      await f.sellOnCredit(ana, [f.line(kape.v)]);
      now = now.add(const Duration(days: 3));
      await f.sellOnCredit(ana, [f.line(kape.v, q: 2)], due: '2026-12-20');
      await f.repay(ana, 500);
      final st = await f.customers.statement(ana, from: '2026-12-15');
      expect(st.balanceBeforeCentavos, 1000);
      expect(st.lines.map((l) => l.balanceAfterCentavos), [3000, 2500]);
      expect(st.totals.creditCentavos, 3000);
      expect(st.totals.repaidCentavos, 500);
      expect(st.obligations.map((o) => o.outstandingCentavos), [500, 2000]);
      expect(st.obligations.last.dueDate, '2026-12-20');
      expect(st.obligations.last.overdueOn('2026-12-21'), isTrue);
      await expectLater(
        f.sellOnCredit(ana, [f.line(kape.v)], due: '2026-12-01'),
        _credit(CreditError.invalidDate),
        reason: 'due date in the past',
      );
    });
  });
}
