import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/session/write_lock.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/inventory/domain/inventory_models.dart';
import 'package:tindako/features/sales/data/deposit_opening_repository.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';

import '../../support/sales_fixture.dart';
import '../../support/test_database.dart';

// Day 4.1 opening bottle deposits. Synthetic store data only.

Matcher _sale(SaleError e) =>
    throwsA(isA<SaleException>().having((x) => x.code, 'code', e));

void main() {
  late AppDatabase db;
  late LocalIdentity identity;
  late SalesFixture f;
  late DepositOpeningRepository repo;
  var n = 0;
  String op() => 'open-op-${++n}';

  setUp(() async {
    db = openMemoryDatabase();
    identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
    f = SalesFixture(db, identity);
    repo = DepositOpeningRepository(
      db,
      identity,
      clock: () => DateTime.utc(2026, 12, 12, 2),
    );
  });
  tearDown(() => db.close());

  Future<({String b8, String b1l})> pools() async {
    final b8 = await f.containerPool('Bote 8oz');
    await f.open(b8, 0);
    final b1l = await f.containerPool('Bote 1L');
    await f.open(b1l, 0);
    return (b8: b8, b1l: b1l);
  }

  Future<String> open(
    ({String b8, String b1l}) p, {
    String? id,
    bool confirmed = true,
  }) => repo.postOpening(
    OpeningCommand(
      operationId: id ?? op(),
      confirmed: confirmed,
      cohorts: [
        OpeningCohortInput(
          containerItemId: p.b8,
          rateCentavos: 500,
          containers: 12,
        ),
        OpeningCohortInput(
          containerItemId: p.b1l,
          rateCentavos: 300,
          containers: 10,
          reference: 'Aling Nena',
        ),
      ],
    ),
  );

  Future<String> refund(String cohort, int k, {bool gcash = false}) =>
      repo.refund(
        operationId: op(),
        cohortId: cohort,
        containers: k,
        method: gcash ? PaymentMethod.gcash : PaymentMethod.cash,
        bottlesReceived: true,
        moneyGiven: true,
      );

  Future<int> onHand(String item) async =>
      (await f.inv.getItem(item))!.balance.quantity;

  test('opening: rate cohorts, no revenue, cash or stock', () async {
    final p = await pools();
    final before = (await db.select(db.inventoryMovements).get()).length;
    await open(p);
    final cohorts = await repo.cohorts();
    expect(
      [
        for (final c in cohorts)
          (c.rateCentavos, c.outstandingContainers, c.outstandingCentavos),
      ],
      [(500, 12, 6000), (300, 10, 3000)],
    );
    expect(cohorts[1].reference, 'Aling Nena');
    expect(await db.select(db.sales).get(), isEmpty);
    expect(await db.select(db.salePayments).get(), isEmpty);
    expect((await db.select(db.inventoryMovements).get()).length, before);
    expect(await onHand(p.b8), 0);
    final types = [
      for (final o
          in await (db.select(db.syncOutbox)
                ..where((o) => o.entityType.like('deposit_opening%'))
                ..orderBy([(o) => OrderingTerm.asc(o.sequence)]))
              .get())
        o.entityType,
    ];
    expect(types, [
      'deposit_opening_batch',
      'deposit_opening_cohort',
      'deposit_opening_event',
      'deposit_opening_cohort',
      'deposit_opening_event',
    ]);
    expect(await f.sales.reconcile(), isEmpty);
  });

  test('opening is confirmed, once, and never double-imported', () async {
    final p = await pools();
    await expectLater(
      open(p, confirmed: false),
      _sale(SaleError.confirmationRequired),
    );
    final id = await open(p, id: 'batch-1');
    expect(await open(p, id: 'batch-1'), id, reason: 'retry replays');
    await expectLater(open(p), _sale(SaleError.openingExists));
    expect(await db.select(db.depositOpeningBatches).get(), hasLength(1));
    expect(await db.select(db.depositOpeningCohorts).get(), hasLength(2));
  });

  test('only empty-bottle pools; never a future date', () async {
    final soda = await f.item('Softdrink', policy: StockPolicy.tracked);
    final pool = await f.pool(soda);
    await expectLater(
      repo.postOpening(
        OpeningCommand(
          operationId: op(),
          confirmed: true,
          cohorts: [
            OpeningCohortInput(
              containerItemId: pool,
              rateCentavos: 500,
              containers: 1,
            ),
          ],
        ),
      ),
      _sale(SaleError.depositSetupNeeded),
    );
    final p = await pools();
    await expectLater(
      repo.postOpening(
        OpeningCommand(
          operationId: op(),
          confirmed: true,
          businessDate: '2026-12-13',
          cohorts: [
            OpeningCohortInput(
              containerItemId: p.b8,
              rateCentavos: 500,
              containers: 1,
            ),
          ],
        ),
      ),
      _sale(SaleError.invalidQuantity),
    );
    expect(await db.select(db.depositOpeningBatches).get(), isEmpty);
  });

  test('plan example: ₱60 owed, return 3 → ₱15 out, ₱45 left', () async {
    final p = await pools();
    await open(p);
    final c = (await repo.cohorts()).first;
    final id = await refund(c.id, 3);
    final e = await (db.select(
      db.depositOpeningEvents,
    )..where((x) => x.id.equals(id))).getSingle();
    expect(
      (e.containers, e.amountCentavos, e.paymentMethod),
      (-3, -1500, 'cash'),
    );
    final after = (await repo.cohorts()).first;
    expect((after.outstandingContainers, after.outstandingCentavos), (9, 4500));
    expect(after.refundedContainers, 3);
    final empties = (await f.inv.getItem(p.b8))!.balance;
    expect((empties.quantity, empties.unknown, empties.value), (3, 3, 0));
    expect(await db.select(db.sales).get(), isEmpty, reason: 'no revenue');
    await expectLater(
      refund(c.id, 10),
      _sale(SaleError.refundExceedsRemaining),
    );
    await expectLater(
      repo.refund(
        operationId: op(),
        cohortId: c.id,
        containers: 1,
        method: PaymentMethod.cash,
        bottlesReceived: false,
        moneyGiven: true,
      ),
      _sale(SaleError.confirmationRequired),
    );
    expect(await f.sales.reconcile(), isEmpty);
    expect(await f.inv.reconcile(), isEmpty);
  });

  test('GCash refund is recorded as a manual GCash payout', () async {
    final p = await pools();
    await open(p);
    final c = (await repo.cohorts())[1];
    final id = await refund(c.id, 2, gcash: true);
    final e = await (db.select(
      db.depositOpeningEvents,
    )..where((x) => x.id.equals(id))).getSingle();
    expect((e.paymentMethod, e.amountCentavos), ('gcash', -600));
  });

  test('adjustments are audited and never go below zero', () async {
    final p = await pools();
    await open(p);
    final c = (await repo.cohorts()).first;
    await refund(c.id, 3);
    await expectLater(
      repo.adjust(
        operationId: op(),
        cohortId: c.id,
        containers: -10,
        reason: 'Mali ang bilang',
      ),
      _sale(SaleError.liabilityNegative),
    );
    await expectLater(
      repo.adjust(
        operationId: op(),
        cohortId: c.id,
        containers: 2,
        reason: ' ',
      ),
      _sale(SaleError.reasonRequired),
    );
    await repo.adjust(
      operationId: op(),
      cohortId: c.id,
      containers: -9,
      reason: 'Bilang muli',
    );
    expect((await repo.cohorts()).first.outstandingContainers, 0);
    await repo.adjust(
      operationId: op(),
      cohortId: c.id,
      containers: 2,
      reason: 'Nakalimutan',
    );
    expect((await repo.cohorts()).first.outstandingContainers, 2);
    // The posted cohort itself is never edited.
    final row = await (db.select(
      db.depositOpeningCohorts,
    )..where((x) => x.id.equals(c.id))).getSingle();
    expect(row.openingContainers, 12);
    expect(await f.sales.reconcile(), isEmpty);
  });

  test(
    'undo a refund: exact, once, and only while the pool is still',
    () async {
      final p = await pools();
      await open(p);
      final c = (await repo.cohorts()).first;
      final r1 = await refund(c.id, 3);
      await repo.undoRefund(
        operationId: op(),
        refundEventId: r1,
        reason: 'Hindi pala amin ang bote',
        bottlesReturned: true,
        moneyReturned: true,
      );
      expect((await repo.cohorts()).first.outstandingContainers, 12);
      expect(await onHand(p.b8), 0);
      await expectLater(
        repo.undoRefund(
          operationId: op(),
          refundEventId: r1,
          reason: 'Ulit',
          bottlesReturned: true,
          moneyReturned: true,
        ),
        _sale(SaleError.alreadyReversed),
      );
      final r2 = await refund(c.id, 2);
      await f.inv.post(
        (l) => l.adjust(
          operationId: f.nextOp(),
          itemId: p.b8,
          quantity: -1,
          reason: AdjustmentReason.loss,
        ),
      );
      await expectLater(
        repo.undoRefund(
          operationId: op(),
          refundEventId: r2,
          reason: 'Mali',
          bottlesReturned: true,
          moneyReturned: true,
        ),
        _sale(SaleError.reversalUnsafe),
      );
      expect(await f.sales.reconcile(), isEmpty);
    },
  );

  test('concurrent refunds cannot overdraw a cohort', () async {
    final p = await pools();
    final lock = WriteLock();
    final a = DepositOpeningRepository(db, identity, lock: lock);
    final b = DepositOpeningRepository(db, identity, lock: lock);
    await a.postOpening(
      OpeningCommand(
        operationId: op(),
        confirmed: true,
        cohorts: [
          OpeningCohortInput(
            containerItemId: p.b8,
            rateCentavos: 500,
            containers: 9,
          ),
        ],
      ),
    );
    final c = (await a.cohorts()).single;
    Future<String> go(DepositOpeningRepository r) => r
        .refund(
          operationId: op(),
          cohortId: c.id,
          containers: 6,
          method: PaymentMethod.cash,
          bottlesReceived: true,
          moneyGiven: true,
        )
        .then((_) => 'ok', onError: (_) => 'refused');
    expect((await Future.wait([go(a), go(b)]))..sort(), ['ok', 'refused']);
    expect((await a.cohorts()).single.outstandingContainers, 3);
  });

  test('a cohort with a wrong rate is reported by reconciliation', () async {
    final p = await pools();
    await open(p);
    final c = (await repo.cohorts()).first;
    await db.customStatement(
      "INSERT INTO deposit_opening_events (id, store_id, device_id, cohort_id, "
      "operation_id, payload_hash, kind, containers, rate_centavos, "
      "amount_centavos, reason, business_date, posted_at_utc) VALUES ('bad', "
      "'${identity.storeId}', '${identity.deviceId}', '${c.id}', 'x', 'h', "
      "'adjustment', 1, 400, 400, 'x', '2026-12-12', 1)",
    );
    expect(await f.sales.reconcile(), ['bad']);
  });

  test('persists across a restart', () async {
    final dir = await Directory.systemTemp.createTemp('tk_open');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/store.sqlite');
    var fileDb = AppDatabase(NativeDatabase(file));
    final id = await IdentityService(fileDb)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
    final g = SalesFixture(fileDb, id);
    final pool = await g.containerPool('Bote');
    await g.open(pool, 0);
    await DepositOpeningRepository(fileDb, id).postOpening(
      OpeningCommand(
        operationId: 'o',
        confirmed: true,
        cohorts: [
          OpeningCohortInput(
            containerItemId: pool,
            rateCentavos: 500,
            containers: 4,
          ),
        ],
      ),
    );
    await fileDb.close();
    fileDb = AppDatabase(NativeDatabase(file));
    final again = await DepositOpeningRepository(fileDb, id).cohorts();
    expect(again.single.outstandingCentavos, 2000);
    await fileDb.close();
  });

  test('the demo store writes no outbox entries', () async {
    final demo = await openSeededDemo();
    addTearDown(demo.db.close);
    final g = SalesFixture(demo.db, demo.identity);
    final pool = await g.containerPool('Bote');
    await g.open(pool, 0);
    final before = (await demo.db.select(demo.db.syncOutbox).get()).length;
    await DepositOpeningRepository(demo.db, demo.identity).postOpening(
      OpeningCommand(
        operationId: 'o',
        confirmed: true,
        cohorts: [
          OpeningCohortInput(
            containerItemId: pool,
            rateCentavos: 500,
            containers: 4,
          ),
        ],
      ),
    );
    expect((await demo.db.select(demo.db.syncOutbox).get()).length, before);
  });
}
