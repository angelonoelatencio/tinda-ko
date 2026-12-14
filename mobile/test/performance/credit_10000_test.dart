// Day 5 Palista performance check on a file database: 1,000 synthetic
// customers and about 10,000 debt events (opening debts, credit sales,
// repayments, corrections and credit-sale returns). Prints timings; the
// ceilings are generous regression guards (e.g. a missing index), not
// device benchmarks. Plan targets: customer search < 300 ms; statement
// < 1 s; credit checkout and repayment < 1 s; reconciliation and backup
// complete.
@Tags(['performance'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/database_profile.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/session/data_paths.dart';
import 'package:tindako/core/session/write_lock.dart';
import 'package:tindako/features/backup/data/backup_service.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/credit/data/customer_repository.dart';
import 'package:tindako/features/credit/domain/credit_models.dart';
import 'package:tindako/features/credit/domain/customer_records.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_models.dart';
import 'package:tindako/features/sales/data/sales_repository.dart';
import 'package:tindako/features/sales/domain/payment.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';

import '../support/test_database.dart';

void main() {
  test('1,000 customers and ~10,000 debt events', () async {
    final dir = Directory.systemTemp.createTempSync('tindako_credit_perf_');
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
    var now = DateTime.utc(2026, 9, 1, 2);
    final lock = WriteLock();
    final sales = SalesRepository(db, identity, lock: lock, clock: () => now);
    final customers = CustomerRepository(
      db,
      identity,
      lock: lock,
      clock: () => now,
    );
    final timings = <String, int>{};
    Future<T> time<T>(String label, Future<T> Function() body) async {
      final sw = Stopwatch()..start();
      final r = await body();
      timings[label] = sw.elapsedMilliseconds;
      return r;
    }

    final products = DriftProductRepository(db, identity);
    for (var i = 0; i < 200; i++) {
      await products.createProduct(
        ProductInput(
          name: 'Paninda $i',
          baseUnit: BaseUnit.piece,
          stockPolicy: StockPolicy.untracked,
          variants: [
            VariantInput(
              label: '1 pc',
              baseQuantity: 1,
              sellingPriceCentavos: 1000 + i * 5,
            ),
          ],
        ),
      );
    }
    final variantIds = [
      for (final v in await db.select(db.productVariants).get()) v.id,
    ];

    final ids = <String>[];
    await time('create 1,000 customers', () async {
      for (var i = 0; i < 1000; i++) {
        ids.add(
          await customers.create(
            CustomerInput(
              name: 'Suki ${i.toString().padLeft(4, '0')}',
              alias: i % 3 == 0 ? 'Ate $i' : null,
              phone: i % 5 == 0 ? '0917${i.toString().padLeft(7, '0')}' : null,
              creditLimitCentavos: i % 10 == 0 ? 50000000 : null,
              termDays: i % 2 == 0 ? 15 : null,
            ),
          ),
        );
      }
    });

    await time('500 opening debts', () async {
      for (var i = 0; i < 500; i++) {
        await customers.postOpening(
          OpeningDebtCommand(
            operationId: 'opening-$i',
            customerId: ids[i],
            amountCentavos: 5000 + i,
            confirmed: true,
            originalDate: '2026-08-${(1 + i % 28).toString().padLeft(2, '0')}',
          ),
        );
      }
    });

    final checkoutTimes = <int>[];
    final saleIds = <String>[];
    await time('6,000 credit sales', () async {
      for (var s = 0; s < 6000; s++) {
        if (s % 100 == 0) now = now.add(const Duration(days: 1));
        final lines = [
          for (var k = 0; k < 1 + s % 3; k++)
            CartLine(
              id: 'l$s-$k',
              variantId: variantIds[(s * 7 + k * 31) % variantIds.length],
              quantity: 1 + k,
            ),
        ];
        final total = (await sales.quote(lines)).totalCentavos;
        final paid = s % 4 == 0 ? 500 : 0;
        final sw = Stopwatch()..start();
        final r = await sales.checkout(
          CheckoutCommand(
            operationId: 'sale-$s',
            lines: lines,
            expectedTotalCentavos: total,
            payment: const CashInput(0),
            credit: CreditInput(
              customerId: ids[(s * 13) % 1000],
              paidCentavos: paid,
              payment: paid > 0 ? const CashInput(500) : null,
            ),
          ),
        );
        checkoutTimes.add(sw.elapsedMilliseconds);
        saleIds.add(r.saleId);
      }
    });
    checkoutTimes.sort();
    timings['credit checkout (median)'] =
        checkoutTimes[checkoutTimes.length ~/ 2];
    timings['credit checkout (p95)'] =
        checkoutTimes[checkoutTimes.length * 95 ~/ 100];

    final repayTimes = <int>[];
    await time('3,000 repayments (preview + post)', () async {
      for (var r = 0; r < 3000; r++) {
        if (r % 100 == 0) now = now.add(const Duration(hours: 6));
        final id = ids[(r * 7) % 1000];
        final balance = (await customers.getCustomer(id))!.balanceCentavos;
        if (balance <= 0) continue;
        final amount = balance < 2000 ? balance : 2000;
        final sw = Stopwatch()..start();
        final preview = await customers.previewReduction(id, amount);
        await customers.repay(
          RepaymentCommand(
            operationId: 'repay-$r',
            customerId: id,
            amountCentavos: amount,
            payment: r % 3 == 0
                ? const GcashInput(confirmed: true)
                : CashInput(amount),
            expected: preview.plain,
          ),
        );
        repayTimes.add(sw.elapsedMilliseconds);
      }
    });
    repayTimes.sort();
    timings['repayment (median)'] = repayTimes[repayTimes.length ~/ 2];
    timings['repayment (p95)'] = repayTimes[repayTimes.length * 95 ~/ 100];

    await time('300 corrections', () async {
      for (var c = 0; c < 300; c++) {
        final id = ids[(c * 11) % 1000];
        final up = c.isEven;
        final balance = (await customers.getCustomer(id))!.balanceCentavos;
        if (!up && balance < 100) continue;
        final preview = up ? null : await customers.previewReduction(id, 100);
        await customers.correct(
          CorrectionCommand(
            operationId: 'fix-$c',
            customerId: id,
            amountCentavos: 100,
            increase: up,
            reason: 'Pagtatama $c',
            expected: preview?.plain ?? const [],
          ),
        );
      }
    });

    await time('200 credit-sale returns', () async {
      var done = 0;
      for (var i = saleIds.length - 1; done < 200 && i >= 0; i -= 7) {
        final plan = await sales.returnPlan(saleIds[i]);
        if (plan.block != null) continue;
        await sales.returnSale(
          ReturnCommand(
            operationId: 'ret-$i',
            saleId: saleIds[i],
            reason: 'Ibinalik',
            dispositions: const {},
            goodsHandled: true,
            moneyReturned: true,
          ),
        );
        done++;
      }
    });

    final events =
        (await db
                .customSelect('SELECT COUNT(*) c FROM customer_debt_events')
                .getSingle())
            .read<int>('c');
    expect(events, greaterThan(9000));

    final page = await time(
      'palista first page (all)',
      () => customers.watchCustomers().first,
    );
    expect(page, hasLength(200));
    await time(
      'palista owing filter',
      () => customers.watchCustomers(filter: CustomerFilter.owing).first,
    );
    final found = await time(
      'customer search "ate 9"',
      () => customers.watchCustomers(query: 'ate 9').first,
    );
    expect(found, isNotEmpty);
    await time(
      'customer search by phone',
      () => customers.watchCustomers(query: '0917000').first,
    );
    await time('palista totals', () => customers.watchTotals().first);
    final busiest =
        (await db
                .customSelect(
                  'SELECT customer_id FROM customer_debt_events '
                  'GROUP BY customer_id ORDER BY COUNT(*) DESC LIMIT 1',
                )
                .getSingle())
            .read<String>('customer_id');
    final st = await time(
      'statement of busiest customer',
      () => customers.statement(busiest),
    );
    expect(st.lines, isNotEmpty);
    await time(
      'daily totals (busy day)',
      () => sales.dailyTotals(sales.today()),
    );
    final bad = await time('reconcile ledger', () => sales.reconcile());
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
      'restore validation incl. palista check',
      () => service.prepareRestore(archive.openRead(), declaredLength: size),
    );
    await service.discard(candidate);
    await service.discardStaging(archive);

    // ignore: avoid_print
    print(
      'PERF credit (1,000 customers, $events debt events, '
      '${Platform.operatingSystem}): '
      '${timings.entries.map((e) => '${e.key}=${e.value}ms').join('; ')}; '
      'archive=${(size / 1024).round()} KiB',
    );
    for (final k in [
      'customer search "ate 9"',
      'customer search by phone',
      'palista first page (all)',
    ]) {
      expect(timings[k]!, lessThan(300), reason: k);
    }
    for (final k in [
      'statement of busiest customer',
      'credit checkout (p95)',
      'repayment (p95)',
      'daily totals (busy day)',
    ]) {
      expect(timings[k]!, lessThan(1000), reason: k);
    }
  }, timeout: const Timeout(Duration(minutes: 20)));
}
