import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_errors.dart';
import 'package:tindako/features/products/domain/product_models.dart';
import 'package:tindako/features/scanner/data/device_scan_feedback.dart';
import 'package:tindako/features/scanner/domain/scan_coordinator.dart';
import 'package:tindako/features/scanner/domain/scan_feedback.dart';
import 'package:tindako/features/scanner/presentation/scan_lookup.dart';
import 'package:tindako/features/settings/data/settings_repository.dart';

import '../../support/test_database.dart';

// Synthetic data only.

void main() {
  group('feedback gate', () {
    test('drops repeats inside the interval, allows later ones', () {
      var now = DateTime(2026);
      final gate = ScanFeedbackGate(clock: () => now);
      expect(gate.allow(), isTrue);
      now = now.add(const Duration(milliseconds: 100));
      expect(gate.allow(), isFalse, reason: 'duplicate callback');
      now = now.add(const Duration(milliseconds: 600));
      expect(gate.allow(), isTrue);
    });

    test('silent settings play nothing and never throw', () async {
      // Sound and vibration off: returns before touching any plugin.
      await DeviceScanFeedback().play(
        ScanTone.found,
        const ScanFeedbackSettings(sound: false, vibration: false),
      );
      expect(
        const ScanFeedbackSettings(volume: 0, vibration: false).silent,
        isTrue,
      );
      expect(const ScanFeedbackSettings().silent, isFalse);
    });
  });

  group('manual entry', () {
    test('locks like a scan; blank or stopped is ignored', () {
      final c = ScanCoordinator()..start();
      expect(c.submitManual('   '), isNull);
      expect(c.submitManual(' 0012345 '), '0012345');
      expect(c.phase, ScanPhase.locked);
      // Camera frames are ignored while locked.
      expect(
        c.onDetections([const DetectedCode('X', ScanFormat.ean13)]),
        isNull,
      );
      c.stop();
      expect(c.submitManual('1'), isNull);
    });
  });

  group('lookup and link', () {
    late AppDatabase db;
    late LocalIdentity identity;
    late DriftProductRepository repo;

    Future<String> merch(String name, {String? barcode}) => repo.createProduct(
      ProductInput(
        name: name,
        sku: name.toUpperCase(),
        baseUnit: BaseUnit.piece,
        variants: [
          VariantInput(
            label: '1 pc',
            baseQuantity: 1,
            sellingPriceCentavos: 1500,
            barcode: barcode,
          ),
          const VariantInput(
            label: '6 pcs',
            baseQuantity: 6,
            sellingPriceCentavos: 8500,
          ),
        ],
      ),
    );

    setUp(() async {
      db = openMemoryDatabase();
      identity = await IdentityService(db)
          .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
      repo = DriftProductRepository(db, identity);
    });
    tearDown(() => db.close());

    test('known, unknown and deleted codes resolve with their tones', () async {
      final id = await merch('Sabon', barcode: '4800000000017');
      final known = await resolveScan(repo, '4800000000017');
      expect(known.tone, ScanTone.found);
      expect(known.product!.name, 'Sabon');
      expect(known.variant!.sellingPriceCentavos, 1500);

      expect((await resolveScan(repo, '999')).tone, ScanTone.unknown);

      await repo.deleteProduct(id, expectedVersion: 1);
      final deleted = await resolveScan(repo, '4800000000017');
      expect(deleted.match, isA<DeletedBarcodeMatch>());
      expect(deleted.tone, ScanTone.unknown);
    });

    test(
      'linking a barcode edits only that size and records the outbox',
      () async {
        final id = await merch('Kape');
        final before = await repo.getProduct(id);
        final six = before!.variants.firstWhere((v) => v.label == '6 pcs');
        final outboxBefore = await db.select(db.syncOutbox).get();

        await repo.linkBarcode(
          productId: id,
          variantId: six.id,
          code: '0012345678905',
          expectedVersion: before.version,
        );

        final after = await repo.getProduct(id);
        expect(
          after!.variants.firstWhere((v) => v.id == six.id).barcode,
          '0012345678905',
          reason: 'leading zeros kept',
        );
        expect(
          after.variants.firstWhere((v) => v.id != six.id).barcode,
          isNull,
        );
        expect(after.name, 'Kape');
        final added = (await db.select(db.syncOutbox).get()).skip(
          outboxBefore.length,
        );
        expect(added.map((e) => (e.entityType, e.entityId)), [
          ('product_variant', six.id),
        ]);
        // The UPC-A form of the same code now finds it too.
        final found = await repo.findByBarcode('012345678905');
        expect(found, isA<ActiveBarcodeMatch>());
      },
    );

    test('link refuses duplicates, stale versions and services', () async {
      await merch('Gatas', barcode: '4800000000024');
      final id = await merch('Asukal');
      final p = (await repo.getProduct(id))!;
      Future<void> link(String code, {int? version, String? variant}) =>
          repo.linkBarcode(
            productId: id,
            variantId: variant ?? p.variants.first.id,
            code: code,
            expectedVersion: version ?? p.version,
          );

      await expectLater(
        link('4800000000024'),
        throwsA(
          isA<ProductException>().having(
            (e) => e.code,
            'code',
            ProductErrorCode.duplicateBarcode,
          ),
        ),
      );
      await expectLater(
        link('123', version: p.version + 1),
        throwsA(
          isA<ProductException>().having(
            (e) => e.code,
            'code',
            ProductErrorCode.staleVersion,
          ),
        ),
      );

      final service = await repo.createProduct(
        const ProductInput(
          name: 'Printing',
          sku: 'PRINT',
          baseUnit: BaseUnit.piece,
          kind: SellableKind.service,
          variants: [
            VariantInput(
              label: 'B&W',
              baseQuantity: 1,
              sellingPriceCentavos: 300,
              pricing: ServicePricingConfig(mode: ServicePricingMode.fixed),
            ),
          ],
        ),
      );
      final s = (await repo.getProduct(service))!;
      await expectLater(
        repo.linkBarcode(
          productId: service,
          variantId: s.variants.single.id,
          code: '777',
          expectedVersion: s.version,
        ),
        throwsA(
          isA<ProductException>().having(
            (e) => e.code,
            'code',
            ProductErrorCode.invalidVariant,
          ),
        ),
      );
    });
  });

  test('scanner preferences persist with defaults and clamping', () async {
    final db = openMemoryDatabase();
    addTearDown(db.close);
    final identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
    final settings = SettingsRepository(db, identity.storeId);
    var p = await settings.load();
    expect((p.scanSound, p.scanVolume, p.scanVibration), (true, 80, true));
    await settings.setScanSound(false);
    await settings.setScanVolume(250);
    await settings.setScanVibration(false);
    p = await settings.load();
    expect((p.scanSound, p.scanVolume, p.scanVibration), (false, 100, false));
    // Device preferences: never in the outbox.
    expect(await db.select(db.syncOutbox).get(), isEmpty);
  });
}
