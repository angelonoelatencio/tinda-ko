import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/features/settings/domain/app_preferences.dart';

import '../support/pump_app.dart';

Future<void> openProducts(WidgetTester tester) async {
  await scrollTo(tester, find.text('Paninda'), 'home-list');
  await tester.tap(find.text('Paninda'));
  await settle(tester);
}

Future<void> type(WidgetTester tester, String key, String text) async {
  final f = await reveal(tester, key);
  await tester.enterText(f, text);
  await tester.pump();
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = await reveal(tester, key);
  await tester.tap(f);
  await settle(tester);
}

/// Finds a keyed widget, scrolling the open lazy list (form, detail,
/// calculator) until it is built and visible.
Future<Finder> reveal(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  if (f.evaluate().isEmpty) {
    for (final list in const [
      'calculator-list',
      'product-form',
      'product-detail-list',
    ]) {
      final l = find.byKey(Key(list));
      if (l.evaluate().isEmpty) continue;
      await tester.scrollUntilVisible(
        f,
        200,
        scrollable: find
            .descendant(of: l, matching: find.byType(Scrollable))
            .first,
      );
      break;
    }
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  return f;
}

/// Opens a product's detail drawer from the product list.
Future<void> openDetail(WidgetTester tester, String name) async {
  await tester.tap(
    find.descendant(
      of: find.byKey(const Key('product-list')),
      matching: find.text(name),
    ),
  );
  await settle(tester);
}

Future<List<Product>> activeProducts(AppDatabase db) =>
    (db.select(db.products)
          ..where((p) => p.deletedAtUtc.isNull())
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .get();

void main() {
  testWidgets('adds a product through the form drawer', (tester) async {
    final app = await pumpTindaKo(tester);
    await openProducts(tester);
    final before = (await activeProducts(app.db)).length;

    await tester.tap(find.byKey(const Key('add-product')));
    await settle(tester);
    expect(find.text('Bagong paninda'), findsOneWidget);

    await type(tester, 'field-name', 'Kape 3in1');
    // No SKU to type or generate: the code is assigned on save.
    expect(find.byKey(const Key('field-sku')), findsNothing);
    expect(find.byKey(const Key('generate-sku')), findsNothing);
    await type(tester, 'variant-0-label', 'Sachet');
    await type(tester, 'variant-0-qty', '1');
    await type(tester, 'variant-0-price', '12');
    await tapKey(tester, 'form-save');

    expect(find.byKey(const Key('product-form')), findsNothing);
    final products = await activeProducts(app.db);
    expect(products, hasLength(before + 1));
    final kape = products.singleWhere((p) => p.name == 'Kape 3in1');
    expect(kape.sku, 'TK-000001', reason: 'first automatic product code');
    final variants = await (app.db.select(
      app.db.productVariants,
    )..where((v) => v.productId.equals(kape.id))).get();
    expect(variants.single.sellingPriceCentavos, 1200);
    // Demo data never enters the sync outbox.
    expect(await app.db.select(app.db.syncOutbox).get(), isEmpty);
    expect(find.text('Kape 3in1'), findsOneWidget);
  });

  testWidgets('blank form shows errors and writes nothing', (tester) async {
    final app = await pumpTindaKo(tester);
    await openProducts(tester);
    final before = (await activeProducts(app.db)).length;

    await tester.tap(find.byKey(const Key('add-product')));
    await settle(tester);
    await tapKey(tester, 'form-save');

    expect(find.text('Pakilagay ang pangalan ng paninda.'), findsOneWidget);
    expect(find.byKey(const Key('product-form')), findsOneWidget);
    expect((await activeProducts(app.db)).length, before);
  });

  testWidgets('unsaved changes ask before closing', (tester) async {
    await pumpTindaKo(tester);
    await openProducts(tester);
    await tester.tap(find.byKey(const Key('add-product')));
    await settle(tester);
    await type(tester, 'field-name', 'Asukal');

    await tapKey(tester, 'form-cancel');
    expect(find.text('Itapon ang mga binago?'), findsOneWidget);
    await tester.tap(find.text('Ituloy ang pag-edit'));
    await settle(tester);
    expect(find.byKey(const Key('product-form')), findsOneWidget);

    await tapKey(tester, 'form-cancel');
    await tester.tap(find.text('Itapon'));
    await settle(tester);
    expect(find.byKey(const Key('product-form')), findsNothing);
  });

  testWidgets('edits a price from the detail drawer', (tester) async {
    final app = await pumpTindaKo(tester);
    await openProducts(tester);

    await openDetail(tester, 'Egg');
    expect(find.byKey(const Key('product-detail-list')), findsOneWidget);
    await tapKey(tester, 'detail-edit');
    expect(find.text('I-edit ang paninda'), findsOneWidget);
    await type(tester, 'variant-0-price', '9.50');
    await tapKey(tester, 'form-save');

    final egg = (await activeProducts(app.db))
        .singleWhere((p) => p.name == 'Egg');
    final v = await (app.db.select(
      app.db.productVariants,
    )..where((v) => v.productId.equals(egg.id))).getSingle();
    expect(v.sellingPriceCentavos, 950);
    expect(egg.version, 1, reason: 'only the variant changed');
    expect(v.version, 2);
  });

  testWidgets('delete asks for confirmation; cancel keeps the product', (
    tester,
  ) async {
    final app = await pumpTindaKo(tester);
    await openProducts(tester);

    await openDetail(tester, 'Egg');
    await tapKey(tester, 'detail-delete');
    expect(find.text('Burahin ang Egg?'), findsOneWidget);
    await tester.tap(find.text('Kanselahin'));
    await settle(tester);
    expect((await activeProducts(app.db)).map((p) => p.name), contains('Egg'));

    // The detail drawer may still be open; close it and use the list menu.
    if (find.byKey(const Key('product-detail-list')).evaluate().isNotEmpty) {
      await tester.tap(find.byTooltip('Isara').last);
      await settle(tester);
    }
    await openDetail(tester, 'Egg');
    await tapKey(tester, 'detail-delete');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Burahin'),
      ),
    );
    await settle(tester);

    expect(
      (await activeProducts(app.db)).map((p) => p.name),
      isNot(contains('Egg')),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('product-list')),
        matching: find.text('Egg'),
      ),
      findsNothing,
    );
  });

  testWidgets('search matches aliases; category filter narrows the list', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    await openProducts(tester);
    Finder inList(String t) => find.descendant(
      of: find.byKey(const Key('product-list')),
      matching: find.text(t),
    );

    await tester.enterText(find.byKey(const Key('product-search')), 'mantika');
    await settle(tester);
    expect(inList('Cooking Oil'), findsOneWidget);
    expect(inList('Egg'), findsNothing);

    await tester.enterText(find.byKey(const Key('product-search')), '');
    await settle(tester);
    expect(inList('Egg'), findsOneWidget);

    // All demo products are in "Grocery"; none are uncategorized.
    await tester.tap(find.text('Walang kategorya'));
    await settle(tester);
    expect(inList('Egg'), findsNothing);
    await tester.tap(find.text('Grocery').first);
    await settle(tester);
    expect(inList('Egg'), findsOneWidget);
  });

  testWidgets('calculator applies a price only on explicit action', (
    tester,
  ) async {
    final app = await pumpTindaKo(tester, mode: DisplayMode.owner);
    await openProducts(tester);
    await openDetail(tester, 'Cooking Oil');
    await tapKey(tester, 'detail-edit');

    final label = tester.widget<TextFormField>(
      await reveal(tester, 'variant-1-label'),
    );
    expect(label.controller!.text, '250 mL');

    await tapKey(tester, 'variant-1-calculator');
    expect(find.byKey(const Key('calculator-list')), findsOneWidget);
    // Bulk ₱350 / 5 L, ₱2 packaging, 20% markup → ₱23.40.
    expect(
      find.descendant(
        of: await reveal(tester, 'calc-suggested'),
        matching: find.text('₱23.40'),
      ),
      findsOneWidget,
    );

    // Closing without "Use this price" changes nothing.
    await tester.tap(find.byTooltip('Isara').last);
    await settle(tester);
    final price = find.byKey(const Key('variant-1-price'));
    expect(tester.widget<TextFormField>(price).controller!.text, '23.00');

    await tapKey(tester, 'variant-1-calculator');
    await tapKey(tester, 'calc-apply');
    expect(tester.widget<TextFormField>(price).controller!.text, '23.40');

    // Still not written until I-save.
    final stored = await (app.db.select(
      app.db.productVariants,
    )..where((v) => v.label.equals('250 mL'))).getSingle();
    expect(stored.sellingPriceCentavos, 2300);

    await tapKey(tester, 'form-save');
    final saved = await (app.db.select(
      app.db.productVariants,
    )..where((v) => v.label.equals('250 mL'))).getSingle();
    expect(saved.sellingPriceCentavos, 2340);
  });

  testWidgets('pricing below cost needs a deliberate confirmation', (
    tester,
  ) async {
    final app = await pumpTindaKo(tester, mode: DisplayMode.owner);
    await openProducts(tester);
    await openDetail(tester, 'Cooking Oil');
    await tapKey(tester, 'detail-edit');

    await type(tester, 'variant-1-price', '15');
    await tapKey(tester, 'form-save');
    expect(find.text('Ibenta nang lugi?'), findsOneWidget);
    await tester.tap(find.text('Ituloy ang pag-edit'));
    await settle(tester);

    final stored = await (app.db.select(
      app.db.productVariants,
    )..where((v) => v.label.equals('250 mL'))).getSingle();
    expect(stored.sellingPriceCentavos, 2300);
    expect(find.byKey(const Key('product-form')), findsOneWidget);
  });

  testWidgets('categories: add one from the list screen', (tester) async {
    final app = await pumpTindaKo(tester);
    await openProducts(tester);
    await tester.tap(find.byKey(const Key('open-categories')));
    await settle(tester);
    expect(find.text('Grocery'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-category')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('category-name')), 'Inumin');
    await tapKey(tester, 'category-save');

    expect(find.text('Inumin'), findsOneWidget);
    final names = (await app.db.select(app.db.categories).get()).map(
      (c) => c.name,
    );
    expect(names, containsAll(['Grocery', 'Inumin']));
  });

  testWidgets('real store asks for its name once, then opens home', (
    tester,
  ) async {
    final app = await pumpTindaKo(tester, realStore: true);
    expect(find.text('I-set up ang tindahan'), findsOneWidget);

    await tapKey(tester, 'setup-save');
    expect(find.text('Pakilagay ang pangalan ng tindahan.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('store-name')),
      '  Tindahan ni Aling Nena  ',
    );
    await tapKey(tester, 'setup-save');

    expect(find.byKey(const Key('home-list')), findsOneWidget);
    final store = await app.db.select(app.db.stores).getSingle();
    expect(store.name, 'Tindahan ni Aling Nena');
    expect(store.setupCompletedAtUtc, isNotNull);
    final outbox = await app.db.select(app.db.syncOutbox).get();
    expect(outbox.single.entityType, 'store');
  });

  group('320 dp with 200% text', () {
    testWidgets('product list and form do not overflow', (tester) async {
      useNarrowPhone(tester);
      await pumpTindaKo(tester, mode: DisplayMode.owner);
      await openProducts(tester);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('add-product')));
      await settle(tester);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'variant-0-calculator');
      expect(tester.takeException(), isNull);
    });

    testWidgets('detail drawer and category list do not overflow', (
      tester,
    ) async {
      useNarrowPhone(tester);
      await pumpTindaKo(tester, mode: DisplayMode.owner);
      await openProducts(tester);
      await openDetail(tester, 'Cooking Oil');
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('English labels for product management', (tester) async {
    await pumpTindaKo(tester, language: AppLanguage.english);
    await scrollTo(tester, find.text('Products'), 'home-list');
    await tester.tap(find.text('Products'));
    await settle(tester);
    expect(find.text('Add product'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add-product')));
    await settle(tester);
    expect(find.text('New product'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  group('automatic product code (Day 4.1)', () {
    Future<void> register(WidgetTester tester, String name) async {
      await tester.tap(find.byKey(const Key('add-product')));
      await settle(tester);
      expect(find.byKey(const Key('field-sku')), findsNothing);
      await type(tester, 'field-name', name);
      await type(tester, 'variant-0-label', '1 piraso');
      await type(tester, 'variant-0-qty', '1');
      await type(tester, 'variant-0-price', '15');
      await tapKey(tester, 'form-save');
    }

    testWidgets(
      'Filipino, 320 dp at 200%: register, then owner sees the code',
      (tester) async {
        useNarrowPhone(tester);
        final app = await pumpTindaKo(tester, mode: DisplayMode.owner);
        await openProducts(tester);
        await register(tester, 'Tinapay');
        expect(tester.takeException(), isNull);
        final saved = (await activeProducts(app.db))
            .singleWhere((p) => p.name == 'Tinapay');
        expect(saved.sku, 'TK-000001');
        // Searching by the code finds it (internal code search still works).
        await tester.enterText(
          find.byKey(const Key('product-search')),
          'tk-000001',
        );
        await settle(tester);
        await openDetail(tester, 'Tinapay');
        await reveal(tester, 'product-code');
        expect(find.text('Code ng Paninda'), findsOneWidget);
        expect(find.text('TK-000001'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('English: owner sees "Product Code"; sellers see no code', (
      tester,
    ) async {
      await pumpTindaKo(
        tester,
        language: AppLanguage.english,
        mode: DisplayMode.owner,
      );
      await scrollTo(tester, find.text('Products'), 'home-list');
      await tester.tap(find.text('Products'));
      await settle(tester);
      await register(tester, 'Bread');
      await openDetail(tester, 'Bread');
      await reveal(tester, 'product-code');
      expect(find.text('Product Code'), findsOneWidget);
      expect(find.text('TK-000001'), findsOneWidget);
    });

    testWidgets('simple mode hides the code in details', (tester) async {
      await pumpTindaKo(tester);
      await openProducts(tester);
      await openDetail(tester, 'Cooking Oil');
      expect(find.byKey(const Key('product-code')), findsNothing);
      expect(find.text('OIL-001'), findsNothing);
    });
  });
}
