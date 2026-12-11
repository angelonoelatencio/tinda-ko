import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/scanner/data/barcode_camera.dart';
import 'package:tindako/features/scanner/presentation/scanner_providers.dart';

import '../support/fake_camera.dart';
import '../support/pump_app.dart';

Future<FakeCamera> openPriceScan(
  WidgetTester tester, {
  CameraFailure? failure,
  bool realStore = false,
}) async {
  final camera = FakeCamera(failure: failure);
  await pumpTindaKo(
    tester,
    overrides: [barcodeCameraFactoryProvider.overrideWithValue(() => camera)],
  );
  await tester.tap(find.text('Presyo'));
  await settle(tester);
  await tester.tap(find.byKey(const Key('price-scan')));
  await settle(tester);
  return camera;
}

Future<void> emit(WidgetTester tester, FakeCamera camera, String code) async {
  camera.emit(code);
  await tester.pump();
  await settle(tester);
}

void main() {
  testWidgets('a known code locks, ignores repeats, and opens the item', (
    tester,
  ) async {
    final camera = await openPriceScan(tester);
    expect(find.byKey(const Key('fake-preview')), findsOneWidget);
    expect(camera.starts, 1);

    await emit(tester, camera, 'DEMO-NOODLE-001');
    expect(find.text('Barcode: DEMO-NOODLE-001'), findsOneWidget);
    // Further frames are ignored while locked.
    await emit(tester, camera, 'SOMETHING-ELSE');
    expect(find.text('Barcode: DEMO-NOODLE-001'), findsOneWidget);

    await tester.tap(find.byKey(const Key('scan-use')));
    await settle(tester);
    expect(camera.disposed, isTrue);
    expect(find.text('Pancit Canton'), findsWidgets);
  });

  testWidgets('Scan again re-arms for a new code', (tester) async {
    final camera = await openPriceScan(tester);
    await emit(tester, camera, 'FIRST-1');
    await tester.tap(find.byKey(const Key('scan-again')));
    await settle(tester);
    expect(find.byKey(const Key('scan-found')), findsNothing);
    await emit(tester, camera, 'SECOND-2');
    expect(find.text('Barcode: SECOND-2'), findsOneWidget);
  });

  testWidgets('torch and app lifecycle release and restart the camera', (
    tester,
  ) async {
    final camera = await openPriceScan(tester);
    await tester.tap(find.byKey(const Key('scan-torch')));
    await tester.pump();
    expect(camera.torchToggles, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(camera.stops, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(camera.starts, 2);
  });

  testWidgets('unknown code offers a new product with the code prefilled', (
    tester,
  ) async {
    final camera = await openPriceScan(tester);
    // Leading zeros must survive.
    await emit(tester, camera, '0012345678905');
    await tester.tap(find.byKey(const Key('scan-use')));
    await settle(tester);

    expect(find.byKey(const Key('lookup-unknown')), findsOneWidget);
    await tester.tap(find.byKey(const Key('lookup-new')));
    await settle(tester);
    await scrollTo(
      tester,
      find.byKey(const Key('variant-0-barcode')),
      'product-form',
    );

    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('variant-0-barcode')),
        matching: find.byType(TextField),
      ),
    );
    expect(field.controller!.text, '0012345678905');
  });

  testWidgets('a deleted item\'s code cannot be sold', (tester) async {
    final camera = FakeCamera();
    final data = await pumpTindaKo(
      tester,
      overrides: [barcodeCameraFactoryProvider.overrideWithValue(() => camera)],
    );
    final repo = DriftProductRepository(data.db, data.identity);
    final match =
        await repo.findByBarcode('DEMO-NOODLE-001') as ActiveBarcodeMatch;
    final p = (await repo.getProduct(match.productId))!;
    await repo.deleteProduct(p.id, expectedVersion: p.version);

    await tester.tap(find.text('Presyo'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('price-scan')));
    await settle(tester);
    await emit(tester, camera, 'DEMO-NOODLE-001');
    await tester.tap(find.byKey(const Key('scan-use')));
    await settle(tester);
    expect(find.byKey(const Key('lookup-deleted')), findsOneWidget);
  });

  testWidgets('denied camera shows guidance and typing still works', (
    tester,
  ) async {
    await openPriceScan(tester, failure: CameraFailure.permissionDenied);
    expect(find.byKey(const Key('scan-failure')), findsOneWidget);
    expect(find.byKey(const Key('scan-torch')), findsNothing);

    await tester.tap(find.byKey(const Key('scan-type-manually')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('manual-barcode-field')),
      'DEMO-NOODLE-001',
    );
    await tester.tap(find.byKey(const Key('manual-barcode-ok')));
    await settle(tester);
    expect(find.text('Pancit Canton'), findsWidgets);
  });

  testWidgets('form scan fills the barcode and confirms a replacement', (
    tester,
  ) async {
    // Each scan screen gets a fresh camera, as in the app.
    final cameras = <FakeCamera>[];
    await pumpTindaKo(
      tester,
      overrides: [
        barcodeCameraFactoryProvider.overrideWithValue(() {
          final c = FakeCamera();
          cameras.add(c);
          return c;
        }),
      ],
    );
    await scrollTo(tester, find.text('Paninda'), 'home-list');
    await tester.tap(find.text('Paninda'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('add-product')));
    await settle(tester);

    Future<void> scanInto(String code) async {
      await scrollTo(
        tester,
        find.byKey(const Key('variant-0-scan')),
        'product-form',
      );
      await tester.tap(find.byKey(const Key('variant-0-scan')));
      await settle(tester);
      await emit(tester, cameras.last, code);
      await tester.tap(find.byKey(const Key('scan-use')));
      await settle(tester);
    }

    String barcodeText() => tester
        .widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('variant-0-barcode')),
            matching: find.byType(TextField),
          ),
        )
        .controller!
        .text;

    await scanInto('4800000000017');
    expect(barcodeText(), '4800000000017');

    await scanInto('4800000000024');
    expect(find.text('Palitan ang barcode?'), findsOneWidget);
    await tester.tap(find.text('Palitan'));
    await settle(tester);
    expect(barcodeText(), '4800000000024');
  });
}
