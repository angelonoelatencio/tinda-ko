import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/app.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/database/database_profile.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/providers.dart';
import 'package:tindako/core/session/data_paths.dart';
import 'package:tindako/core/session/session_controller.dart';
import 'package:tindako/features/scanner/domain/scan_feedback.dart';
import 'package:tindako/features/scanner/presentation/scanner_providers.dart';
import 'package:tindako/features/settings/data/settings_repository.dart';
import 'package:tindako/features/settings/domain/app_preferences.dart';
import 'package:tindako/features/settings/presentation/settings_providers.dart';
import 'package:tindako/features/store/data/store_repository.dart';
import 'package:tindako/features/store/presentation/store_providers.dart';

import 'fake_scan_feedback.dart';
import 'test_database.dart';

/// Pumps the full app against a seeded in-memory demo database, or with
/// [realStore] an empty real store that has not finished setup.
Future<({AppDatabase db, LocalIdentity identity})> pumpTindaKo(
  WidgetTester tester, {
  bool realStore = false,
  List<Override> overrides = const [],
  DisplayMode? mode,
  AppLanguage? language,
  SessionController? session,
  ({AppDatabase db, LocalIdentity identity})? seeded,

  /// Defaults to a silent [RecordingScanFeedback].
  ScanFeedback? scanFeedback,
}) async {
  final ({AppDatabase db, LocalIdentity identity}) data =
      seeded ??
      (realStore
          ? await openRealStore()
          : await openSeededDemo().then(
              (s) => (db: s.db, identity: s.identity),
            ));
  final profile = realStore ? DatabaseProfile.store : DatabaseProfile.demo;
  final store = await StoreRepository(data.db, data.identity).loadStore();
  final docs = Directory.systemTemp.createTempSync('tindako_widget_');
  final settings = SettingsRepository(data.db, data.identity.storeId);
  if (mode != null) await settings.setMode(mode);
  if (language != null) await settings.setLocale(language);
  final prefs = await settings.load();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(data.db),
        databaseProfileProvider.overrideWithValue(profile),
        localIdentityProvider.overrideWithValue(data.identity),
        initialPreferencesProvider.overrideWithValue(prefs),
        appVersionProvider.overrideWith((ref) async => '1.0.0+1'),
        dataPathsProvider.overrideWithValue(
          DataPaths(documentsDir: docs, profile: profile),
        ),
        initialStoreInfoProvider.overrideWithValue(store),
        sessionControllerProvider.overrideWithValue(
          session ?? FakeSessionController(),
        ),
        scanFeedbackProvider.overrideWithValue(
          scanFeedback ?? RecordingScanFeedback(),
        ),
        ...overrides,
      ],
      child: const TindaKoApp(),
    ),
  );
  await settle(tester);

  addTearDown(() async {
    // Unmount first so Drift stream subscriptions are cancelled, then close.
    await tester.pumpWidget(const SizedBox.shrink());
    await data.db.close();
    try {
      docs.deleteSync(recursive: true);
    } on FileSystemException {
      // Best effort on Windows.
    }
  });

  return (db: data.db, identity: data.identity);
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
    // Long pages (settings at 200% text) need more than the default 50.
    maxScrolls: 120,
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

/// Records restore requests instead of swapping data.
class FakeSessionController implements SessionController {
  int calls = 0;

  @override
  Future<void> replaceData({
    required Future<void> Function() swap,
    required Future<void> Function() rollback,
    required Future<void> Function() commit,
  }) async => calls++;
}
