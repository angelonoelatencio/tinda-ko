import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/database/standard_units.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/sync/outbox_writer.dart';
import 'package:tindako/features/catalog/data/addon_repository.dart';
import 'package:tindako/features/catalog/data/deposit_repository.dart';
import 'package:tindako/features/catalog/data/favorites_repository.dart';
import 'package:tindako/features/catalog/data/unit_repository.dart';
import 'package:tindako/features/catalog/domain/addons.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/deposits.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/catalog/domain/units.dart';
import 'package:tindako/features/financial/data/financial_repository.dart';
import 'package:tindako/features/financial/domain/fees.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_errors.dart';
import 'package:tindako/features/products/domain/product_models.dart';

import '../../support/test_database.dart';

// Synthetic records only; no real store data.

/// Fails on the [failOn]-th enqueue (1-based) to prove atomic rollback.
class _FailAfterWriter extends OutboxWriter {
  _FailAfterWriter(this.failOn);
  final int failOn;
  int calls = 0;

  @override
  Future<void> enqueue(
    AppDatabase db, {
    required String storeId,
    required String deviceId,
    required String entityType,
    required String entityId,
    required String operationType,
    required Map<String, Object?> payload,
  }) async {
    if (++calls == failOn) throw StateError('injected outbox failure');
    await super.enqueue(
      db,
      storeId: storeId,
      deviceId: deviceId,
      entityType: entityType,
      entityId: entityId,
      operationType: operationType,
      payload: payload,
    );
  }
}

Matcher _productCode(ProductErrorCode c) =>
    throwsA(isA<ProductException>().having((e) => e.code, 'code', c));

ProductInput _merch(
  String name,
  String sku, {
  String? barcode,
  int price = 1500,
}) => ProductInput(
  name: name,
  sku: sku,
  baseUnit: BaseUnit.piece,
  variants: [
    VariantInput(
      label: '1 pc',
      baseQuantity: 1,
      sellingPriceCentavos: price,
      barcode: barcode,
    ),
  ],
);

ProductInput _service(
  String name,
  String sku, {
  required int price,
  required ServicePricingConfig pricing,
  SellableKind kind = SellableKind.service,
  ChargeClass? chargeClass,
}) => ProductInput(
  name: name,
  sku: sku,
  baseUnit: BaseUnit.piece,
  kind: kind,
  chargeClass: chargeClass,
  variants: [
    VariantInput(
      label: 'Standard',
      baseQuantity: 1,
      sellingPriceCentavos: price,
      pricing: pricing,
    ),
  ],
);

void main() {
  late AppDatabase db;
  late LocalIdentity identity;
  late DriftProductRepository products;
  late UnitRepository units;
  late AddonRepository addons;
  late DepositRepository deposits;
  late FavoritesRepository favorites;
  late FinancialRepository financial;

  Future<List<OutboxEntry>> outbox() => (db.select(
    db.syncOutbox,
  )..orderBy([(o) => OrderingTerm.asc(o.sequence)])).get();

  String unitId(String code) => StandardUnits.idFor(identity.storeId, code);

  Future<String> variantOf(String productId) async =>
      (await products.getProduct(productId))!.variants.single.id;

  setUp(() async {
    db = openMemoryDatabase();
    identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
    products = DriftProductRepository(db, identity);
    units = UnitRepository(db, identity);
    addons = AddonRepository(db, identity);
    deposits = DepositRepository(db, identity);
    favorites = FavoritesRepository(db, identity);
    financial = FinancialRepository(db, identity);
  });
  tearDown(() => db.close());

  group('kinds and services', () {
    test('a new store has the standard units, read-only', () async {
      final list = await units.listUnits();
      expect(list, hasLength(StandardUnits.all.length));
      final hour = list.singleWhere((u) => u.code == 'hour');
      expect(hour.factor, 60);
      await expectLater(
        units.deleteUnit(hour.id, expectedVersion: hour.version),
        throwsA(
          isA<UnitException>().having(
            (e) => e.code,
            'code',
            UnitError.standardReadOnly,
          ),
        ),
      );
    });

    test('products default to merchandise / tracked', () async {
      final id = await products.createProduct(_merch('Sabon', 'sabon-1'));
      final p = (await products.getProduct(id))!;
      expect(p.kind, SellableKind.merchandise);
      expect(p.stockPolicy, StockPolicy.tracked);
      expect(p.variants.single.pricing, isNull);
    });

    test(
      'a per-duration service is saved with its pricing and outbox',
      () async {
        final pricing = ServicePricingConfig(
          mode: ServicePricingMode.perDuration,
          unitId: unitId('hour'),
        );
        final id = await products.createProduct(
          _service('Charging', 'charge-1', price: 1000, pricing: pricing),
        );
        final p = (await products.getProduct(id))!;
        expect(p.kind, SellableKind.service);
        expect(p.stockPolicy, StockPolicy.untracked);
        expect(p.variants.single.pricing, pricing);
        final types = (await outbox()).map((e) => e.entityType).toList();
        expect(types, [
          SyncEntityType.product,
          SyncEntityType.productVariant,
          SyncEntityType.servicePricing,
        ]);
        expect(
          (await outbox()).every(
            (e) => e.payloadVersion == OutboxWriter.payloadVersion,
          ),
          isTrue,
        );
      },
    );

    test('services need pricing; merchandise must not have it', () async {
      await expectLater(
        products.createProduct(
          const ProductInput(
            name: 'Printing',
            sku: 'print-1',
            baseUnit: BaseUnit.piece,
            kind: SellableKind.service,
            variants: [
              VariantInput(
                label: 'Page',
                baseQuantity: 1,
                sellingPriceCentavos: 300,
              ),
            ],
          ),
        ),
        _productCode(ProductErrorCode.invalidPricing),
      );
      await expectLater(
        products.createProduct(
          _service(
            'Wrong',
            'wrong-1',
            price: 100,
            pricing: const ServicePricingConfig(mode: ServicePricingMode.fixed),
            kind: SellableKind.merchandise,
          ),
        ),
        _productCode(ProductErrorCode.invalidPricing),
      );
    });

    test('pricing unit must exist and have the right dimension', () async {
      await expectLater(
        products.createProduct(
          _service(
            'Charging',
            'charge-2',
            price: 1000,
            pricing: ServicePricingConfig(
              mode: ServicePricingMode.perDuration,
              unitId: unitId('page'), // count, not time
            ),
          ),
        ),
        _productCode(ProductErrorCode.invalidUnit),
      );
      expect(await outbox(), isEmpty);
    });

    test('a charge needs a charge class', () async {
      await expectLater(
        products.createProduct(
          _service(
            'Plate',
            'plate-1',
            price: 200,
            kind: SellableKind.charge,
            pricing: const ServicePricingConfig(mode: ServicePricingMode.fixed),
          ),
        ),
        _productCode(ProductErrorCode.invalidChargeClass),
      );
    });

    test('kind filter narrows the list', () async {
      await products.createProduct(_merch('Sabon', 'sabon-1'));
      await products.createProduct(
        _service(
          'Photocopy',
          'copy-1',
          price: 200,
          pricing: ServicePricingConfig(
            mode: ServicePricingMode.perQuantity,
            unitId: unitId('page'),
          ),
        ),
      );
      final onlyServices = await products
          .watchPriceViews('', kinds: {SellableKind.service})
          .first;
      expect(onlyServices.map((p) => p.name), ['Photocopy']);
      expect(
        onlyServices.single.variants.single.pricingMode,
        ServicePricingMode.perQuantity,
      );
      final all = await products.watchPriceViews('').first;
      expect(all, hasLength(2));
    });

    test('editing a service pricing writes only the pricing row', () async {
      final id = await products.createProduct(
        _service(
          'Patimpla',
          'tempo-1',
          price: 500,
          pricing: const ServicePricingConfig(mode: ServicePricingMode.fixed),
        ),
      );
      final p = (await products.getProduct(id))!;
      final before = (await outbox()).length;
      final v = p.variants.single;
      final changed = await products.updateProduct(
        id,
        expectedVersion: p.version,
        input: ProductInput(
          name: p.name,
          sku: p.sku,
          baseUnit: p.baseUnit,
          kind: p.kind,
          stockPolicy: p.stockPolicy,
          variants: [
            VariantInput(
              id: v.id,
              expectedVersion: v.version,
              label: v.label,
              baseQuantity: v.baseQuantity,
              sellingPriceCentavos: v.sellingPriceCentavos,
              pricing: const ServicePricingConfig(
                mode: ServicePricingMode.manual,
                manualMinCentavos: 500,
                manualMaxCentavos: 2000,
              ),
            ),
          ],
        ),
      );
      expect(changed, isTrue);
      final added = (await outbox()).skip(before).toList();
      expect(added.map((e) => e.entityType), [SyncEntityType.servicePricing]);
      expect(added.single.operationType, SyncOperationType.update);
    });
  });

  group('units', () {
    test(
      'custom unit CRUD with outbox; changing meaning blocked in use',
      () async {
        final id = await units.createUnit(
          label: 'Tasa',
          dimension: UnitDimension.count,
          factor: 1,
        );
        await expectLater(
          units.createUnit(
            label: ' tasa ',
            dimension: UnitDimension.count,
            factor: 1,
          ),
          throwsA(
            isA<UnitException>().having(
              (e) => e.code,
              'code',
              UnitError.labelTaken,
            ),
          ),
        );
        await products.createProduct(
          _service(
            'Kape',
            'kape-1',
            price: 1500,
            pricing: ServicePricingConfig(
              mode: ServicePricingMode.perQuantity,
              unitId: id,
            ),
          ),
        );
        final unit = (await units.listUnits()).singleWhere((u) => u.id == id);
        // Rename is fine.
        expect(
          await units.updateUnit(
            id,
            expectedVersion: unit.version,
            label: 'Tasa (malaki)',
            dimension: UnitDimension.count,
            factor: 1,
          ),
          isTrue,
        );
        await expectLater(
          units.updateUnit(
            id,
            expectedVersion: unit.version + 1,
            label: 'Tasa (malaki)',
            dimension: UnitDimension.count,
            factor: 2,
          ),
          throwsA(
            isA<UnitException>().having((e) => e.code, 'code', UnitError.inUse),
          ),
        );
        await expectLater(
          units.deleteUnit(id, expectedVersion: unit.version + 1),
          throwsA(
            isA<UnitException>().having((e) => e.code, 'code', UnitError.inUse),
          ),
        );
        final unitEvents = (await outbox()).where(
          (e) => e.entityType == SyncEntityType.unitDefinition,
        );
        expect(unitEvents.map((e) => e.operationType), [
          SyncOperationType.create,
          SyncOperationType.update,
        ]);
      },
    );
  });

  group('add-ons', () {
    late String canton;
    late String paluto;
    late String plate;

    setUp(() async {
      canton = await products.createProduct(
        _merch('Pancit Canton', 'canton-1'),
      );
      paluto = await products.createProduct(
        _service(
          'Paluto',
          'paluto-1',
          price: 500,
          pricing: const ServicePricingConfig(mode: ServicePricingMode.fixed),
        ),
      );
      plate = await products.createProduct(
        _service(
          'Plate',
          'plate-1',
          price: 200,
          kind: SellableKind.charge,
          chargeClass: ChargeClass.packaging,
          pricing: const ServicePricingConfig(mode: ServicePricingMode.fixed),
        ),
      );
    });

    test('links are created, listed in order and cannot duplicate', () async {
      await addons.createLink(
        AddonRule(
          parentProductId: canton,
          addonVariantId: await variantOf(paluto),
        ),
      );
      await addons.createLink(
        AddonRule(
          parentProductId: canton,
          addonVariantId: await variantOf(plate),
          required: true,
          minQuantity: 1,
          defaultQuantity: 1,
        ),
      );
      final list = await addons.watchForProduct(canton).first;
      expect(list.map((l) => l.target.productName), ['Paluto', 'Plate']);
      expect(list[1].rule.required, isTrue);
      expect(list[1].target.chargeClass, ChargeClass.packaging);
      await expectLater(
        addons.createLink(
          AddonRule(
            parentProductId: canton,
            addonVariantId: await variantOf(paluto),
          ),
        ),
        throwsA(
          isA<AddonException>().having(
            (e) => e.code,
            'code',
            AddonError.duplicate,
          ),
        ),
      );
    });

    test('self links and cycles are refused', () async {
      await expectLater(
        addons.createLink(
          AddonRule(
            parentProductId: canton,
            addonVariantId: await variantOf(canton),
          ),
        ),
        throwsA(
          isA<AddonException>().having(
            (e) => e.code,
            'code',
            AddonError.selfReference,
          ),
        ),
      );
      await addons.createLink(
        AddonRule(
          parentProductId: canton,
          addonVariantId: await variantOf(paluto),
        ),
      );
      await expectLater(
        addons.createLink(
          AddonRule(
            parentProductId: paluto,
            addonVariantId: await variantOf(canton),
          ),
        ),
        throwsA(
          isA<AddonException>().having((e) => e.code, 'code', AddonError.cycle),
        ),
      );
    });

    test('deleting a linked service retires its links atomically', () async {
      await addons.createLink(
        AddonRule(
          parentProductId: canton,
          addonVariantId: await variantOf(paluto),
        ),
      );
      expect((await products.countDependents(paluto)).addonLinks, 1);
      final p = (await products.getProduct(paluto))!;
      await products.deleteProduct(paluto, expectedVersion: p.version);
      expect(await addons.watchForProduct(canton).first, isEmpty);
      final tail = (await outbox()).reversed.take(4).toList().reversed;
      expect(tail.map((e) => e.entityType), [
        SyncEntityType.addonLink,
        SyncEntityType.servicePricing,
        SyncEntityType.productVariant,
        SyncEntityType.product,
      ]);
      expect(
        tail.every((e) => e.operationType == SyncOperationType.delete),
        isTrue,
      );
    });

    test('an injected outbox failure rolls the whole delete back', () async {
      await addons.createLink(
        AddonRule(
          parentProductId: canton,
          addonVariantId: await variantOf(paluto),
        ),
      );
      final before = (await outbox()).length;
      final failing = DriftProductRepository(
        db,
        identity,
        outbox: _FailAfterWriter(2),
      );
      final p = (await products.getProduct(paluto))!;
      await expectLater(
        failing.deleteProduct(paluto, expectedVersion: p.version),
        throwsA(anything),
      );
      expect(await products.getProduct(paluto), isNotNull);
      expect(await addons.watchForProduct(canton).first, hasLength(1));
      expect((await outbox()).length, before);
    });
  });

  group('deposits and favorites', () {
    test(
      'deposit rule save/update/delete with outbox; one per variant',
      () async {
        final soda = await products.createProduct(
          _merch('Softdrink 8oz', 'soda-1'),
        );
        final v = await variantOf(soda);
        final id = await deposits.save(
          DepositRule(
            variantId: v,
            containerLabel: 'Bote',
            depositCentavos: 500,
          ),
        );
        final rules = await deposits.watchForVariants([v]).first;
        expect(rules[v]!.depositCentavos, 500);
        await expectLater(
          deposits.save(
            DepositRule(
              variantId: v,
              containerLabel: 'Bote',
              depositCentavos: 600,
            ),
          ),
          throwsA(isA<DepositException>()),
        );
        await deposits.save(
          DepositRule(
            variantId: v,
            containerLabel: 'Bote',
            depositCentavos: 600,
          ),
          expectedVersion: 1,
        );
        await deposits.delete(id, expectedVersion: 2);
        expect(await deposits.watchForVariants([v]).first, isEmpty);
        final ops = (await outbox())
            .where((e) => e.entityType == SyncEntityType.depositRule)
            .map((e) => e.operationType);
        expect(ops, [
          SyncOperationType.create,
          SyncOperationType.update,
          SyncOperationType.delete,
        ]);
      },
    );

    test('favorites toggle, reorder and hide deleted targets', () async {
      final a = await products.createProduct(_merch('Kape', 'kape-1'));
      final b = await products.createProduct(_merch('Asukal', 'asukal-1'));
      expect(await favorites.toggle(await variantOf(a)), isTrue);
      expect(await favorites.toggle(await variantOf(b)), isTrue);
      var list = await favorites.watchFavorites().first;
      expect(list.map((f) => f.target.productName), ['Kape', 'Asukal']);
      expect(await favorites.move(list[1].id, -1), isTrue);
      list = await favorites.watchFavorites().first;
      expect(list.map((f) => f.target.productName), ['Asukal', 'Kape']);
      expect(await favorites.move(list[0].id, -1), isFalse);
      final p = (await products.getProduct(b))!;
      await products.deleteProduct(b, expectedVersion: p.version);
      list = await favorites.watchFavorites().first;
      expect(list.map((f) => f.target.productName), ['Kape']);
      expect(await favorites.toggle(await variantOf(a)), isFalse);
      expect(await favorites.watchFavorites().first, isEmpty);
    });
  });

  group('financial services', () {
    const tiers = [
      FeeTier(
        lowerCentavos: 100,
        upperCentavos: 50000,
        mode: FeeMode.fixed,
        fixedCentavos: 1000,
      ),
      FeeTier(lowerCentavos: 50001, mode: FeeMode.percent, percentBps: 200),
    ];

    test('create, replace tiers and delete with outbox', () async {
      final id = await financial.createService(
        providerLabel: 'GCash',
        direction: FinancialDirection.cashIn,
        collection: FeeCollection.added,
        tiers: tiers,
      );
      var list = await financial.watchServices().first;
      expect(list.single.tiers, hasLength(2));
      expect(FeeSchedule.feeFor(50000, list.single.tiers), 1000);
      await financial.updateService(
        id,
        expectedVersion: 1,
        providerLabel: 'GCash',
        collection: FeeCollection.added,
        active: true,
        tiers: const [
          FeeTier(lowerCentavos: 100, mode: FeeMode.fixed, fixedCentavos: 1500),
        ],
      );
      list = await financial.watchServices().first;
      expect(list.single.version, 2);
      expect(list.single.tiers.single.fixedCentavos, 1500);
      await financial.deleteService(id, expectedVersion: 2);
      expect(await financial.watchServices().first, isEmpty);
      final types = (await outbox()).map(
        (e) => '${e.entityType}:${e.operationType}',
      );
      expect(types, [
        'financial_service:create',
        'fee_tier:create',
        'fee_tier:create',
        'financial_service:update',
        'fee_tier:delete',
        'fee_tier:delete',
        'fee_tier:create',
        'fee_tier:delete',
        'financial_service:delete',
      ]);
    });

    test('invalid schedules and collection modes are refused', () async {
      await expectLater(
        financial.createService(
          providerLabel: 'GCash',
          direction: FinancialDirection.cashIn,
          collection: FeeCollection.deducted,
          tiers: tiers,
        ),
        throwsA(
          isA<FeeException>().having(
            (e) => e.code,
            'code',
            FeeError.invalidCollection,
          ),
        ),
      );
      await expectLater(
        financial.createService(
          providerLabel: 'GCash',
          direction: FinancialDirection.cashOut,
          collection: FeeCollection.deducted,
          tiers: const [
            FeeTier(
              lowerCentavos: 100,
              upperCentavos: 500,
              mode: FeeMode.fixed,
              fixedCentavos: 1,
            ),
            FeeTier(lowerCentavos: 700, mode: FeeMode.fixed, fixedCentavos: 1),
          ],
        ),
        throwsA(
          isA<FeeException>().having((e) => e.code, 'code', FeeError.gap),
        ),
      );
      expect(await outbox(), isEmpty);
    });
  });

  group('barcodes', () {
    test('UPC-A and EAN-13 forms are one barcode', () async {
      final id = await products.createProduct(
        _merch('Sardinas', 'sardinas-1', barcode: '012345678905'),
      );
      final match = await products.findByBarcode('0012345678905');
      expect(match, isA<ActiveBarcodeMatch>());
      expect((match as ActiveBarcodeMatch).productId, id);
      expect(match.storedCode, '012345678905');
      await expectLater(
        products.createProduct(
          _merch('Iba', 'iba-1', barcode: '0012345678905'),
        ),
        _productCode(ProductErrorCode.duplicateBarcode),
      );
    });

    test('leading zeros are kept; unknown and deleted codes', () async {
      final id = await products.createProduct(
        _merch('Kendi', 'kendi-1', barcode: '00123457'),
      );
      expect(await products.findByBarcode('123457'), isA<UnknownBarcode>());
      expect(
        await products.findByBarcode('00123457'),
        isA<ActiveBarcodeMatch>(),
      );
      final p = (await products.getProduct(id))!;
      await products.deleteProduct(id, expectedVersion: p.version);
      final deleted = await products.findByBarcode('00123457');
      expect(deleted, isA<DeletedBarcodeMatch>());
      expect((deleted as DeletedBarcodeMatch).productName, 'Kendi');
    });

    test('lookups are store-scoped', () async {
      await products.createProduct(
        _merch('Sardinas', 'sardinas-1', barcode: '4800016123456'),
      );
      final other = await openRealStore();
      addTearDown(other.db.close);
      final otherRepo = DriftProductRepository(other.db, other.identity);
      expect(
        await otherRepo.findByBarcode('4800016123456'),
        isA<UnknownBarcode>(),
      );
    });
  });

  test('demo store writes never reach the outbox', () async {
    final demo = await openSeededDemo();
    addTearDown(demo.db.close);
    final demoFavorites = FavoritesRepository(demo.db, demo.identity);
    final demoUnits = UnitRepository(demo.db, demo.identity);
    final views = await demo.repo.watchPriceViews('').first;
    await demoFavorites.toggle(views.first.variants.first.id);
    await demoUnits.createUnit(
      label: 'Tasa',
      dimension: UnitDimension.count,
      factor: 1,
    );
    expect(await demo.db.select(demo.db.syncOutbox).get(), isEmpty);
  });
}
