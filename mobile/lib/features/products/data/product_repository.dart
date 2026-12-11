import 'package:drift/drift.dart';
import 'package:sqlite3/common.dart' show SqliteException;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/write_lock.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';
import '../../../core/text/search_text.dart';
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

abstract interface class ProductRepository {
  /// Reactive, store-scoped search across folded name, aliases, SKU and
  /// barcodes. An empty query returns the whole active catalog.
  Stream<List<ProductPriceView>> watchPriceViews(
    String query, {
    CategoryFilter filter = CategoryFilter.all,
  });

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

  int _now() => _clock().toUtc().millisecondsSinceEpoch;

  // ---------------------------------------------------------------- reads

  static const _searchSql = r'''
SELECT p.id AS p_id, p.name AS p_name, p.alias AS p_alias, p.sku AS p_sku,
       p.category AS p_legacy, p.category_id AS p_category_id,
       c.name AS c_name, p.base_unit AS p_base_unit,
       ph.relative_path AS ph_path,
       v.id AS v_id, v.label AS v_label, v.base_quantity AS v_qty,
       v.selling_price_centavos AS v_price, v.barcode AS v_barcode
FROM products p
JOIN product_variants v
  ON v.product_id = p.id AND v.store_id = p.store_id AND v.deleted_at_utc IS NULL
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
ORDER BY lower(p.name), p.id, v.base_quantity, v.id
''';

  @override
  Stream<List<ProductPriceView>> watchPriceViews(
    String query, {
    CategoryFilter filter = CategoryFilter.all,
  }) {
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
          ],
          readsFrom: {
            _db.products,
            _db.productVariants,
            _db.categories,
            _db.productPhotos,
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
          ),
      ],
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
          ]),
        )
        .asyncMap((_) => getProduct(productId));
  }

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
    );

    try {
      await _db.transaction(() async {
        await _checkCategory(input.categoryId);
        await _checkSkuFree(input.sku, exceptProductId: null);
        await _checkBarcodesFree(input.variants);
        await _db.into(_db.products).insert(productRow);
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
        await _checkSkuFree(clean.sku, exceptProductId: productId);
        await _checkBarcodesFree(clean.variants);

        // 1. Product row (parent first).
        final productChanged =
            existing.name != clean.name ||
            existing.alias != clean.alias ||
            existing.sku != clean.sku ||
            existing.categoryId != clean.categoryId ||
            existing.baseUnit != clean.baseUnit.code;
        if (productChanged) {
          await _bumpProduct(
            productId,
            expectedVersion,
            ProductsCompanion(
              name: Value(clean.name),
              alias: Value(clean.alias),
              sku: Value(clean.sku),
              categoryId: Value(clean.categoryId),
              baseUnit: Value(clean.baseUnit.code),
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
            changed = true;
            continue;
          }
          keptIds.add(v.id!);
          final row = byId[v.id]!;
          if (_variantUnchanged(row, v)) continue;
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
      // Children first, so a future server never sees orphans.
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
    final sku = ProductNormalizer.sku(p.sku);
    if (sku.isEmpty) throw const ProductException(ProductErrorCode.blankSku);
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
        if (!seenBarcodes.add(barcode)) {
          throw err(ProductErrorCode.duplicateBarcodeInForm);
        }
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
      variants.add(
        VariantInput(
          id: v.id,
          expectedVersion: v.expectedVersion,
          label: label,
          baseQuantity: v.baseQuantity,
          sellingPriceCentavos: v.sellingPriceCentavos,
          barcode: barcode,
          cost: cost,
        ),
      );
    }
    return ProductInput(
      name: name,
      alias: ProductNormalizer.optionalText(p.alias),
      sku: sku,
      categoryId: p.categoryId,
      baseUnit: p.baseUnit,
      variants: variants,
    );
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
      final holder =
          await (_db.select(_db.productVariants)..where(
                (t) =>
                    t.storeId.equals(_identity.storeId) &
                    t.barcode.equals(barcode),
              ))
              .getSingleOrNull();
      if (holder != null && holder.id != v.id) {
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
