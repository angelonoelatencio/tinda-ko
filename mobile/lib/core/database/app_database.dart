import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Stores, Devices, AppSettings, Products, ProductVariants, SyncOutbox],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Bump only together with an explicit step in [migration].
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Explicit, non-destructive migrations only. There is deliberately no
      // "drop and recreate" fallback: that would erase a store's records.
      throw UnsupportedError(
        'No migration path from schema v$from to v$to. '
        'Add an explicit migration step before releasing schema v$to.',
      );
    },
    beforeOpen: (details) async {
      // SQLite disables FK enforcement per connection by default.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
