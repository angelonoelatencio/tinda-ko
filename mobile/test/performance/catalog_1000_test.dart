// Performance check with 1,000 synthetic products (2 sizes each) on a file
// database. Prints timings; the thresholds are generous ceilings meant to
// catch regressions (e.g. a missing index), not device benchmarks.
@Tags(['performance'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/database_profile.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/session/data_paths.dart';
import 'package:tindako/features/backup/data/backup_service.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/products/data/category_repository.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_models.dart';

import '../support/test_database.dart';

void main() {
  test('1,000 products + 100 services: create, list, search, scan lookup, '
      'filter, backup', () async {
    final dir = Directory.systemTemp.createTempSync('tindako_perf_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on FileSystemException {
        // Best effort on Windows.
      }
    });
    final paths = DataPaths(documentsDir: dir, profile: DatabaseProfile.store);
    final db = openFileDatabase(paths.databaseFile);
    addTearDown(db.close);
    final identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Perf Store', isDemo: false);
    final categories = DriftCategoryRepository(db, identity);
    final catIds = [
      for (final n in ['Inumin', 'Delata', 'Sabon', 'Meryenda', 'Bigas'])
        await categories.createCategory(n),
    ];
    final repo = DriftProductRepository(db, identity);
    final timings = <String, int>{};
    Future<T> time<T>(String label, Future<T> Function() body) async {
      final sw = Stopwatch()..start();
      final r = await body();
      timings[label] = sw.elapsedMilliseconds;
      return r;
    }

    await time('create 1000 products (each its own transaction)', () async {
      for (var i = 0; i < 1000; i++) {
        await repo.createProduct(
          ProductInput(
            name: 'Produkto $i',
            alias: 'alias$i',
            sku: 'SKU-${i.toString().padLeft(4, '0')}',
            categoryId: catIds[i % catIds.length],
            baseUnit: BaseUnit.piece,
            variants: [
              VariantInput(
                label: '1 pc',
                baseQuantity: 1,
                sellingPriceCentavos: 1000 + i,
                barcode: 'BC$i',
              ),
              VariantInput(
                label: '12 pcs',
                baseQuantity: 12,
                sellingPriceCentavos: 11000 + i,
                cost: const VariantCost.unit(unitCostCentavos: 9000),
              ),
            ],
          ),
        );
      }
    });

    await time('create 100 services', () async {
      for (var i = 0; i < 100; i++) {
        await repo.createProduct(
          ProductInput(
            name: 'Serbisyo $i',
            sku: 'SRV-${i.toString().padLeft(3, '0')}',
            baseUnit: BaseUnit.piece,
            kind: SellableKind.service,
            variants: [
              VariantInput(
                label: 'Isa',
                baseQuantity: 1,
                sellingPriceCentavos: 500 + i,
                pricing: const ServicePricingConfig(
                  mode: ServicePricingMode.fixed,
                ),
              ),
            ],
          ),
        );
      }
    });

    final all = await time(
      'list all (first emission)',
      () => repo.watchPriceViews('').first,
    );
    expect(all, hasLength(1100));

    final scan = await time(
      'barcode lookup (scan) "BC512"',
      () => repo.findByBarcode('BC512'),
    );
    expect(scan, isA<ActiveBarcodeMatch>());
    final unknown = await time(
      'barcode lookup (scan) unknown',
      () => repo.findByBarcode('0012345678905'),
    );
    expect(unknown, isA<UnknownBarcode>());

    final services = await time(
      'kind filter (services)',
      () => repo.watchPriceViews('', kinds: {SellableKind.service}).first,
    );
    expect(services, hasLength(100));

    final search = await time(
      'search "produkto 99"',
      () => repo.watchPriceViews('produkto 99').first,
    );
    expect(search.map((p) => p.name), contains('Produkto 999'));

    final barcode = await time(
      'search by barcode "BC512"',
      () => repo.watchPriceViews('BC512').first,
    );
    expect(barcode.map((p) => p.name), contains('Produkto 512'));

    final filtered = await time(
      'category filter',
      () => repo
          .watchPriceViews('', filter: CategoryFilter.only(catIds[2]))
          .first,
    );
    expect(filtered, hasLength(200));

    final service = BackupService(
      paths: paths,
      profile: DatabaseProfile.store,
      identity: identity,
    );
    final archive = await time(
      'backup archive (create + verify)',
      () => service.createArchive(db),
    );
    final size = await archive.length();
    final candidate = await time(
      'restore validation (prepareRestore)',
      () => service.prepareRestore(archive.openRead(), declaredLength: size),
    );
    expect(candidate.manifest.productCount, 1100);
    await service.discard(candidate);
    await service.discardStaging(archive);

    final outbox = await db.select(db.syncOutbox).get();
    // store-less: 5 categories + 1000 × (product + 2 variants)
    // + 100 × (product + variant + pricing).
    expect(outbox, hasLength(5 + 3000 + 300));

    // ignore: avoid_print
    print(
      'PERF (1,000 products, ${Platform.operatingSystem}): '
      '${timings.entries.map((e) => '${e.key}=${e.value}ms').join('; ')}; '
      'archive=${(size / 1024).round()} KiB',
    );

    expect(timings['list all (first emission)'], lessThan(2000));
    expect(timings['search "produkto 99"'], lessThan(1000));
    expect(timings['category filter'], lessThan(1000));
    expect(timings['barcode lookup (scan) "BC512"'], lessThan(200));
    expect(timings['kind filter (services)'], lessThan(1000));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
