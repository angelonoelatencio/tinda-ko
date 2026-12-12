import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/features/scanner/domain/scan_feedback.dart';
import 'package:tindako/features/scanner/presentation/scanner_providers.dart';

import '../support/fake_camera.dart';
import '../support/fake_scan_feedback.dart';
import '../support/pump_app.dart';
import 'inventory_ui_test.dart' as inv;

// Day 3.1: the camera fills the screen at every scanner entry point; the
// controls and results are a bottom sheet over it.

Size screen(WidgetTester tester) =>
    tester.view.physicalSize / tester.view.devicePixelRatio;

/// The camera covers the whole screen and the sheet sits on its bottom
/// edge, at most [maxFraction] of the height.
void expectFullScreen(WidgetTester tester, {double maxFraction = 0.85}) {
  final size = screen(tester);
  final camera = tester.getRect(find.byKey(const Key('scan-camera-area')));
  expect(camera.topLeft, Offset.zero, reason: 'camera starts at the top');
  expect(camera.size, size, reason: 'camera fills the screen');
  final sheet = tester.getRect(find.byKey(const Key('scan-sheet')));
  expect(sheet.bottom, moreOrLessEquals(size.height));
  expect(sheet.height, lessThanOrEqualTo(size.height * maxFraction + 0.5));
  // The camera stays visible above the sheet.
  expect(sheet.top, greaterThan(kToolbarHeight));
}

Future<FakeCamera> pumpWithCamera(
  WidgetTester tester, {
  RecordingScanFeedback? feedback,
}) async {
  final camera = FakeCamera();
  await pumpTindaKo(
    tester,
    scanFeedback: feedback,
    overrides: [barcodeCameraFactoryProvider.overrideWithValue(() => camera)],
  );
  return camera;
}

Future<void> emit(WidgetTester tester, FakeCamera camera, String code) async {
  camera.emit(code);
  await tester.pump();
  await settle(tester);
}

void main() {
  testWidgets('dashboard: full-screen camera; idle sheet is small, result '
      'sheet overlays it with one beep', (tester) async {
    final feedback = RecordingScanFeedback();
    final camera = await pumpWithCamera(tester, feedback: feedback);
    await tester.tap(find.byKey(const Key('home-scan')));
    await settle(tester);
    expect(feedback.warmUps, 1, reason: 'sounds are readied on open');
    expectFullScreen(tester, maxFraction: 0.6);
    expect(find.byKey(const Key('scan-type-manually')), findsOneWidget);

    await emit(tester, camera, 'DEMO-NOODLE-001');
    await emit(tester, camera, 'DEMO-NOODLE-001');
    expectFullScreen(tester);
    expect(find.byKey(const Key('scan-result-name')), findsOneWidget);
    expect(feedback.tones, [ScanTone.found]);

    // Scan another: the next accepted code beeps again.
    await tester.tap(find.byKey(const Key('scan-again')));
    await settle(tester);
    await emit(tester, camera, 'UNKNOWN-31');
    expect(feedback.tones, [ScanTone.found, ScanTone.unknown]);
    expectFullScreen(tester);
  });

  testWidgets('price list picker: full-screen camera with the found sheet', (
    tester,
  ) async {
    final camera = await pumpWithCamera(tester);
    await tester.tap(find.text('Presyo'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('price-scan')));
    await settle(tester);
    expectFullScreen(tester, maxFraction: 0.6);
    await emit(tester, camera, 'DEMO-NOODLE-001');
    expect(find.byKey(const Key('scan-found')), findsOneWidget);
    expect(find.byKey(const Key('scan-use')), findsOneWidget);
    expectFullScreen(tester, maxFraction: 0.6);
  });

  testWidgets('product registration picker: full-screen camera', (
    tester,
  ) async {
    await pumpWithCamera(tester);
    await scrollTo(tester, find.text('Paninda'), 'home-list');
    await tester.tap(find.text('Paninda'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('add-product')));
    await settle(tester);
    await scrollTo(
      tester,
      find.byKey(const Key('variant-0-scan')),
      'product-form',
    );
    await tester.tap(find.byKey(const Key('variant-0-scan')));
    await settle(tester);
    expectFullScreen(tester, maxFraction: 0.6);
  });

  testWidgets('inventory stock-in at 320 dp and 200% text: the entry sheet '
      'scrolls, and nothing posts before Save and confirm', (tester) async {
    useNarrowPhone(tester);
    final app = await inv.openInventory(tester);
    final pool = await inv.noodlePool(app, opening: 4);
    await inv.goToInventory(tester);
    await inv.tapKey(tester, 'inv-stock-in-scan');
    expectFullScreen(tester, maxFraction: 0.6);

    await inv.emit(tester, app.camera, 'DEMO-NOODLE-001');
    expect(tester.takeException(), isNull);
    expectFullScreen(tester);
    expect(app.feedback.tones, [ScanTone.found]);
    final before = await inv.docCount(app.db);

    await inv.typeKey(tester, 'inv-qty', '6');
    await inv.typeKey(tester, 'inv-cost', '60');
    // The preview is reachable inside the sheet.
    expect(
      await inv.reveal(tester, find.byKey(const Key('inv-preview'))),
      findsOneWidget,
    );
    await inv.tapKey(tester, 'stock-scan-save');
    expect(find.text('Oo, i-save'), findsOneWidget, reason: 'confirm first');
    expect(await inv.docCount(app.db), before, reason: 'not posted yet');
    await inv.confirm(tester);
    expect(find.byKey(const Key('stock-scan-saved')), findsOneWidget);
    expect((await app.inv.getItem(pool.itemId))!.balance.quantity, 10);
    expect(tester.takeException(), isNull);
  });
}
