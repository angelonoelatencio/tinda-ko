import 'package:drift/drift.dart';
import 'package:sqlite3/common.dart' show SqliteException;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import '../../../core/text/search_text.dart';
import '../../catalog/data/catalog_dependents.dart';
import '../../catalog/data/catalog_payloads.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../catalog/domain/service_pricing.dart';
import '../../catalog/domain/units.dart';
import '../../scanner/domain/barcode_codes.dart';
import '../domain/pricing.dart';
import '../domain/product_errors.dart';
import '../domain/product_models.dart';
import 'photo_storage.dart';
import 'sync_payloads.dart';

/// Which categories a product list shows.
class CategoryFilter {
  const CategoryFilter._(this.categoryId, this.uncategorizedOnly);

  static const all = CategoryFilter._(null, false);
  static const uncategorized = CategoryFilter._(null, true);
  const CategoryFilter.only(String id) : this._(id, false);

  final String? categoryId;
  final bool uncategorizedOnly;

  bool get isAll => categoryId == null && !uncategorizedOnly;

  @override
  bool operator ==(Object other) =>
      other is CategoryFilter &&
      other.categoryId == categoryId &&
      other.uncategorizedOnly == uncategorizedOnly;

  @override
  int get hashCode => Object.hash(categoryId, uncategorizedOnly);
}

/// Result of looking up a scanned or typed barcode.
sealed class BarcodeMatch {
  const BarcodeMatch();
}

/// An active variant has this code (or its UPC-A/EAN-13 equivalent).
class ActiveBarcodeMatch extends BarcodeMatch {
  const ActiveBarcodeMatch({
    required this.productId,
    required this.variantId,
    required this.storedCode,
  });
  final String productId;
  final String variantId;

  /// The code as registered (may be the equivalent form).
  final String storedCode;
}

/// Only a deleted item had this code. It cannot be sold, and the code stays
/// reserved.
class DeletedBarcodeMatch extends BarcodeMatch {
  const DeletedBarcodeMatch(this.productName);
  final String productName;
}

class UnknownBarcode extends BarcodeMatch {
  const UnknownBarcode();
}

abstract interface class ProductRepository {
  /// Reactive, store-scoped search across folded name, aliases, SKU and
  /// barcodes. An empty query returns the whole active catalog.
  Stream<List<ProductPriceView>> watchPriceViews(
    String query, {
    CategoryFilter filter = CategoryFilter.all,
    Set<SellableKind>? kinds,
  });

  /// Exact lookup by barcode (plus its UPC-A/EAN-13 equivalent), offline.
  Future<BarcodeMatch> findByBarcode(String code);

  /// What deleting [productId] would also deactivate.
  Future<({int addonLinks, int deposits, int favorites})> countDependents(
    String productId,
  );

  Future<ProductDetail?> getProduct(String productId);
  Stream<ProductDetail?> watchProduct(String productId);

  /// Writes a product, its variants (and optional photo) in one
  /// transaction, with outbox entries for the real store. Only a demo store
  /// may pass `enqueueSync: false`; demo writes never reach the outbox.
  Future<String> createProduct(
    ProductInput product, {
    bool enqueueSync = true,
    StagedPhoto? photo,
  });

  /// Applies an edit. Only rows whose values change get a new version and
  /// an outbox entry. Returns false when nothing changed (no-op edit).
  Future<bool> updateProduct(
    String productId, {
    required int expectedVersion,
    required ProductInput input,
    PhotoChange photo = const KeepPhoto(),
  });

  /// Soft-deletes the product, its active variants and photo atomically,
  /// leaving tombstones.
  Future<void> deleteProduct(String productId, {required int expectedVersion});

  /// Gives [variantId] of [productId] the barcode [code] (replacing any
  /// previous one), as a normal version-guarded edit: same validation,
  /// duplicate checks and outbox entries as saving the product form.
  /// Services cannot have barcodes.
  Future<void> linkBarcode({
    required String productId,
    required String variantId,
    required String code,
    required int expectedVersion,
  });

  /// A SKU derived from [name] that no product in the store (including
  /// deleted ones) uses.
  Future<String> suggestSku(String name);
}

class DriftProductRepository implements ProductRepository {
  DriftProductRepository(
    this._db,
    this._identity, {
    OutboxWriter? outbox,
    this._photos,
    WriteLock? lock,
    Uuid? uuid,
    DateTime Function()? clock,
  }) : _sync = SyncRecorder(_db, _identity, outbox: outbox),
       _lock = lock ?? WriteLock(),
       _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final LocalIdentity _identity;
  final SyncRecorder _sync;
  final WriteLock _lock;
  final PhotoStorage? _photos;
  final Uuid _uuid;
  final DateTime Function() _clock;

  late final _dependents = CatalogDependents(_db, _identity.storeId, _sync);

  int _now() => _clock().toUtc().millisecondsSinceEpoch;

  // ---------------------------------------------------------------- reads

  static const _searchSql = r'''
SELECT p.id AS p_id, p.name AS p_name, p.alias AS p_alias, p.sku AS p_sku,
       p.category AS p_legacy, p.category_id AS p_category_id,
       c.name AS c_name, p.base_unit AS p_base_unit, p.kind AS p_kind,
       sp.mode AS sp_mode,
       ph.relative_path AS ph_path,
       v.id AS v_id, v.label AS v_label, v.base_quantity AS v_qty,
       v.selling_price_centavos AS v_price, v.barcode AS v_barcode
FROM products p
JOIN product_variants v
  ON v.product_id = p.id AND v.store_id = p.store_id AND v.deleted_at_utc IS NULL
LEFT JOIN service_pricing sp
  ON sp.variant_id = v.id AND sp.deleted_at_utc IS NULL
LEFT JOIN categories c
  ON c.id = p.category_id AND c.store_id = p.store_id
LEFT JOIN product_photos ph
  ON ph.product_id = p.id AND ph.store_id = p.store_id AND ph.status = 'active'
WHERE p.store_id = ?1
  AND p.deleted_at_utc IS NULL
  AND (?2 = '' OR p.search_text LIKE ?3 ESCAPE '\')
  AND (?4 = 'all'
       OR (?4 = 'none' AND p.category_id IS NULL)
       OR (?4 = 'one' AND p.category_id = ?5))
  AND (?6 = '' OR instr(?6, '|' || p.kind || '|') > 0)
ORDER BY lower(p.name), p.id, v.base_quantity, v.id
''';

  @override
  Stream<List<ProductPriceView>> watchPriceViews(
    String query, {
    CategoryFilter filter = CategoryFilter.all,
    Set<SellableKind>? kinds,
  }) {
    final kindList = kinds == null || kinds.isEmpty
        ? ''
        : '|${kinds.map((k) => k.code).join('|')}|';
    final term = SearchText.normalize(query);
    final pattern = '%${ProductNormalizer.escapeLike(term)}%';
    final mode = filter.uncategorizedOnly
        ? 'none'
        : (filter.categoryId == null ? 'all' : 'one');

    return _db
        .customSelect(
          _searchSql,
          variables: [
            Variable.withString(_identity.storeId),
            Variable.withString(term),
            Variable.withString(pattern),
            Variable.withString(mode),
            Variable.withString(filter.categoryId ?? ''),
            Variable.withString(kindList),
          ],
          readsFrom: {
            _db.products,
            _db.productVariants,
            _db.categories,
            _db.productPhotos,
            _db.servicePricing,
          },
        )
        .watch()
        .map(_group);
  }

  List<ProductPriceView> _group(List<QueryRow> rows) {
    final result = <ProductPriceView>[];
    String? currentId;
    late List<VariantPriceView> variants;

    for (final row in rows) {
      final productId = row.read<String>('p_id');
      if (productId != currentId) {
        currentId = productId;
        variants = [];
        final categoryId = row.readNullable<String>('p_category_id');
        result.add(
          ProductPriceView(
            productId: productId,
            name: row.read<String>('p_name'),
            alias: row.readNullable<String>('p_alias'),
            sku: row.read<String>('p_sku'),
            categoryId: categoryId,
            categoryName: row.readNullable<String>('c_name'),
            legacyCategory: categoryId == null
                ? row.readNullable<String>('p_legacy')
                : null,
            photoPath: row.readNullable<String>('ph_path'),
            baseUnit: BaseUnit.fromCode(row.read<String>('p_base_unit')),
            variants: variants,
            kind: SellableKind.fromCode(row.read<String>('p_kind')),
          ),
        );
      }
      variants.add(
        VariantPriceView(
          id: row.read<String>('v_id'),
          label: row.read<String>('v_label'),
          baseQuantity: row.read<int>('v_qty'),
          sellingPriceCentavos: row.read<int>('v_price'),
          barcode: row.readNullable<String>('v_barcode'),
          pricingMode: switch (row.readNullable<String>('sp_mode')) {
            null => null,
            final m => ServicePricingMode.fromCode(m),
          },
        ),
      );
    }
    return result;
  }

  Future<Product?> _activeProduct(String id) =>
      (_db.select(_db.products)..where(
            (p) =>
                p.id.equals(id) &
                p.storeId.equals(_identity.storeId) &
                p.deletedAtUtc.isNull(),
          ))
          .getSingleOrNull();

  Future<List<ProductVariant>> _activeVariants(String productId) =>
      (_db.select(_db.productVariants)
            ..where(
              (v) =>
                  v.productId.equals(productId) &
                  v.storeId.equals(_identity.storeId) &
                  v.deletedAtUtc.isNull(),
            )
            ..orderBy([
              (v) => OrderingTerm.asc(v.baseQuantity),
              (v) => OrderingTerm.asc(v.id),
            ]))
          .get();

  Future<ProductPhoto?> _activePhoto(String productId) =>
      (_db.select(_db.productPhotos)..where(
            (ph) =>
                ph.productId.equals(productId) &
                ph.storeId.equals(_identity.storeId) &
                ph.status.equals('active'),
          ))
          .getSingleOrNull();

  @override
  Future<ProductDetail?> getProduct(String productId) async {
    final p = await _activeProduct(productId);
    if (p == null) return null;
    final variants = await _activeVariants(productId);
    final pricing = await _activePricing(variants.map((v) => v.id));
    final photo = await _activePhoto(productId);
    final category = p.categoryId == null
        ? null
        : await (_db.select(
            _db.categories,
          )..where((c) => c.id.equals(p.categoryId!))).getSingleOrNull();
    return ProductDetail(
      id: p.id,
      version: p.version,
      name: p.name,
      alias: p.alias,
      sku: p.sku,
      categoryId: p.categoryId,
      categoryName: category?.name,
      legacyCategory: p.categoryId == null ? p.category : null,
      baseUnit: BaseUnit.fromCode(p.baseUnit),
      photo: photo == null
          ? null
          : ProductPhotoInfo(
              id: photo.id,
              relativePath: photo.relativePath,
              mimeType: photo.mimeType,
              sizeBytes: photo.sizeBytes,
            ),
      variants: [
        for (final v in variants)
          VariantDetail(
            id: v.id,
            version: v.version,
            label: v.label,
            baseQuantity: v.baseQuantity,
            sellingPriceCentavos: v.sellingPriceCentavos,
            barcode: v.barcode,
            cost: _costOf(v),
            pricing: _pricingOf(pricing[v.id]),
          ),
      ],
      kind: SellableKind.fromCode(p.kind),
      stockPolicy: StockPolicy.fromCode(p.stockPolicy),
      chargeClass: ChargeClass.fromCode(p.chargeClass),
    );
  }

  @override
  Stream<ProductDetail?> watchProduct(String productId) async* {
    yield await getProduct(productId);
    yield* _db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _db.products,
            _db.productVariants,
            _db.productPhotos,
            _db.categories,
            _db.servicePricing,
          ]),
        )
        .asyncMap((_) => getProduct(productId));
  }

  Future<Map<String, ServicePricingRow>> _activePricing(
    Iterable<String> variantIds,
  ) async {
    if (variantIds.isEmpty) return const {};
    final rows =
        await (_db.select(_db.servicePricing)..where(
              (s) => s.variantId.isIn(variantIds) & s.deletedAtUtc.isNull(),
            ))
            .get();
    return {for (final r in rows) r.variantId: r};
  }

  static ServicePricingConfig? _pricingOf(ServicePricingRow? r) => r == null
      ? null
      : ServicePricingConfig(
          mode: ServicePricingMode.fromCode(r.mode),
          unitId: r.unitId,
          manualMinCentavos: r.manualMinCentavos,
          manualMaxCentavos: r.manualMaxCentavos,
        );

  @override
  Future<BarcodeMatch> findByBarcode(String code) async {
    final normalized = BarcodeCodes.normalize(code);
    if (normalized == null) return const UnknownBarcode();
    final forms = BarcodeCodes.forms(normalized);
    final rows = await _db
        .customSelect(
          'SELECT v.id AS v_id, v.barcode AS code, p.id AS p_id, '
          'p.name AS p_name, (v.deleted_at_utc IS NULL AND '
          'p.deleted_at_utc IS NULL) AS active '
          'FROM product_variants v JOIN products p ON p.id = v.product_id '
          'AND p.store_id = v.store_id '
          'WHERE v.store_id = ? AND v.barcode IN '
          '(${List.filled(forms.length, '?').join(', ')})',
          variables: [
            Variable.withString(_identity.storeId),
            for (final f in forms) Variable.withString(f),
          ],
          readsFrom: {_db.productVariants, _db.products},
        )
        .get();
    // Exact form first, then the equivalent one.
    rows.sort(
      (a, b) => forms
          .indexOf(a.read<String>('code'))
          .compareTo(forms.indexOf(b.read<String>('code'))),
    );
    for (final r in rows) {
      if (r.read<bool>('active')) {
        return ActiveBarcodeMatch(
          productId: r.read<String>('p_id'),
          variantId: r.read<String>('v_id'),
          storedCode: r.read<String>('code'),
        );
      }
    }
    return rows.isEmpty
        ? const UnknownBarcode()
        : DeletedBarcodeMatch(rows.first.read<String>('p_name'));
  }

  @override
  Future<({int addonLinks, int deposits, int favorites})> countDependents(
    String productId,
  ) => _dependents.countForProduct(productId);

  static VariantCost? _costOf(ProductVariant v) =>
      switch (CostMode.fromCode(v.costMode)) {
        null => null,
        CostMode.unit => VariantCost.unit(
          unitCostCentavos: v.unitCostCentavos!,
          packagingCostCentavos: v.packagingCostCentavos ?? 0,
        ),
        CostMode.bulk => VariantCost.bulk(
          bulkCostCentavos: v.bulkCostCentavos!,
          bulkQuantity: v.bulkQuantity!,
          packagingCostCentavos: v.packagingCostCentavos ?? 0,
        ),
      };

  // --------------------------------------------------------------- writes

  @override
  Future<String> createProduct(
    ProductInput product, {
    bool enqueueSync = true,
    StagedPhoto? photo,
  }) =>
      _lock.run(() => _create(product, enqueueSync: enqueueSync, photo: photo));

  @override
  Future<bool> updateProduct(
    String productId, {
    required int expectedVersion,
    required ProductInput input,
    PhotoChange photo = const KeepPhoto(),
  }) => _lock.run(
    () => _update(
      productId,
      expectedVersion: expectedVersion,
      input: input,
      photo: photo,
    ),
  );

  @override
  Future<void> deleteProduct(
    String productId, {
    required int expectedVersion,
  }) => _lock.run(() => _delete(productId, expectedVersion: expectedVersion));

  @override
  Future<void> linkBarcode({
    required String productId,
    required String variantId,
    required String code,
    required int expectedVersion,
  }) async {
    final p = await getProduct(productId);
    if (p == null) throw const ProductException(ProductErrorCode.notFound);
    if (p.version != expectedVersion) {
      throw const ProductException(ProductErrorCode.staleVersion);
    }
    if (p.kind == SellableKind.service ||
        !p.variants.any((v) => v.id == variantId)) {
      throw const ProductException(ProductErrorCode.invalidVariant);
    }
    final value = code.trim();
    await updateProduct(
      productId,
      expectedVersion: expectedVersion,
      input: ProductInput(
        name: p.name,
        alias: p.alias,
        sku: p.sku,
        categoryId: p.categoryId,
        baseUnit: p.baseUnit,
        kind: p.kind,
        stockPolicy: p.stockPolicy,
        chargeClass: p.chargeClass,
        variants: [
          for (final v in p.variants)
            VariantInput(
              id: v.id,
              expectedVersion: v.version,
              label: v.label,
              baseQuantity: v.baseQuantity,
              sellingPriceCentavos: v.sellingPriceCentavos,
              barcode: v.id == variantId ? value : v.barcode,
              cost: v.cost,
              pricing: v.pricing,
            ),
        ],
      ),
    );
  }

  Future<String> _create(
    ProductInput product, {
    required bool enqueueSync,
    StagedPhoto? photo,
  }) async {
    if (!enqueueSync && !_identity.isDemo) {
      throw StateError('Real store writes must be recorded in the outbox.');
    }
    final input = _validate(product);
    final now = _now();
    final productId = _uuid.v4();
    final storeId = _identity.storeId;

    final productRow = ProductsCompanion.insert(
      id: productId,
      storeId: storeId,
      name: input.name,
      alias: Value(input.alias),
      sku: input.sku,
      categoryId: Value(input.categoryId),
      baseUnit: input.baseUnit.code,
      createdAtUtc: now,
      updatedAtUtc: now,
      version: 1,
      kind: Value(input.kind.code),
      stockPolicy: Value(input.stockPolicy!.code),
      chargeClass: Value(input.chargeClass?.code),
    );

    try {
      await _db.transaction(() async {
        await _checkCategory(input.categoryId);
        final sku = input.sku.isEmpty ? await _nextProductCode() : input.sku;
        await _checkSkuFree(sku, exceptProductId: null);
        await _checkBarcodesFree(input.variants);
        await _checkPricingUnits(input.variants);
        await _db
            .into(_db.products)
            .insert(productRow.copyWith(sku: Value(sku)));
        await _sync.record(
          entityType: SyncEntityType.product,
          entityId: productId,
          operationType: SyncOperationType.create,
          payload: productPayload(await _productById(productId)),
        );
        for (final v in input.variants) {
          final id = _uuid.v4();
          await _db
              .into(_db.productVariants)
              .insert(_newVariantRow(id, productId, v, now));
          await _recordVariant(id, SyncOperationType.create);
          await _syncPricing(id, v.pricing, now);
        }
        if (photo != null) await _insertPhoto(productId, photo, now);
        await _db.rebuildSearchText(productId: productId);
      });
    } on Object catch (e, st) {
      if (photo != null) await _photos?.delete(photo.relativePath);
      Error.throwWithStackTrace(_translate(e), st);
    }
    return productId;
  }

  Future<bool> _update(
    String productId, {
    required int expectedVersion,
    required ProductInput input,
    required PhotoChange photo,
  }) async {
    final clean = _validate(input);
    final now = _now();
    String? retiredPhotoId;
    String? retiredPhotoPath;
    var changed = false;

    try {
      await _db.transaction(() async {
        final existing = await _activeProduct(productId);
        if (existing == null) {
          throw const ProductException(ProductErrorCode.notFound);
        }
        if (existing.version != expectedVersion) {
          throw const ProductException(ProductErrorCode.staleVersion);
        }
        final current = await _activeVariants(productId);
        final byId = {for (final v in current) v.id: v};
        for (final (i, v) in clean.variants.indexed) {
          if (v.id == null) continue;
          final row = byId[v.id];
          if (row == null) {
            throw ProductException(
              ProductErrorCode.invalidVariant,
              variantIndex: i,
            );
          }
          if (row.version != v.expectedVersion) {
            throw ProductException(
              ProductErrorCode.staleVersion,
              variantIndex: i,
            );
          }
        }
        await _checkCategory(clean.categoryId);
        await _checkBarcodesFree(clean.variants);
        await _checkPricingUnits(clean.variants);
        if ((existing.kind != clean.kind.code ||
                existing.stockPolicy != clean.stockPolicy!.code ||
                existing.baseUnit != clean.baseUnit.code) &&
            await _dependents.hasInventory(productId)) {
          throw const ProductException(ProductErrorCode.stockLocked);
        }
        for (final row in current.where(
          (r) => !clean.variants.any((v) => v.id == r.id),
        )) {
          if (await _dependents.variantHoldsStock(row.id)) {
            throw const ProductException(ProductErrorCode.hasStock);
          }
        }

        // 1. Product row (parent first).
        final productChanged =
            existing.name != clean.name ||
            existing.alias != clean.alias ||
            existing.categoryId != clean.categoryId ||
            existing.baseUnit != clean.baseUnit.code ||
            existing.kind != clean.kind.code ||
            existing.stockPolicy != clean.stockPolicy!.code ||
            existing.chargeClass != clean.chargeClass?.code;
        if (productChanged) {
          await _bumpProduct(
            productId,
            expectedVersion,
            ProductsCompanion(
              name: Value(clean.name),
              alias: Value(clean.alias),
              categoryId: Value(clean.categoryId),
              baseUnit: Value(clean.baseUnit.code),
              kind: Value(clean.kind.code),
              stockPolicy: Value(clean.stockPolicy!.code),
              chargeClass: Value(clean.chargeClass?.code),
            ),
            now,
          );
          changed = true;
        }

        // 2. Variants: update changed, insert new, tombstone removed.
        final keptIds = <String>{};
        for (final v in clean.variants) {
          if (v.id == null) {
            final id = _uuid.v4();
            await _db
                .into(_db.productVariants)
                .insert(_newVariantRow(id, productId, v, now));
            await _recordVariant(id, SyncOperationType.create);
            await _syncPricing(id, v.pricing, now);
            changed = true;
            continue;
          }
          keptIds.add(v.id!);
          final row = byId[v.id]!;
          // Pricing has its own row and version (parent variant first).
          final rowChanged = !_variantUnchanged(row, v);
          if (!rowChanged) {
            if (await _syncPricing(row.id, v.pricing, now)) changed = true;
            continue;
          }
          final n =
              await (_db.update(_db.productVariants)..where(
                    (t) => t.id.equals(row.id) & t.version.equals(row.version),
                  ))
                  .write(
                    _variantValues(v).copyWith(
                      version: Value(row.version + 1),
                      updatedAtUtc: Value(now),
                    ),
                  );
          if (n != 1) {
            throw const ProductException(ProductErrorCode.staleVersion);
          }
          await _recordVariant(row.id, SyncOperationType.update);
          await _syncPricing(row.id, v.pricing, now);
          changed = true;
        }
        for (final row in current.where((r) => !keptIds.contains(r.id))) {
          await _tombstoneVariant(row, now);
          changed = true;
        }

        // 3. Photo.
        final active = await _activePhoto(productId);
        switch (photo) {
          case KeepPhoto():
            break;
          case RemovePhoto():
            if (active != null) {
              await _retirePhoto(active, 'removed', now);
              (retiredPhotoId, retiredPhotoPath) = (
                active.id,
                active.relativePath,
              );
              changed = true;
            }
          case ReplacePhoto(:final staged):
            if (active != null) {
              await _retirePhoto(active, 'replaced', now);
              (retiredPhotoId, retiredPhotoPath) = (
                active.id,
                active.relativePath,
              );
            }
            await _insertPhoto(productId, staged, now);
            changed = true;
        }

        if (changed) await _db.rebuildSearchText(productId: productId);
      });
    } on Object catch (e, st) {
      if (photo case ReplacePhoto(:final staged)) {
        await _photos?.delete(staged.relativePath);
      }
      Error.throwWithStackTrace(_translate(e), st);
    }

    // After commit: the old file may go only if no pending operation still
    // describes it (a future upload would need it).
    if (retiredPhotoId != null && !await _sync.hasPendingFor(retiredPhotoId!)) {
      await _photos?.delete(retiredPhotoPath!);
    }
    return changed;
  }

  Future<void> _delete(String productId, {required int expectedVersion}) async {
    final now = _now();
    ProductPhoto? retired;
    await _db.transaction(() async {
      final existing = await _activeProduct(productId);
      if (existing == null) {
        throw const ProductException(ProductErrorCode.notFound);
      }
      if (existing.version != expectedVersion) {
        throw const ProductException(ProductErrorCode.staleVersion);
      }
      if (await _dependents.stockOfProduct(productId) > 0) {
        throw const ProductException(ProductErrorCode.hasStock);
      }
      await _dependents.retireInventoryForProduct(productId, now);
      // Children first, so a future server never sees orphans: add-on links
      // of this product, then each variant's dependents and the variant.
      await _dependents.retireForProduct(productId, now);
      for (final row in await _activeVariants(productId)) {
        await _tombstoneVariant(row, now);
      }
      final photo = await _activePhoto(productId);
      if (photo != null) {
        await _retirePhoto(photo, 'removed', now);
        retired = photo;
      }
      await _bumpProduct(
        productId,
        expectedVersion,
        ProductsCompanion(deletedAtUtc: Value(now)),
        now,
        operationType: SyncOperationType.delete,
      );
    });
    final r = retired;
    if (r != null && !await _sync.hasPendingFor(r.id)) {
      await _photos?.delete(r.relativePath);
    }
  }

  @override
  Future<String> suggestSku(String name) async {
    final letters = SearchText.normalize(name)
        .toUpperCase()
        .replaceAll(RegExp('[^A-Z0-9]'), '');
    final base = letters.isEmpty
        ? 'ITEM'
        : letters.substring(0, letters.length.clamp(0, 8));
    final used =
        (await (_db.selectOnly(_db.products)
                  ..addColumns([_db.products.sku])
                  ..where(
                    _db.products.storeId.equals(_identity.storeId) &
                        _db.products.sku.like('$base-%'),
                  ))
                .get())
            .map((r) => r.read(_db.products.sku))
            .toSet();
    for (var i = 1; ; i++) {
      final candidate = '$base-${i.toString().padLeft(3, '0')}';
      if (!used.contains(candidate)) return candidate;
    }
  }

  // -------------------------------------------------------------- helpers

  ProductInput _validate(ProductInput p) {
    final name = ProductNormalizer.name(p.name);
    if (name.isEmpty) throw const ProductException(ProductErrorCode.blankName);
    if (name.length > ProductNormalizer.maxNameLength) {
      throw const ProductException(ProductErrorCode.nameTooLong);
    }
    // Empty = assign the next automatic code (create) or keep the
    // current one (update). Sellers never type a code.
    final sku = ProductNormalizer.sku(p.sku);
    if (sku.length > ProductNormalizer.maxSkuLength) {
      throw const ProductException(ProductErrorCode.skuTooLong);
    }
    if (p.variants.isEmpty) {
      throw const ProductException(ProductErrorCode.noVariants);
    }
    final seenBarcodes = <String>{};
    final variants = <VariantInput>[];
    for (final (i, v) in p.variants.indexed) {
      ProductException err(ProductErrorCode c) =>
          ProductException(c, variantIndex: i);
      final label = ProductNormalizer.name(v.label);
      if (label.isEmpty) throw err(ProductErrorCode.blankLabel);
      if (label.length > ProductNormalizer.maxLabelLength) {
        throw err(ProductErrorCode.labelTooLong);
      }
      if (v.baseQuantity <= 0 || v.baseQuantity > maxBaseQuantity) {
        throw err(ProductErrorCode.invalidQuantity);
      }
      if (v.sellingPriceCentavos < 0) throw err(ProductErrorCode.negativePrice);
      if (v.sellingPriceCentavos > maxCentavos) {
        throw err(ProductErrorCode.priceTooLarge);
      }
      final barcode = ProductNormalizer.barcode(v.barcode);
      if (barcode != null) {
        if (barcode.length > ProductNormalizer.maxBarcodeLength) {
          throw err(ProductErrorCode.barcodeTooLong);
        }
        final forms = BarcodeCodes.forms(barcode);
        if (forms.any(seenBarcodes.contains)) {
          throw err(ProductErrorCode.duplicateBarcodeInForm);
        }
        seenBarcodes.addAll(forms);
      }
      if ((v.id == null) != (v.expectedVersion == null)) {
        throw err(ProductErrorCode.invalidVariant);
      }
      final cost = v.cost;
      if (cost != null) {
        try {
          cost.exactCost(v.baseQuantity);
        } on PricingException catch (e) {
          throw err(
            e.code == PricingError.portionExceedsBulk
                ? ProductErrorCode.portionExceedsBulk
                : ProductErrorCode.invalidCost,
          );
        }
      }
      // Services and charges are priced by a pricing rule; merchandise is
      // not. (A charge is a fixed or per-quantity fee line.)
      final pricing = v.pricing;
      if ((p.kind == SellableKind.merchandise) != (pricing == null)) {
        throw err(ProductErrorCode.invalidPricing);
      }
      if (pricing != null) {
        // Unit existence is checked against the store in the transaction.
        if (pricing.mode.needsUnit != (pricing.unitId != null)) {
          throw err(ProductErrorCode.invalidUnit);
        }
        try {
          // Bounds only here; the unit is checked in _checkPricingUnits.
          ServicePricingConfig(
            mode: ServicePricingMode.manual,
            manualMinCentavos: pricing.manualMinCentavos,
            manualMaxCentavos: pricing.manualMaxCentavos,
          ).validate();
        } on ServicePricingException {
          throw err(ProductErrorCode.invalidPricing);
        }
        if (p.kind == SellableKind.charge &&
            pricing.mode == ServicePricingMode.perDuration) {
          throw err(ProductErrorCode.invalidPricing);
        }
      }
      variants.add(
        VariantInput(
          id: v.id,
          expectedVersion: v.expectedVersion,
          label: label,
          baseQuantity: v.baseQuantity,
          sellingPriceCentavos: v.sellingPriceCentavos,
          barcode: barcode,
          cost: cost,
          pricing: pricing,
        ),
      );
    }
    if ((p.kind == SellableKind.charge) != (p.chargeClass != null)) {
      throw const ProductException(ProductErrorCode.invalidChargeClass);
    }
    return ProductInput(
      name: name,
      alias: ProductNormalizer.optionalText(p.alias),
      sku: sku,
      categoryId: p.categoryId,
      baseUnit: p.baseUnit,
      variants: variants,
      kind: p.kind,
      stockPolicy: p.stockPolicy ?? StockPolicy.defaultFor(p.kind),
      chargeClass: p.chargeClass,
    );
  }

  /// Pricing units must be active units of this store with the right
  /// dimension (count for per-quantity, time for per-duration).
  Future<void> _checkPricingUnits(List<VariantInput> variants) async {
    for (final (i, v) in variants.indexed) {
      final pricing = v.pricing;
      final unitId = pricing?.unitId;
      if (pricing == null || unitId == null) continue;
      final unit =
          await (_db.select(_db.unitDefinitions)..where(
                (u) =>
                    u.id.equals(unitId) &
                    u.storeId.equals(_identity.storeId) &
                    u.deletedAtUtc.isNull(),
              ))
              .getSingleOrNull();
      if (unit == null ||
          UnitDimension.fromCode(unit.dimension) !=
              pricing.mode.unitDimension) {
        throw ProductException(ProductErrorCode.invalidUnit, variantIndex: i);
      }
    }
  }

  /// Makes the variant's pricing row match [pricing] (insert, update,
  /// tombstone or nothing). Returns true when something was written.
  Future<bool> _syncPricing(
    String variantId,
    ServicePricingConfig? pricing,
    int now,
  ) async {
    final row = await (_db.select(
      _db.servicePricing,
    )..where((s) => s.variantId.equals(variantId))).getSingleOrNull();
    final active = row != null && row.deletedAtUtc == null ? row : null;
    if (_pricingOf(active) == pricing) return false;
    final String op;
    if (pricing == null) {
      await (_db.update(
        _db.servicePricing,
      )..where((s) => s.variantId.equals(variantId))).write(
        ServicePricingCompanion(
          deletedAtUtc: Value(now),
          updatedAtUtc: Value(now),
          version: Value(row!.version + 1),
        ),
      );
      op = SyncOperationType.delete;
    } else {
      final values = ServicePricingCompanion(
        mode: Value(pricing.mode.code),
        unitId: Value(pricing.unitId),
        manualMinCentavos: Value(pricing.manualMinCentavos),
        manualMaxCentavos: Value(pricing.manualMaxCentavos),
        updatedAtUtc: Value(now),
        deletedAtUtc: const Value(null),
      );
      if (row == null) {
        await _db
            .into(_db.servicePricing)
            .insert(
              values.copyWith(
                variantId: Value(variantId),
                storeId: Value(_identity.storeId),
                createdAtUtc: Value(now),
                version: const Value(1),
              ),
            );
        op = SyncOperationType.create;
      } else {
        await (_db.update(_db.servicePricing)
              ..where((s) => s.variantId.equals(variantId)))
            .write(values.copyWith(version: Value(row.version + 1)));
        op = SyncOperationType.update;
      }
    }
    await _sync.record(
      entityType: SyncEntityType.servicePricing,
      entityId: variantId,
      operationType: op,
      payload: servicePricingPayload(
        await (_db.select(
          _db.servicePricing,
        )..where((s) => s.variantId.equals(variantId))).getSingle(),
      ),
    );
    return true;
  }

  Future<void> _checkCategory(String? categoryId) async {
    if (categoryId == null) return;
    final c =
        await (_db.select(_db.categories)..where(
              (c) =>
                  c.id.equals(categoryId) &
                  c.storeId.equals(_identity.storeId) &
                  c.deletedAtUtc.isNull(),
            ))
            .getSingleOrNull();
    if (c == null) {
      throw const ProductException(ProductErrorCode.invalidCategory);
    }
  }

  /// The next automatic product code (`TK-000001`, …) for this store,
  /// chosen inside the create transaction under the write lock.
  ///
  /// It continues after the highest `TK-` code ever assigned in the store,
  /// deleted products included, so a code is never reused; any code still
  /// taken (for example a hand-typed one) is skipped. The unique
  /// `(store_id, sku)` index is the final guard. Codes are labels for
  /// people only: the product UUID stays the identity, also for any future
  /// multi-device sync, where codes from two phones may need a prefix.
  Future<String> _nextProductCode() async {
    final row = await _db
        .customSelect(
          'SELECT COALESCE(MAX(CAST(SUBSTR(sku, 4) AS INTEGER)), 0) AS n '
          "FROM products WHERE store_id = ? AND sku GLOB 'TK-[0-9]*' "
          "AND SUBSTR(sku, 4) NOT GLOB '*[^0-9]*' AND LENGTH(sku) <= 12",
          variables: [Variable.withString(_identity.storeId)],
          readsFrom: {_db.products},
        )
        .getSingle();
    for (var n = row.read<int>('n') + 1; ; n++) {
      final code = ProductNormalizer.productCode(n);
      final taken =
          await (_db.select(_db.products)..where(
                (p) => p.storeId.equals(_identity.storeId) & p.sku.equals(code),
              ))
              .getSingleOrNull();
      if (taken == null) return code;
    }
  }

  /// SKUs stay reserved after deletion (never silently reused).
  Future<void> _checkSkuFree(
    String sku, {
    required String? exceptProductId,
  }) async {
    final q = _db.select(_db.products)
      ..where(
        (p) =>
            p.storeId.equals(_identity.storeId) &
            p.sku.equals(sku) &
            (exceptProductId == null
                ? const Constant(true)
                : p.id.equals(exceptProductId).not()),
      );
    if (await q.getSingleOrNull() != null) {
      throw const ProductException(ProductErrorCode.duplicateSku);
    }
  }

  /// Barcodes stay reserved by deleted variants too, matching the unique
  /// index. A row may keep its own barcode.
  Future<void> _checkBarcodesFree(List<VariantInput> variants) async {
    for (final (i, v) in variants.indexed) {
      final barcode = v.barcode;
      if (barcode == null) continue;
      // The UPC-A/EAN-13 equivalent counts as the same physical barcode.
      final holders =
          await (_db.select(_db.productVariants)..where(
                (t) =>
                    t.storeId.equals(_identity.storeId) &
                    t.barcode.isIn(BarcodeCodes.forms(barcode)),
              ))
              .get();
      if (holders.any((h) => h.id != v.id)) {
        throw ProductException(
          ProductErrorCode.duplicateBarcode,
          variantIndex: i,
        );
      }
    }
  }

  bool _variantUnchanged(ProductVariant row, VariantInput v) =>
      row.label == v.label &&
      row.baseQuantity == v.baseQuantity &&
      row.sellingPriceCentavos == v.sellingPriceCentavos &&
      row.barcode == v.barcode &&
      _costOf(row) == v.cost;

  ProductVariantsCompanion _variantValues(VariantInput v) {
    final c = v.cost;
    return ProductVariantsCompanion(
      label: Value(v.label),
      baseQuantity: Value(v.baseQuantity),
      sellingPriceCentavos: Value(v.sellingPriceCentavos),
      barcode: Value(v.barcode),
      costMode: Value(c?.mode.code),
      unitCostCentavos: Value(c?.unitCostCentavos),
      bulkCostCentavos: Value(c?.bulkCostCentavos),
      bulkQuantity: Value(c?.bulkQuantity),
      packagingCostCentavos: Value(c?.packagingCostCentavos),
    );
  }

  ProductVariantsCompanion _newVariantRow(
    String id,
    String productId,
    VariantInput v,
    int now,
  ) => _variantValues(v).copyWith(
    id: Value(id),
    storeId: Value(_identity.storeId),
    productId: Value(productId),
    createdAtUtc: Value(now),
    updatedAtUtc: Value(now),
    version: const Value(1),
  );

  Future<void> _bumpProduct(
    String productId,
    int expectedVersion,
    ProductsCompanion values,
    int now, {
    String operationType = SyncOperationType.update,
  }) async {
    final n =
        await (_db.update(_db.products)..where(
              (p) => p.id.equals(productId) & p.version.equals(expectedVersion),
            ))
            .write(
              values.copyWith(
                version: Value(expectedVersion + 1),
                updatedAtUtc: Value(now),
              ),
            );
    if (n != 1) throw const ProductException(ProductErrorCode.staleVersion);
    await _sync.record(
      entityType: SyncEntityType.product,
      entityId: productId,
      operationType: operationType,
      payload: productPayload(await _productById(productId)),
    );
  }

  Future<void> _tombstoneVariant(ProductVariant row, int now) async {
    // Links, deposits, favorites and pricing that point at it go first.
    await _dependents.retireForVariant(row.id, now);
    final n =
        await (_db.update(_db.productVariants)..where(
              (t) => t.id.equals(row.id) & t.version.equals(row.version),
            ))
            .write(
              ProductVariantsCompanion(
                deletedAtUtc: Value(now),
                updatedAtUtc: Value(now),
                version: Value(row.version + 1),
              ),
            );
    if (n != 1) throw const ProductException(ProductErrorCode.staleVersion);
    await _recordVariant(row.id, SyncOperationType.delete);
  }

  Future<void> _insertPhoto(String productId, StagedPhoto s, int now) async {
    await _db
        .into(_db.productPhotos)
        .insert(
          ProductPhotosCompanion.insert(
            id: s.id,
            storeId: _identity.storeId,
            productId: productId,
            relativePath: s.relativePath,
            mimeType: s.mimeType,
            sizeBytes: s.sizeBytes,
            sha256: s.sha256,
            status: 'active',
            createdAtUtc: now,
            updatedAtUtc: now,
            version: 1,
          ),
        );
    await _recordPhoto(s.id, SyncOperationType.create);
  }

  Future<void> _retirePhoto(ProductPhoto photo, String status, int now) async {
    await (_db.update(
      _db.productPhotos,
    )..where((t) => t.id.equals(photo.id))).write(
      ProductPhotosCompanion(
        status: Value(status),
        deletedAtUtc: Value(now),
        updatedAtUtc: Value(now),
        version: Value(photo.version + 1),
      ),
    );
    await _recordPhoto(photo.id, SyncOperationType.delete);
  }

  Future<Product> _productById(String id) =>
      (_db.select(_db.products)..where((p) => p.id.equals(id))).getSingle();

  Future<void> _recordVariant(String id, String op) async {
    if (!_sync.enabled) return;
    final v = await (_db.select(
      _db.productVariants,
    )..where((t) => t.id.equals(id))).getSingle();
    await _sync.record(
      entityType: SyncEntityType.productVariant,
      entityId: id,
      operationType: op,
      payload: {
        'id': v.id,
        'storeId': v.storeId,
        'productId': v.productId,
        'label': v.label,
        'baseQuantity': v.baseQuantity,
        'sellingPriceCentavos': v.sellingPriceCentavos,
        'barcode': v.barcode,
        'costMode': v.costMode,
        'unitCostCentavos': v.unitCostCentavos,
        'bulkCostCentavos': v.bulkCostCentavos,
        'bulkQuantity': v.bulkQuantity,
        'packagingCostCentavos': v.packagingCostCentavos,
        'createdAtUtc': v.createdAtUtc,
        'updatedAtUtc': v.updatedAtUtc,
        'version': v.version,
        'deletedAtUtc': v.deletedAtUtc,
      },
    );
  }

  Future<void> _recordPhoto(String id, String op) async {
    if (!_sync.enabled) return;
    final ph = await (_db.select(
      _db.productPhotos,
    )..where((t) => t.id.equals(id))).getSingle();
    await _sync.record(
      entityType: SyncEntityType.productPhoto,
      entityId: id,
      operationType: op,
      // Metadata only: no image bytes, no absolute path.
      payload: {
        'id': ph.id,
        'storeId': ph.storeId,
        'productId': ph.productId,
        'fileName': ph.relativePath,
        'mimeType': ph.mimeType,
        'sizeBytes': ph.sizeBytes,
        'sha256': ph.sha256,
        'status': ph.status,
        'createdAtUtc': ph.createdAtUtc,
        'updatedAtUtc': ph.updatedAtUtc,
        'version': ph.version,
        'deletedAtUtc': ph.deletedAtUtc,
      },
    );
  }

  /// Maps a late UNIQUE violation (a race the pre-checks missed) to a
  /// friendly code; other errors pass through unchanged.
  static Object _translate(Object e) {
    if (e is SqliteException && e.extendedResultCode == 2067) {
      final m = e.message;
      if (m.contains('products.sku')) {
        return const ProductException(ProductErrorCode.duplicateSku);
      }
      if (m.contains('barcode')) {
        return const ProductException(ProductErrorCode.duplicateBarcode);
      }
    }
    return e;
  }
}
