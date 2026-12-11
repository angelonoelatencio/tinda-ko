import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/sync/outbox_writer.dart';
import 'package:tindako/features/products/data/category_repository.dart';
import 'package:tindako/features/products/data/photo_storage.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_errors.dart';
import 'package:tindako/features/products/domain/product_models.dart';
import 'package:tindako/features/store/data/store_repository.dart';

import '../../support/test_database.dart';

/// Fails on the [failOn]-th enqueue (1-based) to prove atomic rollback.
class _FailAfterWriter extends OutboxWriter {
  _FailAfterWriter(this.failOn);
  final int failOn;
  int calls = 0;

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
    if (++calls == failOn) throw StateError('injected outbox failure');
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

Matcher _code(ProductErrorCode c) =>
    throwsA(isA<ProductException>().having((e) => e.code, 'code', c));

const _oil = ProductInput(
  name: 'Cooking Oil',
  alias: 'Mantika',
  sku: 'oil-001',
  baseUnit: BaseUnit.milliliter,
  variants: [
    VariantInput(
      label: '250 mL',
      baseQuantity: 250,
      sellingPriceCentavos: 2300,
      cost: VariantCost.bulk(
        bulkCostCentavos: 35000,
        bulkQuantity: 5000,
        packagingCostCentavos: 200,
      ),
    ),
    VariantInput(label: '1 L', baseQuantity: 1000, sellingPriceCentavos: 8500),
    VariantInput(
      label: '5 L (maramihan)',
      baseQuantity: 5000,
      sellingPriceCentavos: 38000,
      barcode: '004800',
    ),
  ],
);

/// Turns a detail back into an edit input (what the form does).
ProductInput _asInput(ProductDetail d, {List<VariantInput>? variants}) =>
    ProductInput(
      name: d.name,
      alias: d.alias,
      sku: d.sku,
      categoryId: d.categoryId,
      baseUnit: d.baseUnit,
      variants:
          variants ??
          [
            for (final v in d.variants)
              VariantInput(
                id: v.id,
                expectedVersion: v.version,
                label: v.label,
                baseQuantity: v.baseQuantity,
                sellingPriceCentavos: v.sellingPriceCentavos,
                barcode: v.barcode,
                cost: v.cost,
              ),
          ],
    );

VariantInput _edit(VariantDetail v, {int? price, String? label}) =>
    VariantInput(
      id: v.id,
      expectedVersion: v.version,
      label: label ?? v.label,
      baseQuantity: v.baseQuantity,
      sellingPriceCentavos: price ?? v.sellingPriceCentavos,
      barcode: v.barcode,
      cost: v.cost,
    );

void main() {
  late AppDatabase db;
  late LocalIdentity identity;
  late DriftProductRepository repo;
  late DriftCategoryRepository categories;

  Future<List<OutboxEntry>> outbox() => (db.select(
    db.syncOutbox,
  )..orderBy([(o) => OrderingTerm.asc(o.sequence)])).get();

  Future<ProductDetail> load(String id) async => (await repo.getProduct(id))!;

  setUp(() async {
    db = openMemoryDatabase();
    identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
    repo = DriftProductRepository(db, identity);
    categories = DriftCategoryRepository(db, identity);
  });
  tearDown(() => db.close());

  group('create', () {
    test('multi-variant product with category and cost', () async {
      final cat = await categories.createCategory('  Pagkain  ');
      final id = await repo.createProduct(
        ProductInput(
          name: _oil.name,
          alias: _oil.alias,
          sku: _oil.sku,
          categoryId: cat,
          baseUnit: _oil.baseUnit,
          variants: _oil.variants,
        ),
      );
      final d = await load(id);
      expect(d.sku, 'OIL-001');
      expect(d.categoryName, 'Pagkain');
      expect(d.variants.map((v) => v.label), [
        '250 mL',
        '1 L',
        '5 L (maramihan)',
      ]);
      expect(d.variants.first.cost?.bulkCostCentavos, 35000);
      expect(d.variants[1].cost, isNull, reason: 'unknown cost stays null');
      expect(d.variants.last.barcode, '004800', reason: 'leading zeroes kept');
    });

    test('rejects blank name, no variants, bad category', () async {
      expect(
        repo.createProduct(
          const ProductInput(
            name: '  ',
            sku: 'X',
            baseUnit: BaseUnit.piece,
            variants: [],
          ),
        ),
        _code(ProductErrorCode.blankName),
      );
      expect(
        repo.createProduct(
          const ProductInput(
            name: 'X',
            sku: 'X',
            baseUnit: BaseUnit.piece,
            variants: [],
          ),
        ),
        _code(ProductErrorCode.noVariants),
      );
      await expectLater(
        repo.createProduct(
          const ProductInput(
            name: 'X',
            sku: 'X',
            categoryId: 'missing',
            baseUnit: BaseUnit.piece,
            variants: [
              VariantInput(
                label: '1',
                baseQuantity: 1,
                sellingPriceCentavos: 1,
              ),
            ],
          ),
        ),
        _code(ProductErrorCode.invalidCategory),
      );
    });

    test('duplicate SKU/barcode give friendly codes, in-form too', () async {
      await repo.createProduct(_oil);
      await expectLater(
        repo.createProduct(
          ProductInput(
            name: 'Other',
            sku: ' OIL-001 ',
            baseUnit: BaseUnit.piece,
            variants: _oil.variants.sublist(1, 2),
          ),
        ),
        _code(ProductErrorCode.duplicateSku),
      );
      await expectLater(
        repo.createProduct(
          const ProductInput(
            name: 'Other',
            sku: 'OTHER',
            baseUnit: BaseUnit.piece,
            variants: [
              VariantInput(
                label: '1',
                baseQuantity: 1,
                sellingPriceCentavos: 1,
                barcode: '004800',
              ),
            ],
          ),
        ),
        _code(ProductErrorCode.duplicateBarcode),
      );
      await expectLater(
        repo.createProduct(
          const ProductInput(
            name: 'Other',
            sku: 'OTHER',
            baseUnit: BaseUnit.piece,
            variants: [
              VariantInput(
                label: 'a',
                baseQuantity: 1,
                sellingPriceCentavos: 1,
                barcode: '9',
              ),
              VariantInput(
                label: 'b',
                baseQuantity: 2,
                sellingPriceCentavos: 1,
                barcode: ' 9 ',
              ),
            ],
          ),
        ),
        _code(ProductErrorCode.duplicateBarcodeInForm),
      );
    });

    test('bulk portion larger than the bulk purchase is refused', () async {
      await expectLater(
        repo.createProduct(
          const ProductInput(
            name: 'Rice',
            sku: 'R',
            baseUnit: BaseUnit.gram,
            variants: [
              VariantInput(
                label: '50 kg',
                baseQuantity: 50000,
                sellingPriceCentavos: 1,
                cost: VariantCost.bulk(
                  bulkCostCentavos: 100,
                  bulkQuantity: 25000,
                ),
              ),
            ],
          ),
        ),
        _code(ProductErrorCode.portionExceedsBulk),
      );
    });

    test('suggested SKU is unique, including deleted products', () async {
      expect(await repo.suggestSku('Cooking Oil'), 'COOKINGO-001');
      final id = await repo.createProduct(
        ProductInput(
          name: 'x',
          sku: 'COOKINGO-001',
          baseUnit: BaseUnit.piece,
          variants: _oil.variants.sublist(1, 2),
        ),
      );
      await repo.deleteProduct(id, expectedVersion: 1);
      expect(await repo.suggestSku('cooking oil!'), 'COOKINGO-002');
      expect(await repo.suggestSku('  '), 'ITEM-001');
    });
  });

  group('update', () {
    late String id;
    setUp(() async => id = await repo.createProduct(_oil));

    test('no-op edit writes nothing', () async {
      final before = await outbox();
      final d = await load(id);
      expect(
        await repo.updateProduct(
          id,
          expectedVersion: d.version,
          input: _asInput(d),
        ),
        isFalse,
      );
      expect(await outbox(), hasLength(before.length));
      final after = await load(id);
      expect(after.version, 1);
      expect(after.variants.map((v) => v.version), [1, 1, 1]);
    });

    test('price change bumps only that variant; IDs preserved', () async {
      final d = await load(id);
      final before = (await outbox()).length;
      await repo.updateProduct(
        id,
        expectedVersion: d.version,
        input: _asInput(
          d,
          variants: [
            _edit(d.variants[0], price: 2500),
            _edit(d.variants[1]),
            _edit(d.variants[2]),
          ],
        ),
      );
      final after = await load(id);
      expect(after.version, 1, reason: 'product row unchanged');
      expect(after.variants.map((v) => v.id), d.variants.map((v) => v.id));
      expect(after.variants.map((v) => v.version), [2, 1, 1]);
      final added = (await outbox()).sublist(before);
      expect(added.map((e) => (e.entityType, e.operationType)), [
        (SyncEntityType.productVariant, SyncOperationType.update),
      ]);
      expect(
        jsonDecode(added.single.payloadJson)['sellingPriceCentavos'],
        2500,
      );
    });

    test('add and remove variants without recreating others', () async {
      final d = await load(id);
      final before = (await outbox()).length;
      await repo.updateProduct(
        id,
        expectedVersion: d.version,
        input: _asInput(
          d,
          variants: [
            _edit(d.variants[0]),
            _edit(d.variants[1]),
            const VariantInput(
              label: '500 mL',
              baseQuantity: 500,
              sellingPriceCentavos: 4500,
            ),
          ],
        ),
      );
      final after = await load(id);
      expect(after.variants.map((v) => v.label), ['250 mL', '500 mL', '1 L']);
      expect(
        after.variants.where((v) => d.variants.any((o) => o.id == v.id)),
        hasLength(2),
      );
      final ops = (await outbox()).sublist(before);
      expect(ops.map((e) => e.operationType), [
        SyncOperationType.create,
        SyncOperationType.delete,
      ]);
      final tombstone = jsonDecode(ops.last.payloadJson);
      expect(tombstone['id'], d.variants[2].id);
      expect(tombstone['version'], 2);
      expect(tombstone['deletedAtUtc'], isNotNull);
      // The tombstoned barcode stays reserved (never silently reused).
      expect(
        repo.createProduct(
          const ProductInput(
            name: 'n',
            sku: 'N',
            baseUnit: BaseUnit.piece,
            variants: [
              VariantInput(
                label: '1',
                baseQuantity: 1,
                sellingPriceCentavos: 1,
                barcode: '004800',
              ),
            ],
          ),
        ),
        _code(ProductErrorCode.duplicateBarcode),
      );
    });

    test('removing the last variant is refused', () async {
      final d = await load(id);
      await expectLater(
        repo.updateProduct(
          id,
          expectedVersion: d.version,
          input: _asInput(d, variants: const []),
        ),
        _code(ProductErrorCode.noVariants),
      );
      expect((await load(id)).variants, hasLength(3));
    });

    test('stale product or variant version is refused', () async {
      final d = await load(id);
      await repo.updateProduct(
        id,
        expectedVersion: d.version,
        input: ProductInput(
          name: 'Oil',
          sku: d.sku,
          baseUnit: d.baseUnit,
          variants: _asInput(d).variants,
        ),
      );
      // Second screen still holds version 1.
      await expectLater(
        repo.updateProduct(id, expectedVersion: 1, input: _asInput(d)),
        _code(ProductErrorCode.staleVersion),
      );
      final fresh = await load(id);
      await repo.updateProduct(
        id,
        expectedVersion: fresh.version,
        input: _asInput(
          fresh,
          variants: [
            _edit(fresh.variants[0], price: 1),
            ...fresh.variants.skip(1).map(_edit),
          ],
        ),
      );
      await expectLater(
        repo.updateProduct(
          id,
          expectedVersion: fresh.version,
          input: _asInput(
            fresh,
            variants: [_edit(fresh.variants[0], price: 2)],
          ),
        ),
        _code(ProductErrorCode.staleVersion),
      );
    });

    test('a failure midway rolls back every row of the save', () async {
      final d = await load(id);
      final failing = DriftProductRepository(
        db,
        identity,
        outbox: _FailAfterWriter(2),
      );
      final before = await outbox();
      await expectLater(
        failing.updateProduct(
          id,
          expectedVersion: d.version,
          input: ProductInput(
            name: 'Renamed',
            sku: d.sku,
            baseUnit: d.baseUnit,
            variants: [_edit(d.variants[0], price: 9999)],
          ),
        ),
        throwsStateError,
      );
      final after = await load(id);
      expect(after.name, 'Cooking Oil');
      expect(after.version, 1);
      expect(after.variants, hasLength(3));
      expect(after.variants.first.sellingPriceCentavos, 2300);
      expect(await outbox(), hasLength(before.length));
    });

    test('search reflects edited name, alias and barcode', () async {
      final d = await load(id);
      await repo.updateProduct(
        id,
        expectedVersion: d.version,
        input: ProductInput(
          name: 'Mantikilya',
          alias: 'Margarina, Butter',
          sku: d.sku,
          baseUnit: d.baseUnit,
          variants: [
            VariantInput(
              id: d.variants[0].id,
              expectedVersion: 1,
              label: '250 mL',
              baseQuantity: 250,
              sellingPriceCentavos: 2300,
              barcode: '0123',
            ),
          ],
        ),
      );
      Future<int> n(String q) async =>
          (await repo.watchPriceViews(q).first).length;
      expect(await n('MANTIKILYA'), 1);
      expect(await n('butter'), 1);
      expect(await n('0123'), 1);
      expect(await n('004800'), 0, reason: 'removed barcode not searchable');
      expect(await n('Mántikílya'), 1, reason: 'diacritics folded');
    });
  });

  group('delete', () {
    test('cascades tombstones atomically, children first', () async {
      final id = await repo.createProduct(_oil);
      final before = (await outbox()).length;
      await expectLater(
        repo.deleteProduct(id, expectedVersion: 7),
        _code(ProductErrorCode.staleVersion),
      );
      await repo.deleteProduct(id, expectedVersion: 1);
      expect(await repo.getProduct(id), isNull);
      expect(await repo.watchPriceViews('').first, isEmpty);
      final rows = await db.select(db.productVariants).get();
      expect(rows, hasLength(3), reason: 'history kept, nothing purged');
      expect(
        rows.every((v) => v.deletedAtUtc != null && v.version == 2),
        isTrue,
      );
      final ops = (await outbox()).sublist(before);
      expect(ops.map((e) => e.entityType), [
        SyncEntityType.productVariant,
        SyncEntityType.productVariant,
        SyncEntityType.productVariant,
        SyncEntityType.product,
      ]);
      expect(
        ops.every((e) => e.operationType == SyncOperationType.delete),
        isTrue,
      );
      expect(jsonDecode(ops.last.payloadJson)['version'], 2);
    });
  });

  group('categories', () {
    test('unique by folded name among active; rename; no-op', () async {
      final a = await categories.createCategory('Inumin');
      await expectLater(
        categories.createCategory(' INUMÍN '),
        _code(ProductErrorCode.categoryNameTaken),
      );
      expect(
        await categories.renameCategory(a, expectedVersion: 1, name: 'Inumin'),
        isFalse,
      );
      expect(
        await categories.renameCategory(a, expectedVersion: 1, name: 'Drinks'),
        isTrue,
      );
      await expectLater(
        categories.renameCategory(a, expectedVersion: 1, name: 'X'),
        _code(ProductErrorCode.staleVersion),
      );
      // After deletion the name may be used again by a new category.
      await categories.deleteCategory(a, expectedVersion: 2);
      await categories.createCategory('Drinks');
    });

    test('delete refused while used; reassignment moves products', () async {
      final a = await categories.createCategory('Grocery');
      final b = await categories.createCategory('Pagkain');
      final p = await repo.createProduct(
        ProductInput(
          name: 'Oil',
          sku: 'O',
          categoryId: a,
          baseUnit: BaseUnit.piece,
          variants: _oil.variants.sublist(1, 2),
        ),
      );
      await expectLater(
        categories.deleteCategory(a, expectedVersion: 1),
        throwsA(
          isA<ProductException>()
              .having((e) => e.code, 'code', ProductErrorCode.categoryInUse)
              .having((e) => e.count, 'count', 1),
        ),
      );
      final before = (await outbox()).length;
      await categories.deleteCategory(
        a,
        expectedVersion: 1,
        reassign: CategoryReassignment(b),
      );
      expect((await load(p)).categoryId, b);
      expect((await load(p)).version, 2);
      final ops = (await outbox()).sublist(before);
      expect(ops.map((e) => (e.entityType, e.operationType)), [
        (SyncEntityType.product, SyncOperationType.update),
        (SyncEntityType.category, SyncOperationType.delete),
      ]);
      // Uncategorized reassignment.
      await categories.deleteCategory(
        b,
        expectedVersion: 1,
        reassign: const CategoryReassignment(null),
      );
      expect((await load(p)).categoryId, isNull);
      final list = await repo
          .watchPriceViews('', filter: CategoryFilter.uncategorized)
          .first;
      expect(list.single.productId, p);
    });

    test('category filter and product counts', () async {
      final a = await categories.createCategory('A');
      await repo.createProduct(
        ProductInput(
          name: 'In A',
          sku: 'IA',
          categoryId: a,
          baseUnit: BaseUnit.piece,
          variants: _oil.variants.sublist(1, 2),
        ),
      );
      await repo.createProduct(
        ProductInput(
          name: 'None',
          sku: 'NO',
          baseUnit: BaseUnit.piece,
          variants: _oil.variants.sublist(1, 2),
        ),
      );
      expect(
        (await repo.watchPriceViews('', filter: CategoryFilter.only(a)).first)
            .single
            .name,
        'In A',
      );
      expect(
        (await categories.watchCategories().first).single.activeProductCount,
        1,
      );
    });

    test('a category of another store cannot be linked', () async {
      await db
          .into(db.stores)
          .insert(StoresCompanion.insert(id: 's2', name: 'B', createdAtUtc: 0));
      await db
          .into(db.devices)
          .insert(
            DevicesCompanion.insert(id: 'd2', storeId: 's2', createdAtUtc: 0),
          );
      final other = await DriftCategoryRepository(
        db,
        const LocalIdentity(
          storeId: 's2',
          deviceId: 'd2',
          storeName: 'B',
          isDemo: false,
        ),
      ).createCategory('Theirs');
      await expectLater(
        repo.createProduct(
          ProductInput(
            name: 'x',
            sku: 'x',
            categoryId: other,
            baseUnit: BaseUnit.piece,
            variants: _oil.variants.sublist(1, 2),
          ),
        ),
        _code(ProductErrorCode.invalidCategory),
      );
      // The composite foreign key backs the check up in SQLite itself.
      final p = await repo.createProduct(
        ProductInput(
          name: 'y',
          sku: 'y',
          baseUnit: BaseUnit.piece,
          variants: _oil.variants.sublist(1, 2),
        ),
      );
      await expectLater(
        (db.update(db.products)..where((t) => t.id.equals(p))).write(
          ProductsCompanion(categoryId: Value(other)),
        ),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('outbox', () {
    test('ordered by dependency with a gapless sequence', () async {
      final cat = await categories.createCategory('Grocery');
      await repo.createProduct(
        ProductInput(
          name: _oil.name,
          sku: _oil.sku,
          categoryId: cat,
          baseUnit: _oil.baseUnit,
          variants: _oil.variants,
        ),
      );
      final ops = await outbox();
      expect(ops.map((e) => e.sequence), [1, 2, 3, 4, 5]);
      expect(ops.map((e) => e.entityType), [
        SyncEntityType.category,
        SyncEntityType.product,
        SyncEntityType.productVariant,
        SyncEntityType.productVariant,
        SyncEntityType.productVariant,
      ]);
      expect(
        ops.every((e) => e.payloadVersion == OutboxWriter.payloadVersion),
        isTrue,
      );
    });

    test('demo store writes never reach the outbox', () async {
      final demo = await openSeededDemo();
      addTearDown(demo.db.close);
      final demoRepo = demo.repo;
      final egg = (await demoRepo.watchPriceViews('itlog').first).single;
      final d = (await demoRepo.getProduct(egg.productId))!;
      await demoRepo.updateProduct(
        d.id,
        expectedVersion: d.version,
        input: _asInput(d, variants: [_edit(d.variants.single, price: 1000)]),
      );
      await DriftCategoryRepository(demo.db, demo.identity).createCategory('X');
      await demoRepo.deleteProduct(d.id, expectedVersion: d.version);
      expect(await demo.db.select(demo.db.syncOutbox).get(), isEmpty);
    });
  });

  group('store setup', () {
    test('real store needs setup once; rename is a store mutation', () async {
      final stores = StoreRepository(db, identity);
      expect((await stores.loadStore()).setupCompleted, isFalse);
      expect(
        () => stores.completeSetup('   '),
        throwsA(isA<StoreNameException>()),
      );
      await stores.completeSetup('  Tindahan   ni Aling Nena ');
      final s = await stores.loadStore();
      expect(s.name, 'Tindahan ni Aling Nena');
      expect(s.setupCompleted, isTrue);
      expect(s.id, identity.storeId, reason: 'same store UUID kept');
      await stores.completeSetup('Ignored');
      expect((await stores.loadStore()).name, 'Tindahan ni Aling Nena');
      expect(await stores.rename('Tindahan ni Aling Nena'), isFalse);
      expect(await stores.rename('Nena Store'), isTrue);
      final ops = await outbox();
      expect(ops.map((e) => (e.entityType, e.entityId)), [
        (SyncEntityType.store, identity.storeId),
        (SyncEntityType.store, identity.storeId),
      ]);
      // Re-running identity setup never creates a second store.
      await IdentityService(db)
          .ensureInitialized(defaultStoreName: 'Aking Tindahan', isDemo: false);
      expect(await db.select(db.stores).get(), hasLength(1));
    });

    test('demo store is set up already and writes no outbox', () async {
      final demo = await openSeededDemo();
      addTearDown(demo.db.close);
      final stores = StoreRepository(demo.db, demo.identity);
      expect((await stores.loadStore()).setupCompleted, isTrue);
      await stores.rename('Demo 2');
      expect(await demo.db.select(demo.db.syncOutbox).get(), isEmpty);
    });
  });

  group('photos', () {
    late Directory dir;
    late PhotoStorage photos;
    late DriftProductRepository photoRepo;
    final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]);
    var n = 0;
    String uuid() =>
        '00000000-0000-4000-8000-${(++n).toString().padLeft(12, '0')}';

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('tk_photos');
      photos = PhotoStorage(dir, decodeCheck: (_) async => true);
      photoRepo = DriftProductRepository(db, identity, photos: photos);
    });
    tearDown(() => dir.delete(recursive: true));

    List<String> files() =>
        dir.listSync().map((e) => e.uri.pathSegments.last).toList()..sort();

    test('stage validates format, size and decodability', () async {
      expect(
        photos.stage(Uint8List.fromList([1, 2, 3]), id: uuid()),
        throwsA(isA<PhotoException>()),
      );
      expect(
        photos.stage(Uint8List(0), id: uuid()),
        throwsA(isA<PhotoException>()),
      );
      expect(
        photos.stage(
          Uint8List(PhotoStorage.maxBytes + 1)..setAll(0, jpeg),
          id: uuid(),
        ),
        throwsA(isA<PhotoException>()),
      );
      final undecodable = PhotoStorage(dir, decodeCheck: (_) async => false);
      await expectLater(
        undecodable.stage(jpeg, id: uuid()),
        throwsA(
          isA<PhotoException>().having(
            (e) => e.code,
            'code',
            PhotoError.undecodable,
          ),
        ),
      );
      expect(files(), isEmpty);
      expect(() => photos.fileFor('../escape.jpg'), throwsArgumentError);
      expect(() => photos.fileFor(r'C:\x.jpg'), throwsArgumentError);
    });

    test('create, replace (old kept while pending), remove', () async {
      final first = await photos.stage(jpeg, id: uuid());
      final id = await photoRepo.createProduct(_oil, photo: first);
      expect((await load(id)).photo?.relativePath, first.relativePath);
      expect(
        (await photoRepo.watchPriceViews('').first).single.photoPath,
        first.relativePath,
      );

      final second = await photos.stage(jpeg, id: uuid());
      final d = await load(id);
      await photoRepo.updateProduct(
        id,
        expectedVersion: d.version,
        input: _asInput(d),
        photo: ReplacePhoto(second),
      );
      expect((await load(id)).photo?.id, second.id);
      // Real store: the old photo has pending sync operations → file kept.
      expect(files(), [first.relativePath, second.relativePath]..sort());
      final photoOps = (await outbox())
          .where((e) => e.entityType == SyncEntityType.productPhoto)
          .toList();
      expect(photoOps.map((e) => e.operationType), [
        SyncOperationType.create,
        SyncOperationType.delete,
        SyncOperationType.create,
      ]);
      expect(photoOps.first.payloadJson, isNot(contains('base64')));
      expect(photoOps.first.payloadJson, isNot(contains(dir.path)));

      await photoRepo.updateProduct(
        id,
        expectedVersion: d.version,
        input: _asInput(d),
        photo: const RemovePhoto(),
      );
      expect((await load(id)).photo, isNull);
    });

    test('demo store deletes the replaced file after commit', () async {
      final demo = await openSeededDemo();
      addTearDown(demo.db.close);
      final demoRepo = DriftProductRepository(
        demo.db,
        demo.identity,
        photos: photos,
      );
      final egg = (await demoRepo.watchPriceViews('itlog').first).single;
      final a = await photos.stage(jpeg, id: uuid());
      var d = (await demoRepo.getProduct(egg.productId))!;
      await demoRepo.updateProduct(
        d.id,
        expectedVersion: d.version,
        input: _asInput(d),
        photo: ReplacePhoto(a),
      );
      final b = await photos.stage(jpeg, id: uuid());
      d = (await demoRepo.getProduct(egg.productId))!;
      await demoRepo.updateProduct(
        d.id,
        expectedVersion: d.version,
        input: _asInput(d),
        photo: ReplacePhoto(b),
      );
      expect(files(), [b.relativePath]);
    });

    test('database failure removes the new file, keeps the old', () async {
      final first = await photos.stage(jpeg, id: uuid());
      final id = await photoRepo.createProduct(_oil, photo: first);
      final d = await load(id);
      final staged = await photos.stage(jpeg, id: uuid());
      await expectLater(
        photoRepo.updateProduct(
          id,
          expectedVersion: d.version + 5, // stale → transaction fails
          input: _asInput(d),
          photo: ReplacePhoto(staged),
        ),
        _code(ProductErrorCode.staleVersion),
      );
      expect(files(), [first.relativePath]);
      expect((await load(id)).photo?.id, first.id);

      // Failed create: staged file removed too.
      final orphan = await photos.stage(jpeg, id: uuid());
      await expectLater(
        photoRepo.createProduct(_oil, photo: orphan), // duplicate SKU
        _code(ProductErrorCode.duplicateSku),
      );
      expect(files(), [first.relativePath]);
    });

    test('missing file does not break reads', () async {
      final first = await photos.stage(jpeg, id: uuid());
      final id = await photoRepo.createProduct(_oil, photo: first);
      await photos.delete(first.relativePath);
      expect((await load(id)).photo?.relativePath, first.relativePath);
      expect(photos.fileFor(first.relativePath).existsSync(), isFalse);
    });
  });
}
