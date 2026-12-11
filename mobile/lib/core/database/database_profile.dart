import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

/// Which database file the app opens.
///
/// Demo data lives in a separate SQLite file (`tindako_demo.sqlite`) so it can
/// never become, or be mixed into, a real store database (`tindako.sqlite`).
enum DatabaseProfile {
  demo('tindako_demo'),
  store('tindako');

  const DatabaseProfile(this.fileName);

  /// File name without the `.sqlite` extension.
  final String fileName;

  bool get isDemo => this == DatabaseProfile.demo;

  /// Debug builds use the demo database. Release/profile builds always use
  /// the real store database and never seed demo data.
  ///
  /// `--dart-define=TINDAKO_DEMO=false` lets a debug build open the empty
  /// real-store database for testing.
  static DatabaseProfile current() {
    const demoFlag = bool.fromEnvironment('TINDAKO_DEMO', defaultValue: true);
    return kDebugMode && demoFlag
        ? DatabaseProfile.demo
        : DatabaseProfile.store;
  }

  /// Persistent SQLite file in the app-private documents directory, at
  /// [path] (see `DataPaths.databaseFile`: the same path Day 1 used).
  QueryExecutor openExecutor(String path) => driftDatabase(
    name: fileName,
    native: DriftNativeOptions(databasePath: () async => path),
  );
}
