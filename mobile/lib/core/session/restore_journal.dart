import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'data_paths.dart';

enum RecoveryOutcome { nothingToDo, rolledBack, finishedCommit }

/// Swaps a validated staged database + photo folder in for the live ones,
/// recoverably.
///
/// Every step is a same-volume rename. The journal is written before any
/// move, so after a crash at any point [recover] restores the previous
/// complete generation (never a mixed database/photo state):
/// 1. live → `previous/` (old out), 2. staged → live (new in),
/// 3. new data opens and validates, 4. commit deletes `previous/`.
class RestoreJournal {
  RestoreJournal(this.paths);

  final DataPaths paths;

  static const _phaseSwapping = 'swapping';
  static const _phaseCommitted = 'committed';

  Directory get _prev => paths.previousGeneration;
  File get _prevDb => File(p.join(_prev.path, 'database.sqlite'));
  Directory get _prevPhotos => Directory(p.join(_prev.path, 'photos'));

  Future<void> _write(String phase) async {
    await paths.maintenanceDir.create(recursive: true);
    final tmp = File('${paths.restoreJournal.path}.tmp');
    await tmp.writeAsString(jsonEncode({'phase': phase}), flush: true);
    await tmp.rename(paths.restoreJournal.path);
  }

  Future<String?> _phase() async {
    if (!await paths.restoreJournal.exists()) return null;
    try {
      final m = jsonDecode(await paths.restoreJournal.readAsString());
      return (m as Map<String, Object?>)['phase'] as String?;
    } on Object {
      return _phaseSwapping; // Unreadable → treat as unfinished.
    }
  }

  /// Database must be closed. [stagedPhotos] may be absent (no photos).
  Future<void> swapIn({
    required File stagedDb,
    required Directory stagedPhotos,
  }) async {
    if (await _prev.exists()) await _prev.delete(recursive: true);
    // Guarantee both live items exist so "old out" always moves both.
    await paths.photosDir.create(recursive: true);
    if (!await stagedPhotos.exists()) {
      await stagedPhotos.create(recursive: true);
    }

    await _write(_phaseSwapping);
    await _prev.create(recursive: true);
    // Old out.
    for (final side in paths.databaseSidecars) {
      if (await side.exists()) await side.delete();
    }
    if (await paths.databaseFile.exists()) {
      await paths.databaseFile.rename(_prevDb.path);
    }
    await paths.photosDir.rename(_prevPhotos.path);
    // New in.
    await stagedDb.rename(paths.databaseFile.path);
    await paths.photosDir.parent.create(recursive: true);
    await stagedPhotos.rename(paths.photosDir.path);
  }

  /// Puts the previous generation back. Safe to call repeatedly.
  Future<void> rollback() async {
    if (await _prevDb.exists()) {
      for (final f in [paths.databaseFile, ...paths.databaseSidecars]) {
        if (await f.exists()) await f.delete();
      }
      await _prevDb.rename(paths.databaseFile.path);
    }
    if (await _prevPhotos.exists()) {
      if (await paths.photosDir.exists()) {
        await paths.photosDir.delete(recursive: true);
      }
      await _prevPhotos.rename(paths.photosDir.path);
    }
    await _finish();
  }

  /// New data opened and validated: drop the previous generation.
  Future<void> commit() async {
    await _write(_phaseCommitted);
    await _finish();
  }

  Future<void> _finish() async {
    if (await _prev.exists()) await _prev.delete(recursive: true);
    if (await paths.restoreJournal.exists()) {
      await paths.restoreJournal.delete();
    }
  }

  /// Run at startup, before the database is opened.
  Future<RecoveryOutcome> recover() async {
    if (await paths.stagingRoot.exists()) {
      await paths.stagingRoot.delete(recursive: true);
    }
    final phase = await _phase();
    if (phase == null) return RecoveryOutcome.nothingToDo;
    if (phase == _phaseCommitted) {
      await _finish();
      return RecoveryOutcome.finishedCommit;
    }
    await rollback();
    return RecoveryOutcome.rolledBack;
  }
}
