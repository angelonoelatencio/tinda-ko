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
import 'package:tindako/features/sales/data/sales_repository.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';

import '../../support/sales_fixture.dart';

// v6 sales data through backup and restore. Synthetic data only.

const _salesTables = [
  'sales',
  'sale_lines',
  'sale_payments',
  'deposit_events',
  'deposit_refunds',
  'sale_reversals',
  'sale_drafts',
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
      expect((await g.sell([g.line(coke)])).receiptNumber, 3);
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

  group('interrupted restore with v6 sales', () {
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
