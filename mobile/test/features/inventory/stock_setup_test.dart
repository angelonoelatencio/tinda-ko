import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/inventory/domain/inventory_models.dart';
import 'package:tindako/features/products/domain/product_models.dart';

import '../../support/sales_fixture.dart';
import '../../support/test_database.dart';

// Day 4.1 "I-set ang Stock" queue. Synthetic data only.

void main() {
  late AppDatabase db;
  late SalesFixture f;

  setUp(() async {
    db = openMemoryDatabase();
    final LocalIdentity identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
    f = SalesFixture(db, identity);
  });
  tearDown(() => db.close());

  Future<List<(String, StockSetupReason, String)>> queue({
    String q = '',
    bool empty = true,
  }) async => [
    for (final e in await f.inv.setupQueue(query: q, includeEmpty: empty))
      (e.name, e.reason, e.sizes.join('|')),
  ];

  test('lists each reason once, with the sizes it covers', () async {
    final none = await f.item(
      'Asukal',
      policy: StockPolicy.tracked,
      sizes: [('1/4 kg', 250, 2000), ('1/2 kg', 500, 3800)],
    );
    final notCounted = await f.item('Bigas', policy: StockPolicy.tracked);
    await f.pool(notCounted);
    final off = await f.item('Kape', policy: StockPolicy.tracked);
    final offPool = await f.pool(off);
    await f.open(offPool, 0);
    final item = (await f.inv.getItem(offPool))!;
    await f.inv.post(
      (l) => l.updateItem(
        offPool,
        expectedVersion: item.version,
        threshold: 0,
        label: null,
        active: false,
      ),
    );
    final zero = await f.item(
      'Mantika',
      policy: StockPolicy.bulkShared,
      unit: BaseUnit.milliliter,
      sizes: [('250 mL', 250, 3000), ('1 L', 1000, 11000)],
    );
    await f.open(await f.pool(zero), 0);
    final ok = await f.item('Sabon', policy: StockPolicy.tracked);
    await f.open(await f.pool(ok), 3);
    await f.item('Load', kind: SellableKind.service);
    await f.item('Yelo', policy: StockPolicy.untracked);
    expect(none.variants, hasLength(2));

    expect(await queue(), [
      ('Asukal', StockSetupReason.noPool, '1/4 kg|1/2 kg'),
      ('Bigas', StockSetupReason.notCounted, '1 pc'),
      ('Kape', StockSetupReason.inactive, '1 pc'),
      // A shared pool is one row, counted once.
      ('Mantika', StockSetupReason.zeroStock, '250 mL|1 L'),
    ]);
    expect(await queue(empty: false), hasLength(3));
    expect(await queue(q: 'bigas'), [
      ('Bigas', StockSetupReason.notCounted, '1 pc'),
    ]);
  });

  test('setupFor finds the row of one size; ready sizes have none', () async {
    final a = await f.item(
      'Gatas',
      policy: StockPolicy.tracked,
      sizes: [('Maliit', 1, 1500), ('Malaki', 1, 4000)],
    );
    await f.open(await f.poolFor(a, a.variants[0], 1), 4);
    expect(await f.inv.setupFor(a.variants[0]), isNull);
    final row = await f.inv.setupFor(a.variants[1]);
    expect(row?.reason, StockSetupReason.noPool);
    expect(row?.sizes, ['Malaki']);
    final p = await f.poolFor(a, a.variants[1], 1);
    expect(
      (await f.inv.setupFor(a.variants[1]))?.reason,
      StockSetupReason.notCounted,
    );
    await f.open(p, 2);
    expect(await f.inv.setupFor(a.variants[1]), isNull);
    expect(await f.inv.reconcile(), isEmpty);
  });
}
