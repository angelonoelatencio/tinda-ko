import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/app.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/database/database_profile.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/providers.dart';
import 'package:tindako/features/settings/data/settings_repository.dart';
import 'package:tindako/features/settings/presentation/settings_providers.dart';

import 'test_database.dart';

/// Pumps the full app against a seeded in-memory demo database.
Future<({AppDatabase db, LocalIdentity identity})> pumpTindaKo(
  WidgetTester tester,
) async {
  final seeded = await openSeededDemo();
  final prefs = await SettingsRepository(
    seeded.db,
    seeded.identity.storeId,
  ).load();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(seeded.db),
        databaseProfileProvider.overrideWithValue(DatabaseProfile.demo),
        localIdentityProvider.overrideWithValue(seeded.identity),
        initialPreferencesProvider.overrideWithValue(prefs),
        appVersionProvider.overrideWith((ref) async => '1.0.0+1'),
      ],
      child: const TindaKoApp(),
    ),
  );
  await settle(tester);

  addTearDown(() async {
    // Unmount first so Drift stream subscriptions are cancelled, then close.
    await tester.pumpWidget(const SizedBox.shrink());
    await seeded.db.close();
  });

  return (db: seeded.db, identity: seeded.identity);
}

/// Lets Drift query streams emit, then settles animations.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pumpAndSettle();
  }
}

/// Scrolls the keyed list ('home-list', 'price-results', 'settings-list')
/// until [finder] is visible.
Future<void> scrollTo(
  WidgetTester tester,
  Finder finder,
  String listKey,
) async {
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find
        .descendant(
          of: find.byKey(Key(listKey)),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  // Bring it fully on screen so taps land on it.
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

/// Simulates a narrow phone with large accessibility text.
void useNarrowPhone(WidgetTester tester, {double textScale = 2.0}) {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
