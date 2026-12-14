import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/inventory/data/inventory_repository.dart';
import 'package:tindako/features/inventory/domain/inventory_models.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_models.dart';
import 'package:tindako/features/scanner/data/barcode_camera.dart';
import 'package:tindako/features/scanner/domain/scan_feedback.dart';
import 'package:tindako/features/scanner/presentation/scanner_providers.dart';
import 'package:tindako/features/settings/domain/app_preferences.dart';

import '../support/fake_camera.dart';
import '../support/fake_scan_feedback.dart';
import '../support/pump_app.dart';

// Synthetic demo data only. Demo Pancit Canton has code DEMO-NOODLE-001.

const _lists = [
  'scan-panel',
  'pool-form',
  'stock-in-list',
  'inv-detail',
  'repack-list',
  'inventory-list',
  'history-list',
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
          maxScrolls: 60,
          scrollable: find
              .descendant(of: l.last, matching: find.byType(Scrollable))
              .first,
        );
        break search;
      } on StateError {
        continue;
      }
    }
  }
  await tester.ensureVisible(f.last);
  await tester.pumpAndSettle();
  return f.last;
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.tap(await reveal(tester, find.byKey(Key(key))));
  await settle(tester);
}

Future<void> typeKey(WidgetTester tester, String key, String text) async {
  await tester.enterText(await reveal(tester, find.byKey(Key(key))), text);
  await tester.pump();
}

Future<void> confirm(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Oo, i-save'));
  await settle(tester);
}

typedef InventoryTestApp = ({
  AppDatabase db,
  LocalIdentity identity,
  InventoryRepository inv,
  DriftProductRepository products,
  FakeCamera camera,
  RecordingScanFeedback feedback,
});

Future<InventoryTestApp> openInventory(
  WidgetTester tester, {
  DisplayMode? mode,
  AppLanguage? language,
  CameraFailure? failure,
}) async {
  final camera = FakeCamera(failure: failure);
  final feedback = RecordingScanFeedback();
  final app = await pumpTindaKo(
    tester,
    mode: mode,
    language: language,
    scanFeedback: feedback,
    overrides: [barcodeCameraFactoryProvider.overrideWithValue(() => camera)],
  );
  return (
    db: app.db,
    identity: app.identity,
    inv: InventoryRepository(app.db, app.identity),
    products: DriftProductRepository(app.db, app.identity),
    camera: camera,
    feedback: feedback,
  );
}

Future<void> goToInventory(WidgetTester tester) async {
  await scrollTo(tester, find.text(_inventoryLabel(tester)), 'home-list');
  await tester.tap(find.text(_inventoryLabel(tester)));
  await settle(tester);
}

String _inventoryLabel(WidgetTester tester) =>
    find.text('Inventory').evaluate().isNotEmpty ? 'Inventory' : 'Imbentaryo';

/// Pancit Canton's size, with a pool and an opening of [opening] pieces.
Future<({String productId, String variantId, String itemId})> noodlePool(
  InventoryTestApp app, {
  int? opening,
  int threshold = 0,
}) async {
  final match =
      await app.products.findByBarcode('DEMO-NOODLE-001') as ActiveBarcodeMatch;
  final itemId = await app.inv.post(
    (l) => l.createProductPool(
      productId: match.productId,
      sizes: [(variantId: match.variantId, perUnit: 1)],
      threshold: threshold,
    ),
  );
  if (opening != null) {
    await app.inv.post(
      (l) => l.postOpening(
        operationId: 'open-noodle',
        lines: [
          OpeningLine(
            itemId: itemId,
            quantity: opening,
            cost: EnteredCost.known(opening * 1000),
          ),
        ],
      ),
    );
  }
  return (
    productId: match.productId,
    variantId: match.variantId,
    itemId: itemId,
  );
}

Future<void> emit(WidgetTester tester, FakeCamera camera, String code) async {
  camera.emit(code);
  await tester.pump();
  await settle(tester);
}

Future<int> docCount(AppDatabase db) async =>
    (await db.select(db.inventoryDocuments).get()).length;

void main() {
  testWidgets('new stock item → opening stock → shown in stock', (
    tester,
  ) async {
    final app = await openInventory(tester);
    await goToInventory(tester);
    expect(find.byKey(const Key('inv-empty')), findsOneWidget);

    await tester.tap(find.byKey(const Key('inv-new')));
    await settle(tester);
    final match = await app.products.findByBarcode(
      'DEMO-NOODLE-001',
    ) as ActiveBarcodeMatch;
    await typeKey(tester, 'pool-search', 'canton');
    await tapKey(tester, 'pool-product-${match.productId}');
    await typeKey(tester, 'pool-threshold', '10');
    await tapKey(tester, 'inv-save');
    expect(find.byKey(const Key('pool-form')), findsNothing);
    expect(find.text('Hindi pa nabibilang'), findsWidgets);

    final item = (await app.inv.items()).single;
    await tester.tap(find.byKey(Key('inv-menu-${item.id}')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('inv-action-opening')));
    await settle(tester);
    await typeKey(tester, 'inv-qty', '24');
    await typeKey(tester, 'inv-cost', '240');
    expect(find.text('Bagong stock: 24 piraso'), findsOneWidget);
    await tapKey(tester, 'inv-save');
    await confirm(tester);

    expect(find.text('24 piraso'), findsOneWidget);
    expect(find.text('May stock'), findsWidgets);
    final after = (await app.inv.getItem(item.id))!;
    expect((after.balance.quantity, after.balance.value), (24, 24000));
  });

  testWidgets('stock in by scan: one beep, nothing posts until Save, then '
      'Scan Another Product', (tester) async {
    final app = await openInventory(tester);
    final pool = await noodlePool(app, opening: 10);
    await goToInventory(tester);
    await tester.tap(find.byKey(const Key('inv-stock-in-scan')));
    await settle(tester);
    final before = await docCount(app.db);

    await emit(tester, app.camera, 'DEMO-NOODLE-001');
    await emit(tester, app.camera, 'DEMO-NOODLE-001');
    expect(app.feedback.tones, [ScanTone.found]);
    expect(find.byKey(const Key('stock-scan-entry')), findsOneWidget);
    expect(await docCount(app.db), before, reason: 'a scan never posts');

    await typeKey(tester, 'inv-qty', '12');
    await typeKey(tester, 'inv-cost', '150');
    expect(find.text('Bagong stock: 22 piraso'), findsOneWidget);
    await tapKey(tester, 'stock-scan-save');
    await confirm(tester);

    expect(find.byKey(const Key('stock-scan-saved')), findsOneWidget);
    final item = (await app.inv.getItem(pool.itemId))!;
    expect((item.balance.quantity, item.balance.value), (22, 25000));
    expect(await docCount(app.db), before + 1);

    await tapKey(tester, 'scan-another');
    expect(find.byKey(const Key('stock-scan-saved')), findsNothing);
    await tester.tap(find.byType(CloseButton));
    await settle(tester);
    expect(find.byKey(const Key('inventory-list')), findsOneWidget);
  });

  testWidgets(
    'unknown code: two beeps, register, set up stock, start at zero',
    (tester) async {
      final app = await openInventory(tester);
      await goToInventory(tester);
      await tester.tap(find.byKey(const Key('inv-stock-in-scan')));
      await settle(tester);
      await emit(tester, app.camera, '4800000777771');
      expect(app.feedback.tones, [ScanTone.unknown]);
      expect(find.byKey(const Key('stock-scan-unknown')), findsOneWidget);

      await tapKey(tester, 'scan-register');
      await typeKey(tester, 'field-name', 'Sabon Panlaba');
      // The product code is assigned automatically; there is no field.
      expect(find.byKey(const Key('field-sku')), findsNothing);
      await typeKey(tester, 'variant-0-label', '1 bar');
      await typeKey(tester, 'variant-0-qty', '1');
      await typeKey(tester, 'variant-0-price', '25');
      await tapKey(tester, 'form-save');
      expect(find.byKey(const Key('stock-scan-no-pool')), findsOneWidget);

      await tapKey(tester, 'stock-scan-setup');
      await tapKey(tester, 'inv-save');
      expect(find.byKey(const Key('stock-scan-entry')), findsOneWidget);

      await typeKey(tester, 'inv-qty', '6');
      await tapKey(tester, 'inv-cost-unknown');
      await tapKey(tester, 'stock-scan-save');
      expect(
        find.byKey(const Key('inv-error')),
        findsOneWidget,
        reason: 'needs an opening or "shelf was empty"',
      );
      await tapKey(tester, 'stock-in-start-zero');
      await tapKey(tester, 'stock-scan-save');
      await confirm(tester);
      expect(find.byKey(const Key('stock-scan-saved')), findsOneWidget);

      final item = (await app.inv.items()).single;
      expect(item.balance.quantity, 6);
      expect(item.balance.unknown, 6, reason: 'unknown cost stays visible');
      final docs = await app.db.select(app.db.inventoryDocuments).get();
      expect(docs.map((d) => d.docType).toSet(), {'opening', 'receipt'});
    },
  );

  testWidgets('untracked and deleted codes are explained, not stocked', (
    tester,
  ) async {
    final app = await openInventory(tester);
    await app.products.createProduct(
      const ProductInput(
        name: 'Plastic bag',
        sku: 'BAG-1',
        baseUnit: BaseUnit.piece,
        kind: SellableKind.charge,
        chargeClass: ChargeClass.packaging,
        variants: [
          VariantInput(
            label: 'Small',
            baseQuantity: 1,
            sellingPriceCentavos: 100,
            barcode: 'BAG-CODE-1',
            pricing: ServicePricingConfig(mode: ServicePricingMode.fixed),
          ),
        ],
      ),
    );
    final gone = await app.products.createProduct(
      const ProductInput(
        name: 'Old item',
        sku: 'OLD-1',
        baseUnit: BaseUnit.piece,
        variants: [
          VariantInput(
            label: '1',
            baseQuantity: 1,
            sellingPriceCentavos: 100,
            barcode: 'OLD-CODE-1',
          ),
        ],
      ),
    );
    final d = (await app.products.getProduct(gone))!;
    await app.products.deleteProduct(gone, expectedVersion: d.version);
    await goToInventory(tester);
    await tester.tap(find.byKey(const Key('inv-stock-in-scan')));
    await settle(tester);

    await emit(tester, app.camera, 'BAG-CODE-1');
    expect(find.byKey(const Key('stock-scan-untracked')), findsOneWidget);
    expect(find.byKey(const Key('stock-scan-save')), findsNothing);
    await tapKey(tester, 'scan-again');
    await emit(tester, app.camera, 'OLD-CODE-1');
    expect(find.byKey(const Key('stock-scan-deleted')), findsOneWidget);
    expect(app.feedback.tones, [ScanTone.unknown, ScanTone.unknown]);
    expect(await docCount(app.db), 0);
  });

  testWidgets('camera denied: typed barcode gives the same stock-in panel', (
    tester,
  ) async {
    final app = await openInventory(
      tester,
      failure: CameraFailure.permissionDenied,
    );
    await noodlePool(app, opening: 1);
    await goToInventory(tester);
    await tester.tap(find.byKey(const Key('inv-stock-in-scan')));
    await settle(tester);
    await tapKey(tester, 'scan-type-manually');
    await tester.enterText(
      find.byKey(const Key('manual-barcode-field')),
      'DEMO-NOODLE-001',
    );
    await tester.tap(find.byKey(const Key('manual-barcode-ok')));
    await settle(tester);
    expect(find.byKey(const Key('stock-scan-entry')), findsOneWidget);
    expect(app.feedback.tones, [ScanTone.found]);
  });

  testWidgets('count, adjust and history with undo', (tester) async {
    final app = await openInventory(tester, mode: DisplayMode.owner);
    final pool = await noodlePool(app, opening: 10);
    await goToInventory(tester);

    await tester.tap(find.byKey(Key('inv-menu-${pool.itemId}')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('inv-action-count')));
    await settle(tester);
    await typeKey(tester, 'inv-qty', '8');
    expect(find.text('Diperensya: −2 piraso'), findsOneWidget);
    await tapKey(tester, 'inv-save');
    await confirm(tester);
    expect((await app.inv.getItem(pool.itemId))!.balance.quantity, 8);

    await tester.tap(find.byKey(Key('inv-menu-${pool.itemId}')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('inv-action-adjust')));
    await settle(tester);
    await tapKey(tester, 'reason-expiry');
    await typeKey(tester, 'inv-qty', '20');
    await tapKey(tester, 'inv-save');
    await confirm(tester);
    expect(
      find.byKey(const Key('inv-error')),
      findsOneWidget,
      reason: 'stock never goes below zero',
    );
    await typeKey(tester, 'inv-qty', '3');
    await tapKey(tester, 'inv-save');
    await tester.tap(find.widgetWithText(FilledButton, 'Oo, i-save'));
    await settle(tester);
    expect((await app.inv.getItem(pool.itemId))!.balance.quantity, 5);

    await tester.tap(find.byKey(const Key('inv-history')));
    await settle(tester);
    expect(find.byKey(const Key('history-list')), findsOneWidget);
    expect(find.textContaining('Lampas sa Petsa'), findsOneWidget);
    // Undo the expiry (the latest movement).
    await tester.tap(find.byTooltip('Mga aksyon sa galaw').first);
    await settle(tester);
    await tester.tap(find.text('Bawiin').last);
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Bawiin'));
    await settle(tester);
    expect((await app.inv.getItem(pool.itemId))!.balance.quantity, 8);
    expect(await app.inv.reconcile(), isEmpty);
  });

  testWidgets('low stock: filter, home tile status and owner valuation', (
    tester,
  ) async {
    final app = await openInventory(tester, mode: DisplayMode.owner);
    await noodlePool(app, opening: 3, threshold: 5);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('1 mababa o ubos'), 'home-list');
    expect(find.text('1 mababa o ubos'), findsOneWidget);
    await goToInventory(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('inv-status-out')),
      120,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('inv-status-filter')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.byKey(const Key('inv-status-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('inv-status-out')));
    await settle(tester);
    expect(find.byKey(const Key('inv-empty')), findsOneWidget);
    await tester.tap(find.byKey(const Key('inv-low')));
    await settle(tester);
    expect(find.text('3 piraso'), findsOneWidget);

    await tester.tap(find.byKey(const Key('inv-valuation')));
    await settle(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('valuation-total'))).data,
      '₱30.00',
    );
  });

  testWidgets('simple mode hides valuation and cost correction', (
    tester,
  ) async {
    final app = await openInventory(tester, mode: DisplayMode.simple);
    final pool = await noodlePool(app, opening: 3);
    await goToInventory(tester);
    expect(find.byKey(const Key('inv-valuation')), findsNothing);
    await tester.tap(find.byKey(Key('inv-menu-${pool.itemId}')));
    await settle(tester);
    expect(find.byKey(const Key('inv-action-costCorrection')), findsNothing);
  });

  testWidgets('multi-line stock in keeps lines and asks before discarding', (
    tester,
  ) async {
    final app = await openInventory(tester);
    final pool = await noodlePool(app, opening: 2);
    await goToInventory(tester);
    await tester.tap(find.byKey(const Key('inv-stock-in-list')));
    await settle(tester);
    await tapKey(tester, 'stock-in-add');
    await tester.tap(find.byKey(Key('pick-${pool.itemId}')));
    await settle(tester);
    // Scanning adds a second line for the same item.
    await tapKey(tester, 'stock-in-scan');
    await emit(tester, app.camera, 'DEMO-NOODLE-001');
    await tester.tap(find.byKey(const Key('scan-use')));
    await settle(tester);
    expect(
      await reveal(tester, find.byKey(const Key('stock-in-line-1'))),
      findsOneWidget,
    );

    await typeKey(tester, 'stock-in-qty-0', '5');
    await typeKey(tester, 'stock-in-qty-1', '5');
    await typeKey(tester, 'stock-in-cost-0', '50');
    await typeKey(tester, 'stock-in-cost-1', '50');
    // Closing with lines asks first; keep editing.
    await tester.tap(find.byTooltip('Isara').last);
    await settle(tester);
    expect(find.text('Itapon ang listahang ito?'), findsOneWidget);
    await tester.tap(find.text('Ituloy'));
    await settle(tester);

    await tapKey(tester, 'stock-in-save');
    await confirm(tester);
    final item = (await app.inv.getItem(pool.itemId))!;
    expect((item.balance.quantity, item.balance.value), (12, 12000));
  });

  testWidgets('English labels', (tester) async {
    await openInventory(tester, language: AppLanguage.english);
    await goToInventory(tester);
    expect(find.text('Stock In by Scan'), findsOneWidget);
    expect(find.text('Low stock'), findsWidgets);
  });

  testWidgets(
    'narrow phone at 200% text: inventory and forms do not overflow',
    (tester) async {
      useNarrowPhone(tester);
      final app = await openInventory(tester);
      final pool = await noodlePool(app, opening: 4);
      await goToInventory(tester);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'inv-menu-${pool.itemId}');
      // The 3-dot menu scrolls at 200% text.
      await tester.ensureVisible(find.byKey(const Key('inv-action-adjust')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('inv-action-adjust')));
      await settle(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Isara').last);
      await settle(tester);
      await tapKey(tester, 'inv-stock-in-list');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('inventory screen meets tap-target and label guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await openInventory(tester);
    await noodlePool(app, opening: 4);
    await goToInventory(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
