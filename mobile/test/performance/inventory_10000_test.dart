// Day 3 inventory performance check on a file database: 1,000 synthetic
// products (2,000 sizes), 100 services and over 10,000 stock movements.
// Prints timings; the ceilings are generous regression guards (e.g. a
// missing index), not device benchmarks. Plan targets: barcode lookup
// < 200 ms; first history page, low-stock filter and valuation < 1 s.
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
import 'package:tindako/features/inventory/data/inventory_repository.dart';
import 'package:tindako/features/inventory/domain/inventory_models.dart';
import 'package:tindako/features/inventory/domain/stock_math.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_models.dart';

import '../support/test_database.dart';

void main() {
  test('1,000 products, 2,000 sizes, 100 services, 10,000+ movements', () async {
    final dir = Directory.systemTemp.createTempSync('tindako_inv_perf_');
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
    final products = DriftProductRepository(db, identity);
    final inv = InventoryRepository(db, identity);
    final timings = <String, int>{};
    Future<T> time<T>(String label, Future<T> Function() body) async {
      final sw = Stopwatch()..start();
      final r = await body();
      timings[label] = sw.elapsedMilliseconds;
      return r;
    }

    for (var i = 0; i < 1000; i++) {
      await products.createProduct(
        ProductInput(
          name: 'Produkto $i',
          sku: 'SKU-${i.toString().padLeft(4, '0')}',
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
              barcode: 'BX$i',
            ),
          ],
        ),
      );
    }
    for (var i = 0; i < 100; i++) {
      await products.createProduct(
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

    // One shared pool per product (piece + dozen), every 10th with a
    // low-stock level.
    final variants = await db.select(db.productVariants).get();
    final byProduct = <String, List<({String id, int base})>>{};
    for (final v in variants) {
      byProduct.putIfAbsent(v.productId, () => []).add((
        id: v.id,
        base: v.baseQuantity,
      ));
    }
    final pools = <String>[];
    await time('create 1000 pools', () async {
      var n = 0;
      for (final MapEntry(key: productId, value: sizes) in byProduct.entries) {
        if (sizes.length != 2) continue; // services
        pools.add(
          await inv.post(
            (l) => l.createProductPool(
              productId: productId,
              sizes: [
                for (final s in sizes) (variantId: s.id, perUnit: s.base),
              ],
              threshold: n++ % 10 == 0 ? 50 : 0,
            ),
          ),
        );
      }
    });
    expect(pools, hasLength(1000));

    // Openings in 200-line documents, then receipts to pass 10,000 rows.
    await time('opening 1000 pools (5 × 200 lines)', () async {
      for (var b = 0; b < 5; b++) {
        await inv.post(
          (l) => l.postOpening(
            operationId: 'open-$b',
            lines: [
              for (var i = b * 200; i < b * 200 + 200; i++)
                OpeningLine(
                  itemId: pools[i],
                  quantity: 20 + i % 40,
                  cost: EnteredCost.known((20 + i % 40) * 850),
                ),
            ],
          ),
        );
      }
    });
    final receiptTimes = <int>[];
    await time('46 receipts × 200 lines', () async {
      for (var r = 0; r < 46; r++) {
        final sw = Stopwatch()..start();
        await inv.post(
          (l) => l.receive(
            operationId: 'recv-$r',
            lines: [
              for (var k = 0; k < 200; k++)
                ReceiptLine(
                  itemId: pools[(r * 200 + k) % 1000],
                  quantity: 12,
                  cost: r % 9 == 0
                      ? const EnteredCost.unknown()
                      : EnteredCost.known(12 * (800 + r)),
                ),
            ],
          ),
        );
        receiptTimes.add(sw.elapsedMilliseconds);
      }
    });
    receiptTimes.sort();
    timings['receipt 200 lines (median)'] =
        receiptTimes[receiptTimes.length ~/ 2];

    final single = <int>[];
    for (var k = 0; k < 20; k++) {
      final sw = Stopwatch()..start();
      await inv.post(
        (l) => l.adjust(
          operationId: 'adj-$k',
          itemId: pools[k * 37],
          quantity: -1,
          reason: AdjustmentReason.damage,
        ),
      );
      single.add(sw.elapsedMilliseconds);
    }
    single.sort();
    timings['single adjustment (median)'] = single[single.length ~/ 2];

    final movementCount = (await db.select(db.inventoryMovements).get()).length;
    expect(movementCount, greaterThanOrEqualTo(10000));

    // Scan path: barcode → size → pool → balance.
    final scan = await time('barcode lookup + stock "BX512"', () async {
      final m = await products.findByBarcode('BX512') as ActiveBarcodeMatch;
      return inv.itemForVariant(m.variantId);
    });
    expect(scan!.initialized, isTrue);

    final page = await time(
      'first history page (all, 50)',
      () => inv.movements(),
    );
    expect(page, hasLength(50));
    final itemPage = await time(
      'first history page (one item)',
      () => inv.movements(itemId: pools[512]),
    );
    expect(itemPage, isNotEmpty);
    final next = await time(
      'next history page',
      () => inv.movements(beforeSequence: page.last.sequence),
    );
    expect(next.first.sequence, lessThan(page.last.sequence));

    final low = await time(
      'low-stock filter',
      () => inv.items(const InventoryFilter(status: StockStatus.low)),
    );
    final all = await time('stock list (all)', () => inv.items());
    expect(all, hasLength(1000));
    expect(low.every((i) => i.status == StockStatus.low), isTrue);
    final search = await time(
      'stock search by barcode "BC999"',
      () => inv.items(const InventoryFilter(query: 'BC999')),
    );
    expect(search.single.displayName, contains('Produkto 999'));

    final value = await time('valuation', () => inv.valuation());
    expect(value.incomplete, isTrue, reason: 'some receipts had unknown cost');
    final bad = await time(
      'reconcile ledger vs balances',
      () => inv.reconcile(),
    );
    expect(bad, isEmpty);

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
      'restore validation incl. inventory check',
      () => service.prepareRestore(archive.openRead(), declaredLength: size),
    );
    await service.discard(candidate);
    await service.discardStaging(archive);

    // ignore: avoid_print
    print(
      'PERF inventory ($movementCount movements, ${Platform.operatingSystem}): '
      '${timings.entries.map((e) => '${e.key}=${e.value}ms').join('; ')}; '
      'archive=${(size / 1024).round()} KiB',
    );
    expect(timings['barcode lookup + stock "BX512"']!, lessThan(200));
    for (final k in [
      'first history page (all, 50)',
      'first history page (one item)',
      'low-stock filter',
      'valuation',
    ]) {
      expect(timings[k]!, lessThan(1000), reason: k);
    }
  }, timeout: const Timeout(Duration(minutes: 10)));
}
