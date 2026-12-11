import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/settings_repository.dart';
import '../domain/app_preferences.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider).storeId,
  ),
);

/// Preferences read before the first frame, so the app never flashes the
/// wrong language. Overridden in `main()`.
final initialPreferencesProvider = Provider<AppPreferences>(
  (ref) => const AppPreferences(),
);

final preferencesProvider = StreamProvider<AppPreferences>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// Current preferences, falling back to the initial snapshot while loading.
final currentPreferencesProvider = Provider<AppPreferences>(
  (ref) =>
      ref.watch(preferencesProvider).value ??
      ref.watch(initialPreferencesProvider),
);
