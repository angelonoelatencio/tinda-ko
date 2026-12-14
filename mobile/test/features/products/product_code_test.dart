import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/database/database_profile.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/session/data_paths.dart';
import 'package:tindako/core/session/restore_journal.dart';
import 'package:tindako/features/backup/data/backup_service.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_errors.dart';
import 'package:tindako/features/products/domain/product_models.dart';

import '../../support/test_database.dart';

// Day 4.1: automatic product codes (TK-000001). Synthetic data only.

ProductInput _item(
  String name, {
  String sku = '',
  String? barcode,
  List<VariantInput>? variants,
}) => ProductInput(
  name: name,
  sku: sku,
  baseUnit: BaseUnit.piece,
  variants:
      variants ??
      [
        VariantInput(
          label: '1 piraso',
          baseQuantity: 1,
          sellingPriceCentavos: 1200,
          barcode: barcode,
        ),
      ],
);

ProductInput _asEdit(ProductDetail d, {String sku = '', String? name}) =>
    ProductInput(
      name: name ?? d.name,
      sku: sku,
      baseUnit: d.baseUnit,
      kind: d.kind,
      stockPolicy: d.stockPolicy,
      chargeClass: d.chargeClass,
      variants: [
        for (final v in d.variants)
          VariantInput(
            id: v.id,
            expectedVersion: v.version,
            label: v.label,
            baseQuantity: v.baseQuantity,
            sellingPriceCentavos: v.sellingPriceCentavos,
            barcode: v.barcode,
            pricing: v.pricing,
          ),
      ],
    );

void main() {
  late AppDatabase db;
  late LocalIdentity identity;
  late DriftProductRepository repo;

  Future<String> code(String id) async => (await repo.getProduct(id))!.sku;

  setUp(() async {
    db = openMemoryDatabase();
    identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
    repo = DriftProductRepository(db, identity);
  });
  tearDown(() => db.close());

  test('codes are assigned without any input, in order', () async {
    final a = await repo.createProduct(_item('Kape'));
    final b = await repo.createProduct(_item('Asukal'));
    expect([await code(a), await code(b)], ['TK-000001', 'TK-000002']);
    expect(ProductNormalizer.productCode(1234567), 'TK-1234567');
  });

  test('concurrent registrations never share a code', () async {
    final ids = await Future.wait([
      for (var i = 0; i < 25; i++) repo.createProduct(_item('Produkto $i')),
    ]);
    final codes = {for (final id in ids) await code(id)};
    expect(codes, hasLength(25));
    expect(codes, {
      for (var n = 1; n <= 25; n++) ProductNormalizer.productCode(n),
    });
  });

  test('existing, hand-typed and deleted codes are never reused', () async {
    final legacy = await repo.createProduct(_item('Luma', sku: 'oil-001'));
    expect(await code(legacy), 'OIL-001', reason: 'kept as it was');
    final typed = await repo.createProduct(_item('Typed', sku: 'TK-000007'));
    await repo.createProduct(_item('Not a number', sku: 'TK-12AB'));
    final next = await repo.createProduct(_item('Bago'));
    expect(await code(next), 'TK-000008');
    final d = (await repo.getProduct(typed))!;
    await repo.deleteProduct(typed, expectedVersion: d.version);
    final after = await repo.createProduct(_item('Bago 2'));
    expect(await code(after), 'TK-000009', reason: 'deleted stays reserved');
    // A hand-typed duplicate of a reserved code is still refused.
    await expectLater(
      repo.createProduct(_item('Dup', sku: 'TK-000007')),
      throwsA(
        isA<ProductException>().having(
          (e) => e.code,
          'code',
          ProductErrorCode.duplicateSku,
        ),
      ),
    );
  });

  test('barcodes stay optional, independent and keep leading zeros', () async {
    final withCode = await repo.createProduct(
      _item('Sardinas', barcode: '0048000123456'),
    );
    final without = await repo.createProduct(_item('Tinapay'));
    final d = (await repo.getProduct(withCode))!;
    expect(d.sku, 'TK-000001');
    expect(d.variants.single.barcode, '0048000123456');
    expect(await code(without), 'TK-000002');
    await expectLater(
      repo.createProduct(_item('Kopya', barcode: '0048000123456')),
      throwsA(isA<ProductException>()),
      reason: 'barcode uniqueness unchanged',
    );
  });

  test('sizes share one code; services and charges get codes too', () async {
    final rice = await repo.createProduct(
      _item(
        'Bigas',
        variants: const [
          VariantInput(
            label: '1/4 kilo',
            baseQuantity: 1,
            sellingPriceCentavos: 1500,
          ),
          VariantInput(
            label: '1 kilo',
            baseQuantity: 4,
            sellingPriceCentavos: 5800,
          ),
        ],
      ),
    );
    final print = await repo.createProduct(
      const ProductInput(
        name: 'Printing',
        baseUnit: BaseUnit.piece,
        kind: SellableKind.service,
        variants: [
          VariantInput(
            label: 'Itim',
            baseQuantity: 1,
            sellingPriceCentavos: 500,
            pricing: ServicePricingConfig(mode: ServicePricingMode.fixed),
          ),
        ],
      ),
    );
    final bag = await repo.createProduct(
      const ProductInput(
        name: 'Plastik',
        baseUnit: BaseUnit.piece,
        kind: SellableKind.charge,
        chargeClass: ChargeClass.packaging,
        variants: [
          VariantInput(
            label: 'Supot',
            baseQuantity: 1,
            sellingPriceCentavos: 200,
            pricing: ServicePricingConfig(mode: ServicePricingMode.fixed),
          ),
        ],
      ),
    );
    expect((await repo.getProduct(rice))!.variants, hasLength(2));
    expect(
      [await code(rice), await code(print), await code(bag)],
      ['TK-000001', 'TK-000002', 'TK-000003'],
    );
  });

  test('editing never changes the code, whatever the input says', () async {
    final id = await repo.createProduct(_item('Kape'));
    var d = (await repo.getProduct(id))!;
    await repo.updateProduct(
      id,
      expectedVersion: d.version,
      input: _asEdit(d, name: 'Kape 3in1'),
    );
    d = (await repo.getProduct(id))!;
    expect((d.name, d.sku), ('Kape 3in1', 'TK-000001'));
    await repo.updateProduct(
      id,
      expectedVersion: d.version,
      input: _asEdit(d, sku: 'OTHER-9', name: 'Kape Barako'),
    );
    expect(await code(id), 'TK-000001');
  });

  test('a failed registration rolls back and uses no code', () async {
    await repo.createProduct(_item('Una', barcode: '111'));
    final outboxBefore = (await db.select(db.syncOutbox).get()).length;
    await expectLater(
      repo.createProduct(_item('Kopya', barcode: '111')),
      throwsA(isA<ProductException>()),
    );
    expect((await db.select(db.products).get()), hasLength(1));
    expect((await db.select(db.syncOutbox).get()), hasLength(outboxBefore));
    final next = await repo.createProduct(_item('Pangalawa'));
    expect(await code(next), 'TK-000002', reason: 'no gap from the failure');
  });

  test('the outbox payload and search carry the code', () async {
    final id = await repo.createProduct(_item('Kape'));
    final entry = (await db.select(db.syncOutbox).get()).firstWhere(
      (o) => o.entityType == 'product' && o.entityId == id,
    );
    expect(
      (jsonDecode(entry.payloadJson) as Map<String, Object?>)['sku'],
      'TK-000001',
    );
    final hits = await repo.watchPriceViews('tk-000001').first;
    expect(hits.map((h) => h.productId), [id]);
  });

  group('backup', () {
    late Directory tmp;
    late DataPaths paths;
    late AppDatabase fileDb;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('tk_codes');
      paths = DataPaths(
        documentsDir: Directory(p.join(tmp.path, 'docs')),
        profile: DatabaseProfile.store,
      );
      await paths.documentsDir.create(recursive: true);
      fileDb = AppDatabase(NativeDatabase(paths.databaseFile));
    });
    tearDown(() async {
      await fileDb.close();
      await tmp.delete(recursive: true);
    });

    test('restore keeps codes and numbering continues after them', () async {
      final id = await IdentityService(fileDb)
          .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
      var r = DriftProductRepository(fileDb, id);
      await r.createProduct(_item('Kape'));
      await r.createProduct(_item('Asukal'));
      final s = BackupService(
        paths: paths,
        profile: DatabaseProfile.store,
        identity: id,
      );
      final archive = await s.createArchive(fileDb);
      await r.createProduct(_item('Pagkatapos ng backup'));
      final candidate = await s.prepareRestore(archive.openRead());
      await s.discardStaging(archive);
      await fileDb.close();
      final journal = RestoreJournal(paths);
      await journal.swapIn(
        stagedDb: candidate.databaseFile,
        stagedPhotos: candidate.photosDir,
      );
      fileDb = AppDatabase(NativeDatabase(paths.databaseFile));
      r = DriftProductRepository(fileDb, id);
      final codes = [
        for (final row in await (fileDb.select(
          fileDb.products,
        )..orderBy([(p) => OrderingTerm.asc(p.sku)])).get())
          row.sku,
      ];
      expect(codes, ['TK-000001', 'TK-000002']);
      final next = await r.createProduct(_item('Bago'));
      expect((await r.getProduct(next))!.sku, 'TK-000003');
      await journal.commit();
      await s.discard(candidate);
    });
  });
}
