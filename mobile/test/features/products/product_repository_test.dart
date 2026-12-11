import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/sync/outbox_writer.dart';
import 'package:tindako/features/products/data/demo_catalog.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_errors.dart';
import 'package:tindako/features/products/domain/product_models.dart';

import '../../support/test_database.dart';

NewProduct _product(String name, String sku, {String? barcode}) => NewProduct(
  name: name,
  sku: sku,
  baseUnit: BaseUnit.piece,
  variants: [
    NewVariant(
      label: '1 pc',
      baseQuantity: 1,
      sellingPriceCentavos: 100,
      barcode: barcode,
    ),
  ],
);

class _FailingOutboxWriter extends OutboxWriter {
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
    throw StateError('simulated outbox failure');
  }
}

void main() {
  late AppDatabase db;
  late LocalIdentity identity;
  late DriftProductRepository repo;

  Future<List<ProductPriceView>> search(String q) =>
      repo.watchPriceViews(q).first;

  group('demo catalog search', () {
    setUp(() async {
      final seeded = await openSeededDemo();
      db = seeded.db;
      identity = seeded.identity;
      repo = seeded.repo;
    });
    tearDown(() => db.close());

    test('empty search returns the whole catalog sorted by name', () async {
      final all = await search('');
      expect(all.map((p) => p.name), [
        'Cooking Oil',
        'Egg',
        'Pancit Canton',
        'Rice',
      ]);
    });

    test('cooking oil returns three correctly priced variants', () async {
      final results = await search('mantika');
      expect(results, hasLength(1));
      final oil = results.single;
      expect(oil.variants.map((v) => v.label), ['100 mL', '250 mL', '500 mL']);
      expect(oil.variants.map((v) => v.sellingPriceCentavos), [
        1000,
        2300,
        4500,
      ]);
      expect(oil.variants.every((v) => v.baseQuantity > 0), isTrue);
      expect(oil.variants.every((v) => v.barcode == null), isTrue);
    });

    test('finds by alias, name, SKU and barcode', () async {
      expect((await search('bigas')).single.name, 'Rice');
      expect((await search('Rice')).single.name, 'Rice');
      expect((await search('OIL-001')).single.name, 'Cooking Oil');
      expect((await search('DEMO-NOODLE-001')).single.name, 'Pancit Canton');
    });

    test('is case-insensitive and trims whitespace', () async {
      expect((await search('  MANTIKA  ')).single.name, 'Cooking Oil');
      expect((await search('oil-001')).single.name, 'Cooking Oil');
      expect((await search('demo-noodle')).single.name, 'Pancit Canton');
    });

    test('returns empty list for unknown products', () async {
      expect(await search('sardinas'), isEmpty);
    });

    test('LIKE wildcards in input are treated literally', () async {
      expect(await search('%'), isEmpty);
      expect(await search('_'), isEmpty);
    });

    test('soft-deleted products and variants are excluded', () async {
      final egg = (await search('itlog')).single;
      await (db.update(db.products)..where((p) => p.id.equals(egg.productId)))
          .write(const ProductsCompanion(deletedAtUtc: Value(1)));
      expect(await search('itlog'), isEmpty);

      final oil = (await search('mantika')).single;
      await (db.update(db.productVariants)
            ..where((v) => v.id.equals(oil.variants.first.id)))
          .write(const ProductVariantsCompanion(deletedAtUtc: Value(1)));
      expect((await search('mantika')).single.variants, hasLength(2));
    });

    test('search is scoped to the local store', () async {
      // A second store in the same file (not normally possible in the app).
      await db
          .into(db.stores)
          .insert(
            StoresCompanion.insert(id: 'store-b', name: 'B', createdAtUtc: 0),
          );
      await db
          .into(db.devices)
          .insert(
            DevicesCompanion.insert(
              id: 'device-b',
              storeId: 'store-b',
              createdAtUtc: 0,
            ),
          );
      final otherRepo = DriftProductRepository(
        db,
        const LocalIdentity(
          storeId: 'store-b',
          deviceId: 'device-b',
          storeName: 'B',
          isDemo: true,
        ),
      );
      await otherRepo.createProduct(_product('Sardinas', 'SAR-1'));

      expect(await search('sardinas'), isEmpty);
      expect(
        (await otherRepo.watchPriceViews('').first).single.name,
        'Sardinas',
      );
    });

    test(
      'seeding twice does not duplicate and writes no outbox rows',
      () async {
        final again = await DemoCatalogSeeder(db, identity, repo).seed();
        expect(again, 0);
        expect(await db.select(db.products).get(), hasLength(4));
        expect(await db.select(db.productVariants).get(), hasLength(6));
        expect(await db.select(db.syncOutbox).get(), isEmpty);
      },
    );
  });

  group('constraints and outbox', () {
    setUp(() async {
      db = openMemoryDatabase();
      identity = await IdentityService(db)
          .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
      repo = DriftProductRepository(db, identity);
    });
    tearDown(() => db.close());

    test('multiple products may have no barcode; blanks become null', () async {
      await repo.createProduct(_product('A', 'A-1'));
      await repo.createProduct(_product('B', 'B-1', barcode: ''));
      await repo.createProduct(_product('C', 'C-1', barcode: '   '));

      final variants = await db.select(db.productVariants).get();
      expect(variants, hasLength(3));
      expect(variants.every((v) => v.barcode == null), isTrue);
    });

    test('duplicate non-null barcode within a store is rejected', () async {
      await repo.createProduct(_product('A', 'A-1', barcode: '4800001'));
      await expectLater(
        repo.createProduct(_product('B', 'B-1', barcode: '4800001')),
        throwsA(isA<Exception>()),
      );
    });

    test(
      'duplicate SKU within a store is rejected (case-insensitive)',
      () async {
        await repo.createProduct(_product('A', 'sku-1'));
        await expectLater(
          repo.createProduct(_product('B', ' SKU-1 ')),
          throwsA(isA<Exception>()),
        );
      },
    );

    test('negative price and non-positive quantity are rejected', () async {
      expect(
        () => repo.createProduct(
          const NewProduct(
            name: 'X',
            sku: 'X',
            baseUnit: BaseUnit.piece,
            variants: [
              NewVariant(label: 'x', baseQuantity: 1, sellingPriceCentavos: -1),
            ],
          ),
        ),
        throwsA(isA<ProductException>()),
      );
      expect(
        () => repo.createProduct(
          const NewProduct(
            name: 'X',
            sku: 'X',
            baseUnit: BaseUnit.piece,
            variants: [
              NewVariant(label: 'x', baseQuantity: 0, sellingPriceCentavos: 1),
            ],
          ),
        ),
        throwsA(isA<ProductException>()),
      );
    });

    test('database CHECK constraints back up validation', () async {
      final productId = await repo.createProduct(_product('A', 'A-1'));
      await expectLater(
        db
            .into(db.productVariants)
            .insert(
              ProductVariantsCompanion.insert(
                id: 'bad',
                storeId: identity.storeId,
                productId: productId,
                label: 'bad',
                baseQuantity: 0,
                sellingPriceCentavos: -5,
                createdAtUtc: 0,
                updatedAtUtc: 0,
                version: 1,
              ),
            ),
        throwsA(isA<Exception>()),
      );
    });

    test(
      'variant cannot belong to a different store than its product',
      () async {
        final productId = await repo.createProduct(_product('A', 'A-1'));
        await db
            .into(db.stores)
            .insert(
              StoresCompanion.insert(id: 'store-b', name: 'B', createdAtUtc: 0),
            );
        await expectLater(
          db
              .into(db.productVariants)
              .insert(
                ProductVariantsCompanion.insert(
                  id: 'cross',
                  storeId: 'store-b',
                  productId: productId,
                  label: 'x',
                  baseQuantity: 1,
                  sellingPriceCentavos: 1,
                  createdAtUtc: 0,
                  updatedAtUtc: 0,
                  version: 1,
                ),
              ),
          throwsA(isA<Exception>()),
        );
      },
    );

    test('business write and outbox entries commit together', () async {
      final productId = await repo.createProduct(
        const NewProduct(
          name: 'Cooking Oil',
          sku: 'OIL-001',
          baseUnit: BaseUnit.milliliter,
          variants: [
            NewVariant(
              label: '100 mL',
              baseQuantity: 100,
              sellingPriceCentavos: 1000,
            ),
            NewVariant(
              label: '250 mL',
              baseQuantity: 250,
              sellingPriceCentavos: 2300,
            ),
          ],
        ),
      );

      final outbox = await db.select(db.syncOutbox).get();
      expect(outbox, hasLength(3));
      expect(outbox.every((e) => e.status == OutboxStatus.pending), isTrue);
      expect(outbox.every((e) => e.storeId == identity.storeId), isTrue);
      expect(outbox.every((e) => e.deviceId == identity.deviceId), isTrue);
      expect(
        outbox.every((e) => e.payloadVersion == OutboxWriter.payloadVersion),
        isTrue,
      );
      expect(outbox.map((e) => e.operationId).toSet(), hasLength(3));
      expect(
        outbox
            .where((e) => e.entityType == SyncEntityType.product)
            .single
            .entityId,
        productId,
      );
    });

    test('outbox failure rolls back the business write', () async {
      final failingRepo = DriftProductRepository(
        db,
        identity,
        outbox: _FailingOutboxWriter(),
      );

      await expectLater(
        failingRepo.createProduct(_product('A', 'A-1')),
        throwsStateError,
      );
      expect(await db.select(db.products).get(), isEmpty);
      expect(await db.select(db.productVariants).get(), isEmpty);
      expect(await db.select(db.syncOutbox).get(), isEmpty);
    });

    test('business write failure leaves no outbox entry', () async {
      await repo.createProduct(_product('A', 'A-1'));
      final before = await db.select(db.syncOutbox).get();

      await expectLater(
        repo.createProduct(_product('B', 'A-1')), // duplicate SKU
        throwsA(isA<Exception>()),
      );
      expect(await db.select(db.syncOutbox).get(), hasLength(before.length));
      expect(await db.select(db.products).get(), hasLength(1));
    });

    test('real store writes cannot skip the outbox', () async {
      expect(
        () => repo.createProduct(_product('A', 'A-1'), enqueueSync: false),
        throwsStateError,
      );
    });

    test('demo catalog cannot be seeded into a real store', () async {
      await expectLater(
        DemoCatalogSeeder(db, identity, repo).seed(),
        throwsStateError,
      );
    });
  });
}
