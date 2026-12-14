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
import 'package:tindako/features/sales/data/deposit_opening_repository.dart';
import 'package:tindako/features/credit/domain/customer_records.dart';
import 'package:tindako/features/sales/data/sales_repository.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';
import 'package:tindako/features/sales/domain/sale_records.dart';

import '../../support/sales_fixture.dart';

// v6/v7 sales data (returns and opening deposits included) through backup
// and restore. Synthetic data only.

const _salesTables = [
  'sales',
  'sale_lines',
  'sale_payments',
  'deposit_events',
  'deposit_refunds',
  'sale_reversals',
  'sale_drafts',
  'sale_returns',
  'sale_return_lines',
  'deposit_opening_batches',
  'deposit_opening_cohorts',
  'deposit_opening_events',
  'customers',
  'customer_debt_events',
  'customer_debt_obligations',
  'customer_repayments',
  'customer_debt_allocations',
  'customer_repayment_refunds',
  'inventory_documents',
  'inventory_movements',
  'inventory_balances',
  'sync_outbox',
];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory tmp;
  late DataPaths paths;
  late AppDatabase db;
  late LocalIdentity identity;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('tk_backup_sales');
    paths = DataPaths(
      documentsDir: Directory(p.join(tmp.path, 'docs')),
      profile: DatabaseProfile.store,
    );
    await paths.documentsDir.create(recursive: true);
    db = AppDatabase(NativeDatabase(paths.databaseFile));
    identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Tindahan', isDemo: false);
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  BackupService service() => BackupService(
    paths: paths,
    profile: DatabaseProfile.store,
    identity: identity,
  );

  Future<Map<String, List<Map<String, Object?>>>> snapshot(
    AppDatabase d,
  ) async => {
    for (final t in _salesTables)
      t: [
        for (final r
            in await d.customSelect('SELECT * FROM $t ORDER BY rowid').get())
          r.data,
      ],
  };

  /// Two sales (one with a refunded bottle), an open cart; returns the
  /// softdrink size.
  Future<String> sellSome(SalesFixture f) async {
    final coke = await f.item('Softdrink', policy: StockPolicy.tracked);
    final full = await f.pool(coke);
    await f.open(full, 24, cost: 24000);
    final empties = await f.containerPool('Bote');
    await f.open(empties, 0);
    await f.deposit(coke.v, empties);
    final r = await f.sell([f.line(coke.v, q: 2, empties: 1)], tendered: 5000);
    await f.sell([f.line(coke.v)], gcash: true);
    final line = await (db.select(
      db.saleLines,
    )..where((l) => l.saleId.equals(r.saleId))).getSingle();
    await f.sales.refundDeposit(
      RefundCommand(
        operationId: 'refund-1',
        saleLineId: line.id,
        containers: 1,
        method: PaymentMethod.cash,
        bottlesReceived: true,
        moneyGiven: true,
      ),
    );
    // v7: a returned sale and opening deposits with a refund.
    final ret = await f.sell([f.line(coke.v)]);
    await f.sales.returnSale(
      ReturnCommand(
        operationId: 'return-1',
        saleId: ret.saleId,
        reason: 'Mali ang lasa',
        dispositions: {full: ReturnDisposition.restock},
        goodsHandled: true,
        moneyReturned: true,
        depositsReviewed: true,
      ),
    );
    final opening = DepositOpeningRepository(db, identity);
    await opening.postOpening(
      OpeningCommand(
        operationId: 'opening-1',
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
    await opening.refund(
      operationId: 'opening-refund-1',
      cohortId: (await opening.cohorts()).single.id,
      containers: 3,
      method: PaymentMethod.cash,
      bottlesReceived: true,
      moneyGiven: true,
    );
    // v8: palista — opening debt, a part-paid credit sale, a repayment,
    // a correction, a returned credit sale and an undone repayment.
    final kape = await f.item(
      'Kape',
      price: 3000,
      policy: StockPolicy.untracked,
    );
    final ana = await f.customer('Ana', limit: 100000, term: 7);
    await f.customers.postOpening(
      OpeningDebtCommand(
        operationId: 'debt-opening-1',
        customerId: ana,
        amountCentavos: 5000,
        confirmed: true,
        originalDate: '2026-11-01',
      ),
    );
    await f.sellOnCredit(ana, [f.line(kape.v)], paid: 1000, tendered: 2000);
    final cancel = await f.sellOnCredit(ana, [f.line(kape.v, q: 2)]);
    await f.repay(ana, 9000, gcash: true);
    await f.customers.correct(
      CorrectionCommand(
        operationId: 'debt-fix-1',
        customerId: ana,
        amountCentavos: 700,
        increase: true,
        reason: 'Nakalimutang ilista',
      ),
    );
    await f.sales.returnSale(
      ReturnCommand(
        operationId: 'credit-return-1',
        saleId: cancel.saleId,
        reason: 'Ibinalik',
        dispositions: const {},
        goodsHandled: true,
        moneyReturned: true,
      ),
    );
    await f.repay(ana, 500, op: 'repay-undo-me');
    final undoMe = (await f.customers.statement(ana)).lines.last.eventId;
    await f.customers.undo(
      DebtUndoCommand(
        operationId: 'undo-1',
        eventId: undoMe,
        reason: 'Mali',
        moneyReturned: true,
      ),
    );
    await f.customers.archive(await f.customer('Walang utang'));
    final draft = await f.sales.openDraft();
    await f.sales.saveDraft(draft.id, [f.line(coke.v, q: 4)]);
    return coke.v;
  }

  test(
    'round trip keeps sales, deposits, refunds, the cart and outbox',
    () async {
      final f = SalesFixture(db, identity);
      final coke = await sellSome(f);
      final before = await snapshot(db);
      final s = service();
      final archive = await s.createArchive(db);
      // A sale after the backup is not in it.
      await f.sell([f.line(coke)]);
      final candidate = await s.prepareRestore(archive.openRead());
      expect(
        candidate.manifest.schemaVersion,
        AppDatabase.currentSchemaVersion,
      );
      await s.discardStaging(archive);
      await db.close();
      final journal = RestoreJournal(paths);
      await journal.swapIn(
        stagedDb: candidate.databaseFile,
        stagedPhotos: candidate.photosDir,
      );
      db = AppDatabase(NativeDatabase(paths.databaseFile));
      expect(await snapshot(db), before);
      final g = SalesFixture(db, identity);
      expect(await g.sales.reconcile(), isEmpty);
      expect(await g.inv.reconcile(), isEmpty);
      expect((await g.sales.openDraft()).lines.single.quantity, 4);
      // Receipt numbers continue from the restored data.
      expect((await g.sell([g.line(coke)])).receiptNumber, 6);
      expect(
        (await g.customers.watchTotals().first).outstandingCentavos,
        700,
        reason:
            'opening 50 + credit 20 + 60 − repaid 90 + correction 7 − '
            'cancelled 40 (the undone ₱5 repayment nets to zero)',
      );
      expect(
        (await DepositOpeningRepository(
          db,
          identity,
        ).cohorts()).single.outstandingCentavos,
        4500,
      );
      await journal.commit();
      await s.discard(candidate);
    },
  );

  test(
    'a backup whose sale totals disagree with its lines is refused',
    () async {
      final f = SalesFixture(db, identity);
      await sellSome(f);
      await db.customStatement(
        'UPDATE sales SET merchandise_centavos = merchandise_centavos + 100, '
        'total_centavos = total_centavos + 100 WHERE receipt_number = 1',
      );
      await expectLater(
        service().createArchive(db),
        throwsA(
          isA<BackupException>().having(
            (e) => e.code,
            'code',
            BackupError.corruptDatabase,
          ),
        ),
      );
    },
  );

  test('a backup whose customer balance disagrees with its ledger is '
      'refused', () async {
    final f = SalesFixture(db, identity);
    await sellSome(f);
    await db.customStatement(
      "UPDATE customers SET balance_centavos = balance_centavos + 100 "
      "WHERE display_name = 'Ana'",
    );
    await expectLater(
      service().createArchive(db),
      throwsA(
        isA<BackupException>().having(
          (e) => e.code,
          'code',
          BackupError.corruptDatabase,
        ),
      ),
    );
  });

  test(
    'a backup whose repayment refunds exceed the repayment is refused',
    () async {
      final f = SalesFixture(db, identity);
      await sellSome(f);
      await db.customStatement(
        'UPDATE customer_repayment_refunds SET amount_centavos = '
        "amount_centavos + 100000 WHERE kind = 'sale_cancel'",
      );
      await expectLater(
        service().createArchive(db),
        throwsA(isA<BackupException>()),
      );
    },
  );

  test('a backup whose opening liability went negative is refused', () async {
    final f = SalesFixture(db, identity);
    await sellSome(f);
    await db.customStatement(
      "UPDATE deposit_opening_events SET containers = -20, "
      "amount_centavos = -10000 WHERE kind = 'refund'",
    );
    await expectLater(
      service().createArchive(db),
      throwsA(
        isA<BackupException>().having(
          (e) => e.code,
          'code',
          BackupError.corruptDatabase,
        ),
      ),
    );
  });

  test('a backup with a sale both reversed and returned is refused', () async {
    final f = SalesFixture(db, identity);
    await sellSome(f);
    final returned = (await (db.select(
      db.saleReturns,
    )..where((r) => r.operationId.equals('return-1'))).getSingle()).saleId;
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await db.customStatement(
      "INSERT INTO sale_reversals (id, store_id, device_id, operation_id, "
      "payload_hash, sale_id, reason, merchandise_centavos, service_centavos, "
      "charge_centavos, deposit_centavos, total_centavos, payment_method, "
      "business_date, posted_at_utc) SELECT 'x', store_id, device_id, 'x', 'x', id, 'x', "
      "merchandise_centavos, service_centavos, charge_centavos, "
      "deposit_centavos, total_centavos, payment_method, business_date, "
      "posted_at_utc FROM sales WHERE id = '$returned'",
    );
    await expectLater(
      service().createArchive(db),
      throwsA(isA<BackupException>()),
    );
  });

  group('interrupted restore with v7 sales', () {
    late int backupSales;

    Future<RestoreCandidate> candidate() async {
      final f = SalesFixture(db, identity);
      final coke = await sellSome(f);
      backupSales = (await db.select(db.sales).get()).length;
      final c = await service().prepareRestore(
        (await service().createArchive(db)).openRead(),
      );
      await f.sell([f.line(coke)]);
      await db.close();
      return c;
    }

    Future<int> liveSales() async {
      final d = AppDatabase(NativeDatabase(paths.databaseFile));
      try {
        final g = SalesFixture(d, identity);
        expect(await g.sales.reconcile(), isEmpty);
        expect(await g.inv.reconcile(), isEmpty);
        return (await d.select(d.sales).get()).length;
      } finally {
        await d.close();
      }
    }

    tearDown(() async {
      db = AppDatabase(NativeDatabase.memory()); // outer tearDown closes
    });

    test('crash after swap, before commit → the newer sales kept', () async {
      final c = await candidate();
      await RestoreJournal(paths)
          .swapIn(stagedDb: c.databaseFile, stagedPhotos: c.photosDir);
      expect(await RestoreJournal(paths).recover(), RecoveryOutcome.rolledBack);
      expect(await liveSales(), backupSales + 1);
    });

    test('crash after commit flag → the backup sales, consistent', () async {
      final c = await candidate();
      final journal = RestoreJournal(paths);
      await journal.swapIn(stagedDb: c.databaseFile, stagedPhotos: c.photosDir);
      paths.restoreJournal.writeAsStringSync('{"phase":"committed"}');
      expect(await journal.recover(), RecoveryOutcome.finishedCommit);
      expect(await liveSales(), backupSales);
    });
  });
}
