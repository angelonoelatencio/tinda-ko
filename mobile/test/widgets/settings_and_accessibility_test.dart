import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/features/scanner/presentation/scanner_providers.dart';
import 'package:tindako/features/settings/data/settings_repository.dart';
import 'package:tindako/features/settings/domain/app_preferences.dart';

import '../support/fake_camera.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('switching to English updates labels and persists', (
    tester,
  ) async {
    final app = await pumpTindaKo(tester);

    await tester.tap(find.byKey(const Key('home-settings')));
    await settle(tester);
    await tester.tap(find.text('English'));
    await settle(tester);

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Sell'), findsOneWidget);
    expect(find.text('Good day!'), findsOneWidget);
    expect(find.text('Offline mode — saved on this phone'), findsOneWidget);

    final stored = await SettingsRepository(
      app.db,
      app.identity.storeId,
    ).load();
    expect(stored.language, AppLanguage.english);

    // And back to Filipino.
    await tester.tap(find.byKey(const Key('home-settings')));
    await settle(tester);
    await tester.tap(find.text('Filipino'));
    await settle(tester);
    expect(find.text('Wika'), findsOneWidget);
  });

  testWidgets('larger text preference scales on top of system setting', (
    tester,
  ) async {
    final app = await pumpTindaKo(tester);

    await tester.tap(find.byKey(const Key('home-settings')));
    await settle(tester);
    await scrollTo(tester, find.text('Mas malaki'), 'settings-list');
    await tester.tap(find.text('Mas malaki'));
    await settle(tester);

    final context = tester.element(find.text('Mas malaki'));
    expect(MediaQuery.textScalerOf(context).scale(10), closeTo(13, 0.01));

    final stored = await SettingsRepository(
      app.db,
      app.identity.storeId,
    ).load();
    expect(stored.textSize, TextSizePreference.extraLarge);
  });

  testWidgets('owner view is labeled as display-only and shows SKU', (
    tester,
  ) async {
    await pumpTindaKo(tester);

    await tester.tap(find.byKey(const Key('home-settings')));
    await settle(tester);
    expect(
      find.text('Pang-display lang ito. Hindi ito password o lock.'),
      findsOneWidget,
    );
    await scrollTo(tester, find.text('Pang-may-ari'), 'settings-list');
    await tester.tap(find.text('Pang-may-ari'));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);

    await tester.tap(find.text('Presyo'));
    await settle(tester);
    expect(find.text('Mantika • OIL-001'), findsOneWidget);
  });

  group('320dp width at 200% text', () {
    testWidgets('home has no overflow', (tester) async {
      useNarrowPhone(tester);
      await pumpTindaKo(tester);
      expect(tester.takeException(), isNull);

      await scrollTo(tester, find.text('Mga Benta'), 'home-list');
      expect(tester.takeException(), isNull);
    });

    testWidgets('price lookup has no overflow', (tester) async {
      useNarrowPhone(tester);
      await pumpTindaKo(tester);
      await scrollTo(tester, find.text('Presyo'), 'home-list');
      await tester.tap(find.text('Presyo'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'mantika');
      await settle(tester);

      expect(tester.takeException(), isNull);
      await scrollTo(tester, find.text('₱45.00'), 'price-results');
      expect(tester.takeException(), isNull);

      final menu = find.byTooltip('Iba pang aksyon para sa Cooking Oil');
      await tester.drag(
        find.byKey(const Key('price-results')),
        const Offset(0, 2000),
      );
      await settle(tester);
      await tester.ensureVisible(menu);
      await settle(tester);
      await tester.tap(menu);
      await settle(tester);
      await tester.tap(find.text('Tingnan ang detalye'));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('settings and coming-soon have no overflow', (tester) async {
      useNarrowPhone(tester);
      await pumpTindaKo(tester);
      await tester.tap(find.byKey(const Key('home-settings')));
      await settle(tester);
      await scrollTo(tester, find.textContaining('Bersyon'), 'settings-list');
      expect(tester.takeException(), isNull);

      await tester.binding.handlePopRoute();
      await settle(tester);
      await scrollTo(tester, find.text('Magbenta'), 'home-list');
      await tester.tap(find.text('Magbenta'));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('accessibility guidelines', () {
    for (final screen in [
      'home',
      'prices',
      'settings',
      'favorites',
      'scanner',
    ]) {
      testWidgets('$screen meets tap-target and label guidelines', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpTindaKo(
          tester,
          overrides: [
            barcodeCameraFactoryProvider.overrideWithValue(FakeCamera.new),
          ],
        );
        if (screen == 'prices') {
          await tester.tap(find.text('Presyo'));
          await settle(tester);
        } else if (screen == 'settings') {
          await tester.tap(find.byKey(const Key('home-settings')));
          await settle(tester);
        } else if (screen == 'favorites') {
          await tester.tap(find.text('Paborito'));
          await settle(tester);
        } else if (screen == 'scanner') {
          await tester.tap(find.text('Presyo'));
          await settle(tester);
          await tester.tap(find.byKey(const Key('price-scan')));
          await settle(tester);
        }

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  });
}
