import '../../features/products/data/demo_catalog.dart';
import '../../features/products/data/photo_storage.dart';
import '../../features/products/data/product_repository.dart';
import '../../features/settings/data/settings_repository.dart';
import '../../features/settings/domain/app_preferences.dart';
import '../../features/store/data/store_repository.dart';
import '../database/app_database.dart';
import '../database/database_profile.dart';
import '../identity/local_identity.dart';
import 'data_paths.dart';
import 'write_lock.dart';

/// Everything opened for one profile before the first frame.
class AppSession {
  const AppSession({
    required this.profile,
    required this.paths,
    required this.db,
    required this.identity,
    required this.preferences,
    required this.store,
    required this.lock,
  });

  final DatabaseProfile profile;
  final DataPaths paths;
  final AppDatabase db;
  final LocalIdentity identity;
  final AppPreferences preferences;
  final StoreInfo store;
  final WriteLock lock;

  /// Opens (and migrates) the database, ensures the store identity, seeds
  /// the demo catalog in the demo profile only, and loads preferences.
  static Future<AppSession> open(
    DatabaseProfile profile,
    DataPaths paths, {
    AppDatabase Function()? openDatabase,
  }) async {
    final db =
        openDatabase?.call() ??
        AppDatabase(profile.openExecutor(paths.databaseFile.path));
    try {
      final identity = await IdentityService(db).ensureInitialized(
        defaultStoreName: profile.isDemo ? 'Demo Tindahan' : 'Aking Tindahan',
        isDemo: profile.isDemo,
      );
      if (profile.isDemo) {
        // DEMO ONLY: seeds the separate demo database; never the real store.
        await DemoCatalogSeeder(
          db,
          identity,
          DriftProductRepository(db, identity),
        ).seed();
      }
      await PhotoStorage(paths.photosDir).cleanTemporaryFiles();
      return AppSession(
        profile: profile,
        paths: paths,
        db: db,
        identity: identity,
        preferences: await SettingsRepository(db, identity.storeId).load(),
        store: await StoreRepository(db, identity).loadStore(),
        lock: WriteLock(),
      );
    } on Object {
      await db.close();
      rethrow;
    }
  }
}
