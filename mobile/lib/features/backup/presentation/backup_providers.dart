import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/backup_files.dart';
import '../data/backup_service.dart';

final backupFilesProvider = Provider<BackupFiles>(
  (ref) => const SystemBackupFiles(),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    paths: ref.watch(dataPathsProvider),
    profile: ref.watch(databaseProfileProvider),
    identity: ref.watch(localIdentityProvider),
    appVersion: ref.watch(appVersionProvider).value ?? '',
    lock: ref.watch(writeLockProvider),
  ),
);

/// Last successful backup export (UTC), or null when none yet.
final lastBackupProvider = StreamProvider.autoDispose<DateTime?>((ref) {
  final db = ref.watch(databaseProvider);
  final storeId = ref.watch(localIdentityProvider).storeId;
  return (db.select(db.appSettings)
        ..where((s) => s.storeId.equals(storeId))
        ..orderBy([(s) => OrderingTerm.asc(s.storeId)]))
      .watchSingle()
      .map(
        (row) => row.lastBackupAtUtc == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(
                row.lastBackupAtUtc!,
                isUtc: true,
              ),
      );
});
