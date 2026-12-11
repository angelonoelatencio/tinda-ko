import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/database/database_profile.dart';
import 'core/identity/local_identity.dart';
import 'core/providers.dart';
import 'features/products/data/demo_catalog.dart';
import 'features/products/data/product_repository.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/settings/presentation/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final profile = DatabaseProfile.current();
  final db = AppDatabase(profile.openExecutor());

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

  final preferences = await SettingsRepository(db, identity.storeId).load();

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWith((ref) {
          ref.onDispose(db.close);
          return db;
        }),
        databaseProfileProvider.overrideWithValue(profile),
        localIdentityProvider.overrideWithValue(identity),
        initialPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const TindaKoApp(),
    ),
  );
}
