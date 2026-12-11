import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/features/products/data/demo_catalog.dart';
import 'package:tindako/features/products/data/product_repository.dart';

AppDatabase openMemoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  // closeStreamsSynchronously avoids pending timers in widget tests.
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

AppDatabase openFileDatabase(File file) {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase(file));
}

/// A demo database with identity and the demo catalog, as the debug app has.
Future<({AppDatabase db, LocalIdentity identity, DriftProductRepository repo})>
openSeededDemo() async {
  final db = openMemoryDatabase();
  final identity = await IdentityService(db)
      .ensureInitialized(defaultStoreName: 'Demo', isDemo: true);
  final repo = DriftProductRepository(db, identity);
  await DemoCatalogSeeder(db, identity, repo).seed();
  return (db: db, identity: identity, repo: repo);
}

/// A real (non-demo) store that has not completed first-run setup.
Future<({AppDatabase db, LocalIdentity identity})> openRealStore() async {
  final db = openMemoryDatabase();
  final identity = await IdentityService(db)
      .ensureInitialized(defaultStoreName: 'Aking Tindahan', isDemo: false);
  return (db: db, identity: identity);
}
