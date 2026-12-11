import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/money/centavos.dart';
import '../../../core/sync/outbox_writer.dart';
import '../domain/product_models.dart';

abstract interface class ProductRepository {
  /// Reactive, store-scoped, case-insensitive search across name, alias, SKU
  /// and barcode. An empty query returns the whole active catalog.
  Stream<List<ProductPriceView>> watchPriceViews(String query);

  /// Writes a product and its variants in one transaction. When
  /// [enqueueSync] is true, outbox entries are written in the same
  /// transaction. Only a demo store may skip the outbox.
  Future<String> createProduct(NewProduct product, {bool enqueueSync = true});
}

class DriftProductRepository implements ProductRepository {
  DriftProductRepository(
    this._db,
    this._identity, {
    OutboxWriter? outbox,
    Uuid? uuid,
    DateTime Function()? clock,
  }) : _outbox = outbox ?? OutboxWriter(),
       _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final LocalIdentity _identity;
  final OutboxWriter _outbox;
  final Uuid _uuid;
  final DateTime Function() _clock;

  static const _searchSql = r'''
SELECT p.id AS p_id, p.name AS p_name, p.alias AS p_alias, p.sku AS p_sku,
       p.category AS p_category, p.base_unit AS p_base_unit,
       v.id AS v_id, v.label AS v_label, v.base_quantity AS v_qty,
       v.selling_price_centavos AS v_price, v.barcode AS v_barcode
FROM products p
JOIN product_variants v
  ON v.product_id = p.id AND v.store_id = p.store_id AND v.deleted_at_utc IS NULL
WHERE p.store_id = ?1
  AND p.deleted_at_utc IS NULL
  AND (
    ?2 = ''
    OR lower(p.name) LIKE ?3 ESCAPE '\'
    OR lower(coalesce(p.alias, '')) LIKE ?3 ESCAPE '\'
    OR lower(p.sku) LIKE ?3 ESCAPE '\'
    OR EXISTS (
      SELECT 1 FROM product_variants b
      WHERE b.product_id = p.id AND b.store_id = p.store_id
        AND b.deleted_at_utc IS NULL
        AND lower(b.barcode) LIKE ?3 ESCAPE '\'
    )
  )
ORDER BY lower(p.name), p.id, v.base_quantity, v.id
''';

  @override
  Stream<List<ProductPriceView>> watchPriceViews(String query) {
    final term = query.trim().toLowerCase();
    final pattern = '%${ProductNormalizer.escapeLike(term)}%';

    return _db
        .customSelect(
          _searchSql,
          variables: [
            Variable.withString(_identity.storeId),
            Variable.withString(term),
            Variable.withString(pattern),
          ],
          readsFrom: {_db.products, _db.productVariants},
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
        result.add(
          ProductPriceView(
            productId: productId,
            name: row.read<String>('p_name'),
            alias: row.readNullable<String>('p_alias'),
            sku: row.read<String>('p_sku'),
            category: row.readNullable<String>('p_category'),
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

  @override
  Future<String> createProduct(
    NewProduct product, {
    bool enqueueSync = true,
  }) async {
    if (!enqueueSync && !_identity.isDemo) {
      throw StateError('Real store writes must be recorded in the outbox.');
    }
    _validate(product);

    final now = _clock().toUtc().millisecondsSinceEpoch;
    final productId = _uuid.v4();
    final storeId = _identity.storeId;

    final productRow = ProductsCompanion.insert(
      id: productId,
      storeId: storeId,
      name: product.name.trim(),
      alias: Value(ProductNormalizer.optionalText(product.alias)),
      sku: ProductNormalizer.sku(product.sku),
      category: Value(ProductNormalizer.optionalText(product.category)),
      baseUnit: product.baseUnit.code,
      createdAtUtc: now,
      updatedAtUtc: now,
      version: 1,
    );

    final variantRows = [
      for (final v in product.variants)
        ProductVariantsCompanion.insert(
          id: _uuid.v4(),
          storeId: storeId,
          productId: productId,
          label: v.label.trim(),
          baseQuantity: v.baseQuantity,
          sellingPriceCentavos: v.sellingPriceCentavos,
          barcode: Value(ProductNormalizer.barcode(v.barcode)),
          createdAtUtc: now,
          updatedAtUtc: now,
          version: 1,
        ),
    ];

    await _db.transaction(() async {
      await _db.into(_db.products).insert(productRow);
      for (final row in variantRows) {
        await _db.into(_db.productVariants).insert(row);
      }

      if (!enqueueSync) return;

      await _outbox.enqueue(
        _db,
        storeId: storeId,
        deviceId: _identity.deviceId,
        entityType: SyncEntityType.product,
        entityId: productId,
        operationType: SyncOperationType.create,
        payload: _productPayload(productRow),
      );
      for (final row in variantRows) {
        await _outbox.enqueue(
          _db,
          storeId: storeId,
          deviceId: _identity.deviceId,
          entityType: SyncEntityType.productVariant,
          entityId: row.id.value,
          operationType: SyncOperationType.create,
          payload: _variantPayload(row),
        );
      }
    });

    return productId;
  }

  void _validate(NewProduct product) {
    if (product.name.trim().isEmpty) {
      throw ArgumentError.value(product.name, 'name', 'is required');
    }
    if (ProductNormalizer.sku(product.sku).isEmpty) {
      throw ArgumentError.value(product.sku, 'sku', 'is required');
    }
    if (product.variants.isEmpty) {
      throw ArgumentError.value(product.variants, 'variants', 'is empty');
    }
    for (final v in product.variants) {
      if (v.label.trim().isEmpty) {
        throw ArgumentError.value(v.label, 'label', 'is required');
      }
      if (v.baseQuantity <= 0) {
        throw ArgumentError.value(
          v.baseQuantity,
          'baseQuantity',
          'must be > 0',
        );
      }
      Centavos.validateSellingPrice(v.sellingPriceCentavos);
    }
  }

  Map<String, Object?> _productPayload(ProductsCompanion p) => {
    'id': p.id.value,
    'storeId': p.storeId.value,
    'name': p.name.value,
    'alias': p.alias.value,
    'sku': p.sku.value,
    'category': p.category.value,
    'baseUnit': p.baseUnit.value,
    'createdAtUtc': p.createdAtUtc.value,
    'updatedAtUtc': p.updatedAtUtc.value,
    'version': p.version.value,
  };

  Map<String, Object?> _variantPayload(ProductVariantsCompanion v) => {
    'id': v.id.value,
    'storeId': v.storeId.value,
    'productId': v.productId.value,
    'label': v.label.value,
    'baseQuantity': v.baseQuantity.value,
    'sellingPriceCentavos': v.sellingPriceCentavos.value,
    'barcode': v.barcode.value,
    'createdAtUtc': v.createdAtUtc.value,
    'updatedAtUtc': v.updatedAtUtc.value,
    'version': v.version.value,
  };
}
