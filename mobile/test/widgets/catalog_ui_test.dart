import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/features/catalog/data/addon_repository.dart';
import 'package:tindako/features/catalog/data/deposit_repository.dart';
import 'package:tindako/features/catalog/data/unit_repository.dart';
import 'package:tindako/features/catalog/domain/addons.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/deposits.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_models.dart';

import '../support/pump_app.dart';

// Synthetic demo data only.

const _lists = [
  'product-form',
  'product-detail-list',
  'line-preview',
  'financial-form',
  'addon-form',
  'unit-list',
  'favorites-list',
  'settings-list',
  'home-list',
  'product-list',
];

/// Scrolls whichever known list is open until [f] is built and visible.
Future<Finder> reveal(WidgetTester tester, Finder f) async {
  // Try each open list, downwards then upwards, until [f] is built.
  search:
  for (final key in _lists) {
    final l = find.byKey(Key(key));
    if (f.evaluate().isNotEmpty) break;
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

Future<void> openHomeTile(WidgetTester tester, String label) async {
  await scrollTo(tester, find.text(label), 'home-list');
  await tester.tap(find.text(label));
  await settle(tester);
}

Future<void> selectKind(WidgetTester tester, String label) async {
  await tester.tap(
    await reveal(
      tester,
      find.descendant(
        of: find.byKey(const Key('field-kind')),
        matching: find.text(label),
      ),
    ),
  );
  await settle(tester);
}

Future<void> openSettingsEntry(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(const Key('home-settings')));
  await settle(tester);
  await scrollTo(tester, find.byKey(Key(key)), 'settings-list');
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

Future<void> openDetail(WidgetTester tester, String name) async {
  await openHomeTile(tester, 'Paninda');
  final f = find.descendant(
    of: find.byKey(const Key('product-list')),
    matching: find.text(name),
  );
  await reveal(tester, f);
  await tester.tap(f);
  await settle(tester);
}

Future<String> productId(
  AppDatabase db,
  LocalIdentity identity,
  String name,
) async {
  final views = await DriftProductRepository(
    db,
    identity,
  ).watchPriceViews(name).first;
  return views.firstWhere((p) => p.name == name).productId;
}

Future<String> addService(
  DriftProductRepository repo,
  String name,
  int price, {
  SellableKind kind = SellableKind.service,
  ChargeClass? chargeClass,
  ServicePricingConfig pricing = const ServicePricingConfig(
    mode: ServicePricingMode.fixed,
  ),
}) => repo.createProduct(
  ProductInput(
    name: name,
    sku: name.toUpperCase(),
    baseUnit: BaseUnit.piece,
    kind: kind,
    chargeClass: chargeClass,
    variants: [
      VariantInput(
        label: name,
        baseQuantity: 1,
        sellingPriceCentavos: price,
        pricing: pricing,
      ),
    ],
  ),
);

Future<String> fieldText(WidgetTester tester, String key) async =>
    tester.widget<Text>(await reveal(tester, find.byKey(Key(key)))).data!;

void main() {
  testWidgets('creates a per-page service with a live example', (tester) async {
    await pumpTindaKo(tester);
    await openHomeTile(tester, 'Paninda');
    await tester.tap(find.byKey(const Key('add-product')));
    await settle(tester);

    await selectKind(tester, 'Serbisyo');
    await typeKey(tester, 'field-name', 'Printing');
    // The product code is assigned automatically; there is no field.
    expect(find.byKey(const Key('field-sku')), findsNothing);
    expect(find.byKey(const Key('field-base-unit')), findsNothing);

    await typeKey(tester, 'variant-0-label', 'B&W');
    await tapKey(tester, 'variant-0-pricing-mode');
    await tester.tap(find.text('Bawat unit (hal. bawat pahina)').last);
    await settle(tester);
    await tapKey(tester, 'variant-0-pricing-unit');
    await tester.tap(find.text('pahina').last);
    await settle(tester);
    await typeKey(tester, 'variant-0-price', '3');
    await settle(tester);

    // Spec sample: printing 3 × 5 = 15.
    expect(
      await fieldText(tester, 'variant-0-service-preview'),
      'Halimbawa: 5 pahina = ₱15.00',
    );

    await tapKey(tester, 'form-save');
    expect(find.byKey(const Key('product-form')), findsNothing);

    await tester.tap(find.byKey(const Key('kind-service')));
    await settle(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('product-list')),
        matching: find.text('Printing'),
      ),
      findsOneWidget,
    );
    expect(find.text('Cooking Oil'), findsNothing);
  });

  testWidgets('a charge needs its kind of charge before saving', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    await openHomeTile(tester, 'Paninda');
    await tester.tap(find.byKey(const Key('add-product')));
    await settle(tester);
    await selectKind(tester, 'Dagdag Bayad');
    await typeKey(tester, 'field-name', 'Plato');
    // The product code is assigned automatically; there is no field.
    expect(find.byKey(const Key('field-sku')), findsNothing);
    await typeKey(tester, 'variant-0-label', 'Plato');
    await typeKey(tester, 'variant-0-price', '2');
    await tapKey(tester, 'form-save');
    expect(
      find.text('Piliin kung anong uri ng dagdag bayad ito.'),
      findsWidgets,
    );
    expect(find.byKey(const Key('product-form')), findsOneWidget);
  });

  testWidgets('preview: Pancit Canton + paluto + plate = ₱22.00', (
    tester,
  ) async {
    final app = await pumpTindaKo(tester);
    final repo = DriftProductRepository(app.db, app.identity);
    final canton = await productId(app.db, app.identity, 'Pancit Canton');
    final paluto = await addService(repo, 'Paluto', 500);
    final plate = await addService(
      repo,
      'Plato',
      200,
      kind: SellableKind.charge,
      chargeClass: ChargeClass.packaging,
    );
    final addons = AddonRepository(app.db, app.identity);
    Future<String> v(String id) async =>
        (await repo.getProduct(id))!.variants.single.id;
    await addons.createLink(
      AddonRule(
        parentProductId: canton,
        addonVariantId: await v(paluto),
        defaultQuantity: 1,
      ),
    );
    await addons.createLink(
      AddonRule(
        parentProductId: canton,
        addonVariantId: await v(plate),
        required: true,
        minQuantity: 1,
        defaultQuantity: 1,
      ),
    );

    await openDetail(tester, 'Pancit Canton');
    expect(
      await reveal(tester, find.byKey(const Key('addon-0'))),
      findsOneWidget,
    );
    await tapKey(tester, 'detail-preview');
    expect(await fieldText(tester, 'preview-total'), '₱22.00');

    // The plate is always included.
    await typeKey(tester, 'preview-addon-${await v(plate)}', '0');
    await settle(tester);
    expect(find.byKey(const Key('preview-problem')), findsOneWidget);
  });

  testWidgets('preview: 2 softdrinks, ₱5 deposit, 1 bottle back = ₱35.00', (
    tester,
  ) async {
    final app = await pumpTindaKo(tester);
    final repo = DriftProductRepository(app.db, app.identity);
    final soda = await repo.createProduct(
      const ProductInput(
        name: 'Softdrink 8oz',
        sku: 'SODA-8',
        baseUnit: BaseUnit.piece,
        variants: [
          VariantInput(
            label: '1 bote',
            baseQuantity: 1,
            sellingPriceCentavos: 1500,
          ),
        ],
      ),
    );
    await DepositRepository(app.db, app.identity).save(
      DepositRule(
        variantId: (await repo.getProduct(soda))!.variants.single.id,
        containerLabel: 'Bote',
        depositCentavos: 500,
      ),
    );

    await openDetail(tester, 'Softdrink 8oz');
    expect(
      await reveal(tester, find.text('Bote: ₱5.00 bawat isa, 1 bawat paninda')),
      findsOneWidget,
    );
    await tapKey(tester, 'detail-preview');
    await typeKey(tester, 'preview-qty', '2');
    await typeKey(tester, 'preview-returned', '1');
    await settle(tester);
    expect(await fieldText(tester, 'preview-total'), '₱35.00');
    expect(await fieldText(tester, 'preview-sales'), '₱30.00');
    expect(await fieldText(tester, 'preview-deposits'), '₱5.00');
  });

  testWidgets('preview quotes per-duration and typed-amount services', (
    tester,
  ) async {
    final app = await pumpTindaKo(tester);
    final repo = DriftProductRepository(app.db, app.identity);
    final hour = (await UnitRepository(
      app.db,
      app.identity,
    ).listUnits()).singleWhere((u) => u.code == 'hour');
    await addService(
      repo,
      'Charging',
      1000,
      pricing: ServicePricingConfig(
        mode: ServicePricingMode.perDuration,
        unitId: hour.id,
      ),
    );
    await addService(
      repo,
      'Load',
      0,
      pricing: const ServicePricingConfig(
        mode: ServicePricingMode.manual,
        manualMinCentavos: 2000,
        manualMaxCentavos: 10000,
      ),
    );

    // Spec sample: charging ₱10/hour × 30 minutes = ₱5.
    await openDetail(tester, 'Charging');
    await tapKey(tester, 'detail-preview');
    await typeKey(tester, 'preview-qty', '30');
    await settle(tester);
    expect(await fieldText(tester, 'preview-total'), '₱5.00');
    await tester.tap(find.byTooltip('Isara').last);
    await settle(tester);
    await tester.tap(find.byTooltip('Isara').last);
    await settle(tester);

    final load = find.descendant(
      of: find.byKey(const Key('product-list')),
      matching: find.text('Load'),
    );
    await tester.tap(await reveal(tester, load));
    await settle(tester);
    await tapKey(tester, 'detail-preview');
    await typeKey(tester, 'preview-amount', '50');
    await settle(tester);
    expect(await fieldText(tester, 'preview-total'), '₱50.00');
    await typeKey(tester, 'preview-amount', '500');
    await settle(tester);
    expect(find.byKey(const Key('preview-problem')), findsOneWidget);
  });

  testWidgets('sets a bottle deposit from the detail drawer', (tester) async {
    await pumpTindaKo(tester);
    await openDetail(tester, 'Egg');
    await tapKey(tester, 'deposit-menu-0');
    await tester.tap(find.text('Itakda ang deposito'));
    await settle(tester);
    await typeKey(tester, 'deposit-amount', '5');
    await tapKey(tester, 'deposit-save');
    expect(
      await reveal(tester, find.textContaining('Bote: ₱5.00')),
      findsOneWidget,
    );
  });

  testWidgets('favorites: star in details, shown on the Paborito tile', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    await openHomeTile(tester, 'Paborito');
    expect(find.byKey(const Key('favorites-empty')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);

    await openDetail(tester, 'Rice');
    await tapKey(tester, 'favorite-0');
    // Close the drawer and the product list, back to home.
    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);

    await openHomeTile(tester, 'Paborito');
    expect(find.byKey(const Key('favorite-row-0')), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    await tapKey(tester, 'favorite-menu-0');
    await tester.tap(find.text('Alisin sa Paborito'));
    await settle(tester);
    expect(find.byKey(const Key('favorites-empty')), findsOneWidget);
  });

  testWidgets('delete names the add-ons that go with it', (tester) async {
    final app = await pumpTindaKo(tester);
    final repo = DriftProductRepository(app.db, app.identity);
    final canton = await productId(app.db, app.identity, 'Pancit Canton');
    final paluto = await addService(repo, 'Paluto', 500);
    await AddonRepository(app.db, app.identity).createLink(
      AddonRule(
        parentProductId: canton,
        addonVariantId: (await repo.getProduct(paluto))!.variants.single.id,
      ),
    );
    await openDetail(tester, 'Paluto');
    await tapKey(tester, 'detail-delete');
    expect(find.textContaining('Aalisin din ang 1 dagdag'), findsOneWidget);
  });

  testWidgets('units: standard ones are view-only; a custom unit is added', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    await openSettingsEntry(tester, 'settings-units');
    expect(await reveal(tester, find.text('oras')), findsOneWidget);

    await tester.tap(find.byKey(const Key('unit-menu-hour')));
    await settle(tester);
    expect(find.text('Baguhin'), findsNothing);
    await tester.tap(find.text('Tingnan ang detalye').last);
    await settle(tester);
    expect(find.text('Ginagamit ng 0 presyo'), findsOneWidget);
    await tester.tap(find.byTooltip('Isara').last);
    await settle(tester);

    await tester.tap(find.byKey(const Key('add-unit')));
    await settle(tester);
    await typeKey(tester, 'unit-label', 'Tasa (malaki)');
    await tapKey(tester, 'unit-save');
    expect(await reveal(tester, find.text('Tasa (malaki)')), findsOneWidget);
  });

  testWidgets('cash-in fee: 500 with a ₱10 fee → +510 / −500 / 10', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    await openSettingsEntry(tester, 'settings-financial');
    await tester.tap(find.byKey(const Key('add-financial')));
    await settle(tester);

    await typeKey(tester, 'financial-provider', 'Sample wallet');
    await typeKey(tester, 'tier-0-from', '1');
    await typeKey(tester, 'tier-0-fixed', '10');
    await settle(tester);
    await reveal(tester, find.byKey(const Key('fee-preview-income')));
    expect(await fieldText(tester, 'fee-preview-fee'), '₱10.00');
    expect(await fieldText(tester, 'fee-preview-cash'), '+₱510.00');
    expect(await fieldText(tester, 'fee-preview-wallet'), '-₱500.00');
    expect(await fieldText(tester, 'fee-preview-income'), '₱10.00');

    // Cash-out with the fee deducted: drawer −490, wallet +500.
    await tester.tap(
      await reveal(
        tester,
        find.descendant(
          of: find.byKey(const Key('financial-direction')),
          matching: find.text('Cash Out'),
        ),
      ),
    );
    await settle(tester);
    await reveal(tester, find.byKey(const Key('fee-preview-income')));
    expect(await fieldText(tester, 'fee-preview-cash'), '-₱490.00');
    expect(await fieldText(tester, 'fee-preview-wallet'), '+₱500.00');

    await tapKey(tester, 'financial-save');
    expect(find.text('Sample wallet'), findsOneWidget);
  });

  testWidgets('overlapping fee tiers are refused with a clear message', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    await openSettingsEntry(tester, 'settings-financial');
    await tester.tap(find.byKey(const Key('add-financial')));
    await settle(tester);
    await typeKey(tester, 'financial-provider', 'Sample wallet');
    await typeKey(tester, 'tier-0-from', '1');
    await typeKey(tester, 'tier-0-to', '500');
    await typeKey(tester, 'tier-0-fixed', '10');
    await tapKey(tester, 'add-tier');
    await typeKey(tester, 'tier-1-from', '400');
    await typeKey(tester, 'tier-1-fixed', '20');
    await tapKey(tester, 'financial-save');
    expect(find.byKey(const Key('financial-error')), findsOneWidget);
    expect(find.text('Nagsasapawan ang mga antas.'), findsOneWidget);
  });

  group('320 dp at 200% text', () {
    void noOverflow(WidgetTester tester) =>
        expect(tester.takeException(), isNull);

    testWidgets('favorites, units and fee screens do not overflow', (
      tester,
    ) async {
      useNarrowPhone(tester);
      await pumpTindaKo(tester);
      await openHomeTile(tester, 'Paborito');
      noOverflow(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      await openSettingsEntry(tester, 'settings-units');
      noOverflow(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      await scrollTo(
        tester,
        find.byKey(const Key('settings-financial')),
        'settings-list',
      );
      await tester.tap(find.byKey(const Key('settings-financial')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('add-financial')));
      await settle(tester);
      noOverflow(tester);
    });

    testWidgets('service form and price preview do not overflow', (
      tester,
    ) async {
      useNarrowPhone(tester);
      await pumpTindaKo(tester);
      await openDetail(tester, 'Cooking Oil');
      await tapKey(tester, 'detail-preview');
      noOverflow(tester);
      await tester.tap(find.byTooltip('Isara').last);
      await settle(tester);
      await tester.tap(find.byTooltip('Isara').last);
      await settle(tester);
      await tester.tap(find.byKey(const Key('add-product')));
      await settle(tester);
      await selectKind(tester, 'Serbisyo');
      await reveal(tester, find.byKey(const Key('variant-0-pricing-mode')));
      noOverflow(tester);
    });
  });
}
