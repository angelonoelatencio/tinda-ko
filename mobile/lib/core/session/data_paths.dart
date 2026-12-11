import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/database_profile.dart';

/// Where one profile's data lives inside app-private storage.
///
/// The database path is exactly the one Day 1 used (drift_flutter's
/// default: `<documents>/<name>.sqlite`), so updates keep existing data.
class DataPaths {
  DataPaths({required this.documentsDir, required this.profile});

  final Directory documentsDir;
  final DatabaseProfile profile;

  static Future<DataPaths> resolve(DatabaseProfile profile) async => DataPaths(
    documentsDir: await getApplicationDocumentsDirectory(),
    profile: profile,
  );

  File get databaseFile =>
      File(p.join(documentsDir.path, '${profile.fileName}.sqlite'));

  /// SQLite side files that belong with [databaseFile].
  List<File> get databaseSidecars => [
    for (final suffix in const ['-journal', '-wal', '-shm'])
      File('${databaseFile.path}$suffix'),
  ];

  Directory get photosDir =>
      Directory(p.join(documentsDir.path, 'photos', profile.fileName));

  /// Backup staging, restore staging, previous generation and journal.
  Directory get maintenanceDir =>
      Directory(p.join(documentsDir.path, 'maintenance', profile.fileName));

  File get restoreJournal =>
      File(p.join(maintenanceDir.path, 'restore_journal.json'));

  Directory get previousGeneration =>
      Directory(p.join(maintenanceDir.path, 'previous'));

  Directory get stagingRoot =>
      Directory(p.join(maintenanceDir.path, 'staging'));

  /// Automatic safety copies taken before a restore (latest few kept).
  Directory get safetyBackups =>
      Directory(p.join(maintenanceDir.path, 'safety'));
}
