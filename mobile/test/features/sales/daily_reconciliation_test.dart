import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/sales/data/deposit_opening_repository.dart';
import 'package:tindako/features/sales/data/sales_repository.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';
import 'package:tindako/features/sales/domain/sale_records.dart';

import '../../support/sales_fixture.dart';
import '../../support/test_database.dart';

// Day 4.1 read-only reconciliation (plan §11). Synthetic data only.

void main() {
  late AppDatabase db;
  late LocalIdentity identity;
  late SalesFixture f;
  late DepositOpeningRepository opening;
  // Day 1 = 2026-12-11 (Manila 10:00).
  var now = DateTime.utc(2026, 12, 11, 2);

  setUp(() async {
    now = DateTime.utc(2026, 12, 11, 2);
    db = openMemoryDatabase();
    identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
    f = SalesFixture(db, identity, clock: () => now);
    opening = DepositOpeningRepository(db, identity, clock: () => now);
  });
  tearDown(() => db.close());

  Future<String> depositLine(String saleId) async =>
      (await (db.select(db.saleLines)..where(
                (l) =>
                    l.saleId.equals(saleId) &
                    l.containersCharged.isBiggerThanValue(0),
              ))
              .getSingle())
          .id;

  Future<DailyTotals> day(String d) => f.sales.dailyTotals(d);

  test('plan §11 worked example across two Manila days', () async {
    final soda = await f.item(
      'Softdrink',
      price: 1500,
      policy: StockPolicy.tracked,
    );
    final pool = await f.pool(soda);
    await f.open(pool, 20, cost: 16000);
    final empties = await f.containerPool('Bote');
    await f.open(empties, 0);
    await f.deposit(soda.v, empties);
    final chips = await f.item(
      'Chichirya',
      price: 3000,
      policy: StockPolicy.tracked,
    );
    await f.open(await f.pool(chips), 5, cost: 10000);

    // Day 1: ₱30 + ₱10 deposits, tender ₱50, change ₱10.
    final s1 = await f.sell([f.line(soda.v, q: 2)], tendered: 5000);
    final s2 = await f.sell([f.line(chips.v)], tendered: 3000);
    var t = await day('2026-12-11');
    expect(t.grossRevenueCentavos, 6000);
    expect((t.cashTenderedCentavos, t.cashChangeCentavos), (8000, 1000));
    expect(t.cashNetCentavos, 7000, reason: '₱40 + ₱30 kept');
    expect(t.netDepositLiabilityCentavos, 1000);
    expect(t.saleDepositsOutstandingCentavos, 1000);

    // Day 2 (after Manila midnight): one bottle back, and the chips
    // returned in full (exact reversal still possible but a return is
    // what the seller chose).
    now = DateTime.utc(2026, 12, 11, 16, 30); // 00:30 on 12 Dec Manila
    await f.sales.refundDeposit(
      RefundCommand(
        operationId: f.nextOp(),
        saleLineId: await depositLine(s1.saleId),
        containers: 1,
        method: PaymentMethod.cash,
        bottlesReceived: true,
        moneyGiven: true,
      ),
    );
    await f.sales.returnSale(
      ReturnCommand(
        operationId: f.nextOp(),
        saleId: s2.saleId,
        reason: 'Expired',
        dispositions: {
          (await f.sales.returnPlan(s2.saleId)).stock.single.itemId:
              ReturnDisposition.notRecoverable,
        },
        goodsHandled: true,
        moneyReturned: true,
      ),
    );
    // Opening liability: ₱60 owed, no cash and no sales.
    await opening.postOpening(
      OpeningCommand(
        operationId: 'opening',
        confirmed: true,
        cohorts: [
          OpeningCohortInput(
            containerItemId: empties,
            rateCentavos: 500,
            containers: 12,
          ),
        ],
      ),
    );

    t = await day('2026-12-12');
    expect(t.saleCount, 0);
    expect(t.grossRevenueCentavos, 0);
    expect((t.returnCount, t.returnedRevenueCentavos), (1, 3000));
    expect(t.netRevenueCentavos, -3000, reason: 'return lowers day 2');
    expect(t.depositsRefundedCentavos, 500);
    expect(t.cashNetCentavos, -3500, reason: '₱5 refund + ₱30 return');
    expect(t.cashMovementCentavos, -3500, reason: 'opening moves no cash');
    expect(t.saleDepositsOutstandingCentavos, 500);
    expect(t.openingDepositsOutstandingCentavos, 6000);
    expect(t.depositsOutstandingCentavos, 6500);
    expect(t.returnUnrecoveredCostCentavos, 2000);
    expect(t.returnRecoveredCostCentavos, 0);

    // Day 1 is unchanged by the day-2 events.
    final d1 = await day('2026-12-11');
    expect((d1.netRevenueCentavos, d1.cashNetCentavos), (6000, 7000));
    expect(d1.saleDepositsOutstandingCentavos, 1000);
    expect(d1.openingDepositsOutstandingCentavos, 0);
    expect(await f.sales.reconcile(), isEmpty);
  });

  test('opening refunds and undo by method; adjustments signed', () async {
    final empties = await f.containerPool('Bote');
    await f.open(empties, 0);
    await opening.postOpening(
      OpeningCommand(
        operationId: 'o',
        confirmed: true,
        cohorts: [
          OpeningCohortInput(
            containerItemId: empties,
            rateCentavos: 500,
            containers: 12,
          ),
        ],
      ),
    );
    final c = (await opening.cohorts()).single;
    Future<String> refund(int n, PaymentMethod m) => opening.refund(
      operationId: f.nextOp(),
      cohortId: c.id,
      containers: n,
      method: m,
      bottlesReceived: true,
      moneyGiven: true,
    );
    await refund(3, PaymentMethod.cash);
    final g = await refund(2, PaymentMethod.gcash);
    await opening.adjust(
      operationId: f.nextOp(),
      cohortId: c.id,
      containers: -1,
      reason: 'Bilang muli',
    );
    var t = await day('2026-12-11');
    expect(t.openingRefundCount, 2);
    expect(
      (t.openingRefundCashCentavos, t.openingRefundGcashCentavos),
      (1500, 1000),
    );
    expect((t.cashMovementCentavos, t.gcashMovementCentavos), (-1500, -1000));
    expect(t.openingAdjustmentCentavos, -500);
    expect(t.openingDepositsOutstandingCentavos, 3000);
    expect(t.grossRevenueCentavos, 0);

    await opening.undoRefund(
      operationId: f.nextOp(),
      refundEventId: g,
      reason: 'Mali',
      bottlesReturned: true,
      moneyReturned: true,
    );
    t = await day('2026-12-11');
    expect(t.openingRefundGcashCentavos, 0, reason: 'undo nets out');
    expect(t.openingDepositsOutstandingCentavos, 4000);
  });

  test('watchDailyTotals updates on returns and opening events', () async {
    final empties = await f.containerPool('Bote');
    await f.open(empties, 0);
    final seen = <int>[];
    final sub = f.sales
        .watchDailyTotals('2026-12-11')
        .listen((t) => seen.add(t.openingDepositsOutstandingCentavos));
    await pumpEventQueue();
    await opening.postOpening(
      OpeningCommand(
        operationId: 'o',
        confirmed: true,
        cohorts: [
          OpeningCohortInput(
            containerItemId: empties,
            rateCentavos: 500,
            containers: 2,
          ),
        ],
      ),
    );
    await pumpEventQueue();
    await sub.cancel();
    expect(seen.last, 1000);
  });
}
