import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/scanner/data/barcode_camera.dart';
import 'package:tindako/features/scanner/domain/scan_feedback.dart';
import 'package:tindako/features/scanner/presentation/scanner_providers.dart';
import 'package:tindako/features/settings/data/settings_repository.dart';
import 'package:tindako/features/settings/domain/app_preferences.dart';

import '../support/fake_camera.dart';
import '../support/fake_scan_feedback.dart';
import '../support/pump_app.dart';

// Synthetic demo data only. Demo Pancit Canton has code DEMO-NOODLE-001.

const _lists = [
  'product-form',
  'link-list',
  'scan-panel',
  'settings-list',
  'home-list',
];

Future<Finder> reveal(WidgetTester tester, Finder f) async {
  search:
  for (final key in _lists) {
    if (f.evaluate().isNotEmpty) break;
    final l = find.byKey(Key(key));
    if (l.evaluate().isEmpty) continue;
    for (final delta in const [200.0, -200.0]) {
      try {
        await tester.scrollUntilVisible(
          f,
          delta,
          maxScrolls: 40,
          scrollable: find
              .descendant(of: l, matching: find.byType(Scrollable))
              .first,
        );
        break search;
      } on StateError {
        continue;
      }
    }
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  return f;
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.tap(await reveal(tester, find.byKey(Key(key))));
  await settle(tester);
}

Future<void> typeKey(WidgetTester tester, String key, String text) async {
  await tester.enterText(await reveal(tester, find.byKey(Key(key))), text);
  await tester.pump();
}

Future<
  ({
    FakeCamera camera,
    RecordingScanFeedback feedback,
    DriftProductRepository repo,
    SettingsRepository settings,
  })
>
openDashboardScan(WidgetTester tester, {CameraFailure? failure}) async {
  final camera = FakeCamera(failure: failure);
  final feedback = RecordingScanFeedback();
  final app = await pumpTindaKo(
    tester,
    scanFeedback: feedback,
    overrides: [barcodeCameraFactoryProvider.overrideWithValue(() => camera)],
  );
  await tester.tap(find.byKey(const Key('home-scan')));
  await settle(tester);
  return (
    camera: camera,
    feedback: feedback,
    repo: DriftProductRepository(app.db, app.identity),
    settings: SettingsRepository(app.db, app.identity.storeId),
  );
}

Future<void> emit(WidgetTester tester, FakeCamera camera, String code) async {
  camera.emit(code);
  await tester.pump();
  await settle(tester);
}

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  testWidgets(
    'the scan button is the first, largest control on the dashboard',
    (tester) async {
      await pumpTindaKo(tester);
      final button = find.byKey(const Key('home-scan'));
      expect(button, findsOneWidget);
      expect(find.text('I-scan ang Barcode'), findsOneWidget);
      final top = tester.getTopLeft(button).dy;
      for (final other in ['Presyo', 'Paninda', 'Paborito']) {
        expect(tester.getTopLeft(find.text(other)).dy, greaterThan(top));
      }
      expect(tester.getSize(button).height, greaterThanOrEqualTo(96));
    },
  );

  testWidgets('English label is "Scan Barcode"', (tester) async {
    await pumpTindaKo(tester, language: AppLanguage.english);
    expect(find.text('Scan Barcode'), findsOneWidget);
  });

  testWidgets('opens the scanner directly; closing returns to the dashboard', (
    tester,
  ) async {
    final s = await openDashboardScan(tester);
    expect(find.byKey(const Key('fake-preview')), findsOneWidget);
    expect(find.byKey(const Key('home-list')), findsNothing);

    // After a result too, Tapos na goes straight back home.
    await emit(tester, s.camera, 'DEMO-NOODLE-001');
    await tapKey(tester, 'scan-done');
    expect(find.byKey(const Key('home-list')), findsOneWidget);
    expect(s.camera.disposed, isTrue);

    // The app bar close button does the same.
    await tester.tap(find.byKey(const Key('home-scan')));
    await settle(tester);
    await tester.tap(find.byType(CloseButton));
    await settle(tester);
    expect(find.byKey(const Key('home-list')), findsOneWidget);
  });

  testWidgets('known code: one beep, name and selling price; repeats ignored', (
    tester,
  ) async {
    final s = await openDashboardScan(tester);
    await emit(tester, s.camera, 'DEMO-NOODLE-001');
    await emit(tester, s.camera, 'DEMO-NOODLE-001');
    await emit(tester, s.camera, 'OTHER-CODE');

    expect(s.feedback.tones, [ScanTone.found]);
    expect(textOf(tester, 'scan-result-name'), 'Pancit Canton');
    expect(textOf(tester, 'scan-result-price'), '₱15.00');

    await tapKey(tester, 'scan-details');
    expect(find.byKey(const Key('product-detail-list')), findsOneWidget);
    await tester.tap(find.byTooltip('Isara').last);
    await settle(tester);

    await tapKey(tester, 'scan-again');
    expect(find.byKey(const Key('scan-result-name')), findsNothing);
    await emit(tester, s.camera, 'UNKNOWN-1');
    expect(s.feedback.tones, [ScanTone.found, ScanTone.unknown]);
  });

  testWidgets('unknown code: double beep, register with the code prefilled, '
      'then Scan Another Product', (tester) async {
    final s = await openDashboardScan(tester);
    await emit(tester, s.camera, '0048000999991');
    expect(s.feedback.tones, [ScanTone.unknown]);
    expect(find.byKey(const Key('scan-unknown')), findsOneWidget);
    expect(find.byKey(const Key('scan-link')), findsOneWidget);
    expect(find.byKey(const Key('scan-again')), findsOneWidget);

    await tapKey(tester, 'scan-register');
    expect(
      find.descendant(
        of: await reveal(tester, find.byKey(const Key('variant-0-barcode'))),
        matching: find.text('0048000999991'),
      ),
      findsOneWidget,
    );
    await typeKey(tester, 'field-name', 'Kape 3in1');
    // The product code is assigned automatically; there is no field.
    expect(find.byKey(const Key('field-sku')), findsNothing);
    await typeKey(tester, 'variant-0-label', '1 sachet');
    await typeKey(tester, 'variant-0-qty', '1');
    await typeKey(tester, 'variant-0-price', '8');
    await tapKey(tester, 'form-save');

    expect(find.byKey(const Key('product-form')), findsNothing);
    expect(find.byKey(const Key('scan-saved')), findsOneWidget);
    expect(textOf(tester, 'scan-result-name'), 'Kape 3in1');
    expect(textOf(tester, 'scan-result-price'), '₱8.00');
    final match = await s.repo.findByBarcode('0048000999991');
    expect(match, isA<ActiveBarcodeMatch>());

    await tapKey(tester, 'scan-another');
    expect(find.byKey(const Key('scan-saved')), findsNothing);
    await emit(tester, s.camera, 'DEMO-NOODLE-001');
    expect(textOf(tester, 'scan-result-name'), 'Pancit Canton');
  });

  testWidgets('unknown code can be linked to an existing size', (tester) async {
    final s = await openDashboardScan(tester);
    await emit(tester, s.camera, '4800000123457');
    await tapKey(tester, 'scan-link');
    expect(find.byKey(const Key('link-list')), findsOneWidget);

    await typeKey(tester, 'link-search', 'rice');
    await settle(tester);
    final row = find.descendant(
      of: find.byKey(const Key('link-list')),
      matching: find.byType(ListTile),
    );
    expect(row, findsWidgets);
    await tester.tap(row.first);
    await settle(tester);
    await tester.tap(find.text('Iugnay').last);
    await settle(tester);

    expect(find.byKey(const Key('link-list')), findsNothing);
    expect(find.byKey(const Key('scan-saved')), findsOneWidget);
    expect(textOf(tester, 'scan-result-name'), 'Rice');
    expect(find.byKey(const Key('scan-another')), findsOneWidget);
    expect(
      await s.repo.findByBarcode('4800000123457'),
      isA<ActiveBarcodeMatch>(),
    );
  });

  testWidgets('a deleted item\'s code: double beep and cannot be registered', (
    tester,
  ) async {
    final s = await openDashboardScan(tester);
    final match =
        await s.repo.findByBarcode('DEMO-NOODLE-001') as ActiveBarcodeMatch;
    final p = await s.repo.getProduct(match.productId);
    await s.repo.deleteProduct(p!.id, expectedVersion: p.version);

    await emit(tester, s.camera, 'DEMO-NOODLE-001');
    expect(s.feedback.tones, [ScanTone.unknown]);
    expect(find.byKey(const Key('scan-deleted')), findsOneWidget);
    expect(find.byKey(const Key('scan-register')), findsNothing);
  });

  testWidgets('camera denied: type the code and get the same result', (
    tester,
  ) async {
    final s = await openDashboardScan(
      tester,
      failure: CameraFailure.permissionDenied,
    );
    expect(find.byKey(const Key('scan-failure')), findsOneWidget);
    await tapKey(tester, 'scan-type-manually');
    await tester.enterText(
      find.byKey(const Key('manual-barcode-field')),
      'DEMO-NOODLE-001',
    );
    await tester.tap(find.byKey(const Key('manual-barcode-ok')));
    await settle(tester);
    expect(textOf(tester, 'scan-result-price'), '₱15.00');
    expect(s.feedback.tones, [ScanTone.found]);

    await tapKey(tester, 'scan-again');
    expect(find.byKey(const Key('scan-type-manually')), findsOneWidget);
  });

  testWidgets('sound, volume and vibration settings reach the feedback', (
    tester,
  ) async {
    final feedback = RecordingScanFeedback();
    final camera = FakeCamera();
    final app = await pumpTindaKo(
      tester,
      scanFeedback: feedback,
      overrides: [barcodeCameraFactoryProvider.overrideWithValue(() => camera)],
    );
    await tester.tap(find.byKey(const Key('home-settings')));
    await settle(tester);
    await tapKey(tester, 'settings-scan-sound');
    await tapKey(tester, 'settings-scan-vibration');

    final settings = await SettingsRepository(
      app.db,
      app.identity.storeId,
    ).load();
    expect(settings.scanSound, isFalse);
    expect(settings.scanVibration, isFalse);

    // Volume needs the sound on.
    await tapKey(tester, 'settings-scan-sound');
    final slider = await reveal(
      tester,
      find.byKey(const Key('settings-scan-volume')),
    );
    await tester.tapAt(tester.getTopLeft(slider) + const Offset(24, 24));
    await settle(tester);
    final low = await SettingsRepository(app.db, app.identity.storeId).load();
    expect(low.scanVolume, lessThan(80));

    // Separate test buttons (TK-SCAN-001), no duplicate gate, current
    // settings.
    await tapKey(tester, 'settings-scan-test-found');
    await tapKey(tester, 'settings-scan-test-found');
    await tapKey(tester, 'settings-scan-test-unknown');
    expect(
      [for (final p in feedback.previewed) p.$1],
      [ScanTone.found, ScanTone.found, ScanTone.unknown],
    );
    expect(feedback.played, isEmpty, reason: 'tests bypass the scan gate');
    final played = feedback.previewed.first.$2;
    expect(played.sound, isTrue);
    expect(played.vibration, isFalse);
    expect(played.volume, low.scanVolume);
  });

  testWidgets('320 dp and 200% text: dashboard and scan results fit', (
    tester,
  ) async {
    useNarrowPhone(tester);
    final s = await openDashboardScan(tester);
    expect(tester.takeException(), isNull);
    await emit(tester, s.camera, 'UNKNOWN-NARROW');
    expect(tester.takeException(), isNull);
    await reveal(tester, find.byKey(const Key('scan-done')));
    await tapKey(tester, 'scan-done');
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('home-scan')), findsOneWidget);
  });
}
