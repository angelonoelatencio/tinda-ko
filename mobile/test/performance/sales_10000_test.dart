// Day 4 / 4.1 POS performance check on a file database: 1,000 synthetic tracked
// products with stock, then 10,000 posted sales (1–3 lines, cash/GCash).
// Day 4.1 adds 200 full-sale returns, 20 opening deposit cohorts and 100
// opening refunds before the history, totals and backup measurements.
// Prints timings; the ceilings are generous regression guards (e.g. a
// missing index), not device benchmarks. Plan targets: scan lookup
// < 200 ms; first history page < 1 s; daily totals < 1 s; 10-line
// checkout < 1 s.
@Tags(['performance'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/database_profile.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/session/data_paths.dart';
import 'package:tindako/features/backup/data/backup_service.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/inventory/data/inventory_repository.dart';
import 'package:tindako/features/inventory/domain/inventory_models.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_models.dart';
import 'package:tindako/features/sales/data/deposit_opening_repository.dart';
import 'package:tindako/features/sales/data/sales_repository.dart';
import 'package:tindako/features/sales/domain/payment.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';
import 'package:tindako/features/sales/domain/sale_records.dart';

import '../support/test_database.dart';

void main() {
  test('1,000 tracked products and 10,000 sales', () async {
    final dir = Directory.systemTemp.createTempSync('tindako_sales_perf_');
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
    // Business days spread over ~100 days.
    var now = DateTime.utc(2026, 9, 1, 2);
    final sales = SalesRepository(db, identity, clock: () => now);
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
          stockPolicy: StockPolicy.tracked,
          variants: [
            VariantInput(
              label: '1 pc',
              baseQuantity: 1,
              sellingPriceCentavos: 1000 + i,
              barcode: 'BC$i',
            ),
          ],
        ),
      );
    }
    final variants = await db.select(db.productVariants).get();
    final variantIds = [for (final v in variants) v.id];
    final pools = <String>[];
    for (final v in variants) {
      pools.add(
        await inv.post(
          (l) => l.createProductPool(
            productId: v.productId,
            sizes: [(variantId: v.id, perUnit: 1)],
          ),
        ),
      );
    }
    for (var b = 0; b < 5; b++) {
      await inv.post(
        (l) => l.postOpening(
          operationId: 'open-$b',
          lines: [
            for (var i = b * 200; i < b * 200 + 200; i++)
              OpeningLine(
                itemId: pools[i],
                quantity: 1000,
                cost: const EnteredCost.known(1000 * 700),
              ),
          ],
        ),
      );
    }

    final checkoutTimes = <int>[];
    await time('10,000 sales', () async {
      for (var s = 0; s < 10000; s++) {
        if (s % 100 == 0) now = now.add(const Duration(days: 1));
        final n = 1 + s % 3;
        final lines = [
          for (var k = 0; k < n; k++)
            CartLine(
              id: 'l$s-$k',
              variantId: variantIds[(s * 7 + k * 131) % 1000],
              quantity: 1 + k,
            ),
        ];
        final total = (await sales.quote(lines)).totalCentavos;
        final sw = Stopwatch()..start();
        await sales.checkout(
          CheckoutCommand(
            operationId: 'sale-$s',
            lines: lines,
            expectedTotalCentavos: total,
            payment: s % 4 == 0
                ? const GcashInput(confirmed: true)
                : CashInput(total + 500),
          ),
        );
        checkoutTimes.add(sw.elapsedMilliseconds);
      }
    });
    checkoutTimes.sort();
    timings['checkout 1–3 lines (median)'] =
        checkoutTimes[checkoutTimes.length ~/ 2];
    timings['checkout 1–3 lines (p95)'] =
        checkoutTimes[checkoutTimes.length * 95 ~/ 100];
    expect((await db.select(db.sales).get()).length, 10000);

    // Day 4.1: 200 compensating returns (every 50th sale, all stock back)
    // and 20 opening deposit cohorts with 100 refunds.
    final returnTimes = <int>[];
    final toReturn = [
      for (final s in await db.select(db.sales).get())
        if (s.receiptNumber % 50 == 0) s,
    ];
    await time('200 returns', () async {
      for (final s in toReturn) {
        final sw = Stopwatch()..start();
        final plan = await sales.returnPlan(s.id);
        await sales.returnSale(
          ReturnCommand(
            operationId: 'return-${s.id}',
            saleId: s.id,
            reason: 'Perf',
            dispositions: {
              for (final x in plan.stock)
                x.itemId: x.canRestock
                    ? ReturnDisposition.restock
                    : ReturnDisposition.notRecoverable,
            },
            goodsHandled: true,
            moneyReturned: true,
            depositsReviewed: true,
          ),
        );
        returnTimes.add(sw.elapsedMilliseconds);
      }
    });
    returnTimes.sort();
    timings['return (median)'] = returnTimes[returnTimes.length ~/ 2];
    timings['return (p95)'] = returnTimes[returnTimes.length * 95 ~/ 100];
    final bottles = await inv.post(
      (l) => l.createSupplyItem(
        kind: InventoryItemKind.container,
        label: 'Bote',
        dimension: StockDimension.count,
      ),
    );
    await inv.post(
      (l) => l.postOpening(
        operationId: 'bottles-open',
        lines: [
          OpeningLine(
            itemId: bottles,
            quantity: 0,
            cost: const EnteredCost.known(0),
          ),
        ],
      ),
    );
    final opening = DepositOpeningRepository(db, identity, clock: () => now);
    await time('opening deposits (20 cohorts)', () async {
      await opening.postOpening(
        OpeningCommand(
          operationId: 'opening',
          confirmed: true,
          cohorts: [
            for (var c = 0; c < 20; c++)
              OpeningCohortInput(
                containerItemId: bottles,
                rateCentavos: 100 * (c + 1),
                containers: 50,
              ),
          ],
        ),
      );
    });
    final cohorts = await opening.cohorts();
    await time('100 opening refunds', () async {
      for (var r = 0; r < 100; r++) {
        await opening.refund(
          operationId: 'opening-refund-$r',
          cohortId: cohorts[r % 20].id,
          containers: 2,
          method: r.isEven ? PaymentMethod.cash : PaymentMethod.gcash,
          bottlesReceived: true,
          moneyGiven: true,
        );
      }
    });
    expect((await db.select(db.saleReturns).get()).length, toReturn.length);

    // Scan path: barcode → size → sellable (price, stock, deposits).
    await time('scan lookup "BC512"', () async {
      final m = await products.findByBarcode('BC512') as ActiveBarcodeMatch;
      return sales.catalog.load([m.variantId]);
    });

    final ten = [
      for (var k = 0; k < 10; k++)
        CartLine(id: 'big-$k', variantId: variantIds[k * 97], quantity: 2),
    ];
    final tenTotal = await time(
      'quote 10 lines',
      () async => (await sales.quote(ten)).totalCentavos,
    );
    await time(
      'checkout 10 lines',
      () => sales.checkout(
        CheckoutCommand(
          operationId: 'big',
          lines: ten,
          expectedTotalCentavos: tenTotal,
          payment: CashInput(tenTotal),
        ),
      ),
    );

    final page = await time(
      'first history page (all)',
      () => sales.watchSales(const SaleFilter()).first,
    );
    expect(page, hasLength(100));
    await time(
      'history search receipt "005000"',
      () => sales.watchSales(const SaleFilter(query: '005000')).first,
    );
    await time(
      'history search item "Produkto 512"',
      () => sales.watchSales(const SaleFilter(query: 'Produkto 512')).first,
    );
    final day = sales.today();
    final totals = await time(
      'daily totals (today)',
      () => sales.dailyTotals(day),
    );
    expect(totals.saleCount, greaterThan(0));
    expect(totals.returnCount, toReturn.length);
    expect(totals.openingRefundCount, 100);
    await time(
      'daily totals (busy past day)',
      () => sales.dailyTotals('2026-09-15'),
    );
    final bad = await time('reconcile sales ledger', () => sales.reconcile());
    expect(bad, isEmpty);
    expect(await inv.reconcile(), isEmpty);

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
      'restore validation incl. sales check',
      () => service.prepareRestore(archive.openRead(), declaredLength: size),
    );
    await service.discard(candidate);
    await service.discardStaging(archive);

    // ignore: avoid_print
    print(
      'PERF sales (10,000 sales, ${Platform.operatingSystem}): '
      '${timings.entries.map((e) => '${e.key}=${e.value}ms').join('; ')}; '
      'archive=${(size / 1024).round()} KiB',
    );
    expect(timings['scan lookup "BC512"']!, lessThan(200));
    for (final k in [
      'checkout 10 lines',
      'first history page (all)',
      'daily totals (today)',
      'daily totals (busy past day)',
      'return (p95)',
    ]) {
      expect(timings[k]!, lessThan(1000), reason: k);
    }
  }, timeout: const Timeout(Duration(minutes: 20)));
}
