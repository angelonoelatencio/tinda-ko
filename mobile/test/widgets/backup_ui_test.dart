import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/core/database/database_profile.dart';
import 'package:tindako/core/session/data_paths.dart';
import 'package:tindako/features/backup/data/backup_files.dart';
import 'package:tindako/features/backup/data/backup_service.dart';
import 'package:tindako/features/backup/presentation/backup_providers.dart';

import '../support/pump_app.dart';
import '../support/test_database.dart';

/// Stands in for the system document picker.
class FakeBackupFiles implements BackupFiles {
  FakeBackupFiles({this.saveAs, this.picked});
  final String? saveAs;
  final PickedBackup? picked;
  int saves = 0;

  @override
  Future<String?> save(File archive, String suggestedName) async {
    saves++;
    return saveAs;
  }

  @override
  Future<PickedBackup?> pick() async => picked;
}

Future<void> openSettingsBackup(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('home-settings')));
  await settle(tester);
  await scrollTo(
    tester,
    find.byKey(const Key('backup-restore')),
    'settings-list',
  );
}

/// Runs real file I/O (archive, VACUUM INTO) and waits for [done].
Future<void> runUntil(WidgetTester tester, bool Function() done) async {
  bool busy() => find.byType(LinearProgressIndicator).evaluate().isNotEmpty;
  for (var i = 0; i < 200 && (!done() || busy()); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  await settle(tester);
}

void main() {
  testWidgets('make a backup records the time; nothing else changes', (
    tester,
  ) async {
    final files = FakeBackupFiles(saveAs: 'TindaKo-backup.tindako');
    final app = await pumpTindaKo(
      tester,
      overrides: [backupFilesProvider.overrideWithValue(files)],
    );
    await openSettingsBackup(tester);
    expect(find.text('Wala pang backup.'), findsOneWidget);
    final productsBefore = await app.db.select(app.db.products).get();

    await tester.tap(find.byKey(const Key('backup-create')));
    await runUntil(
      tester,
      () => find.text('Wala pang backup.').evaluate().isEmpty,
    );

    expect(files.saves, 1);
    expect(find.textContaining('Huling backup:'), findsOneWidget);
    final settings = await app.db.select(app.db.appSettings).getSingle();
    expect(settings.lastBackupFileName, 'TindaKo-backup.tindako');
    expect(await app.db.select(app.db.products).get(), productsBefore);
  });

  testWidgets('cancelled save keeps "no backup yet"', (tester) async {
    final files = FakeBackupFiles();
    await pumpTindaKo(
      tester,
      overrides: [backupFilesProvider.overrideWithValue(files)],
    );
    await openSettingsBackup(tester);

    await tester.tap(find.byKey(const Key('backup-create')));
    await runUntil(tester, () => files.saves > 0);
    await runUntil(
      tester,
      () => find.text('Hindi na-save ang backup.').evaluate().isNotEmpty,
    );

    expect(find.text('Wala pang backup.'), findsOneWidget);
  });

  testWidgets('a non-backup file is rejected before any confirmation', (
    tester,
  ) async {
    final files = FakeBackupFiles(
      picked: PickedBackup(
        name: 'notes.txt',
        length: 5,
        open: () => Stream.value('hello'.codeUnits),
      ),
    );
    await pumpTindaKo(
      tester,
      overrides: [backupFilesProvider.overrideWithValue(files)],
    );
    await openSettingsBackup(tester);

    await tester.tap(find.byKey(const Key('backup-restore')));
    await runUntil(
      tester,
      () => find
          .text('Hindi ito TindaKo backup file, o sira ito.')
          .evaluate()
          .isNotEmpty,
    );

    expect(
      find.text('Hindi ito TindaKo backup file, o sira ito.'),
      findsOneWidget,
    );
    expect(find.text('Palitan ang datos'), findsNothing);
  });

  testWidgets(
    'valid backup: cancel keeps data; confirm requests the data swap',
    (tester) async {
      // A backup of this same demo store, made outside the widget tree.
      final source = await openSeededDemo();
      final tmp = Directory.systemTemp.createTempSync('tindako_bk_src_');
      addTearDown(() {
        try {
          tmp.deleteSync(recursive: true);
        } on FileSystemException {
          // Best effort on Windows.
        }
      });
      final archive = (await tester.runAsync(
        () => BackupService(
          paths: DataPaths(documentsDir: tmp, profile: DatabaseProfile.demo),
          profile: DatabaseProfile.demo,
          identity: source.identity,
        ).createArchive(source.db),
      ))!;

      final session = FakeSessionController();
      final files = FakeBackupFiles(
        picked: PickedBackup(
          name: 'backup.tindako',
          length: archive.lengthSync(),
          open: archive.openRead,
        ),
      );
      // The app under test uses the same store identity as the backup.
      await pumpTindaKo(
        tester,
        session: session,
        overrides: [backupFilesProvider.overrideWithValue(files)],
        seeded: (db: source.db, identity: source.identity),
      );
      await openSettingsBackup(tester);

      await tester.tap(find.byKey(const Key('backup-restore')));
      await runUntil(
        tester,
        () => find.text('Palitan ang datos').evaluate().isNotEmpty,
      );
      expect(find.textContaining('PAPALITAN'), findsOneWidget);

      // Cancel first: nothing is replaced.
      await tester.tap(find.text('Kanselahin'));
      await runUntil(tester, () => true);
      expect(session.calls, 0);

      await tester.tap(find.byKey(const Key('backup-restore')));
      await runUntil(
        tester,
        () => find.text('Palitan ang datos').evaluate().isNotEmpty,
      );
      await tester.tap(find.text('Palitan ang datos'));
      await runUntil(tester, () => session.calls > 0);

      expect(session.calls, 1);
    },
  );
}
