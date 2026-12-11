import 'package:drift/drift.dart';

import '../text/search_text.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Thrown when a database file was written by a newer app version, or by a
/// schema this build has no explicit migration for. The file is left as-is.
class UnsupportedSchemaException implements Exception {
  UnsupportedSchemaException(this.from, this.to);
  final int from;
  final int to;

  @override
  String toString() =>
      'UnsupportedSchemaException: no migration from schema v$from to v$to. '
      'The database was not changed.';
}

@DriftDatabase(
  tables: [
    Stores,
    Devices,
    AppSettings,
    Categories,
    Products,
    ProductVariants,
    ProductPhotos,
    SyncOutbox,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Current schema. Bump only together with an explicit step in [migration]
  /// and a `drift_schemas/drift_schema_vN.json` export.
  static const currentSchemaVersion = 2;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Explicit, non-destructive migrations only. There is deliberately no
      // "drop and recreate" fallback: that would erase a store's records.
      if (from < 1 || to > currentSchemaVersion || from > to) {
        throw UnsupportedSchemaException(from, to);
      }
      // FK enforcement is enabled in beforeOpen, i.e. after migrations; keep
      // it off explicitly while tables are rebuilt, then verify below.
      await customStatement('PRAGMA foreign_keys = OFF');
      await transaction(() async {
        if (from < 2) await _migrateV1ToV2(m);
      });
      final violations = await customSelect('PRAGMA foreign_key_check').get();
      if (violations.isNotEmpty) {
        throw StateError(
          'Migration v$from→v$to produced ${violations.length} '
          'foreign key violation(s); the upgrade was rolled back.',
        );
      }
    },
    beforeOpen: (details) async {
      // A file from a newer app version: refuse rather than guess.
      final before = details.versionBefore;
      if (before != null && before > currentSchemaVersion) {
        throw UnsupportedSchemaException(before, currentSchemaVersion);
      }
      // SQLite disables FK enforcement per connection by default.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// v1 → v2: categories, photos, pricing metadata, store setup flag,
  /// outbox ordering and a Unicode-folded product search key.
  ///
  /// Backfills only deterministic values. Unknown costs stay NULL; the v1
  /// free-text `products.category` is kept untouched for owner review.
  /// Writes no outbox rows: no business record changes meaning.
  Future<void> _migrateV1ToV2(Migrator m) async {
    // Stores: version/updated/setup flag.
    await m.addColumn(stores, stores.version);
    await m.addColumn(stores, stores.updatedAtUtc);
    await m.addColumn(stores, stores.setupCompletedAtUtc);
    // A demo store needs no setup. A v1 real store only ever had the
    // default name, so the owner is asked to confirm it once.
    await customStatement(
      'UPDATE stores SET updated_at_utc = created_at_utc, '
      'setup_completed_at_utc = CASE WHEN is_demo = 1 '
      'THEN created_at_utc ELSE NULL END',
    );

    await m.addColumn(appSettings, appSettings.lastBackupAtUtc);
    await m.addColumn(appSettings, appSettings.lastBackupFileName);

    await m.createTable(categories);
    await m.createIndex(
      Index(
        'ix_categories_store',
        'CREATE INDEX ix_categories_store ON categories (store_id)',
      ),
    );
    await m.createIndex(
      Index(
        'ux_categories_store_name',
        'CREATE UNIQUE INDEX ux_categories_store_name ON categories '
            '(store_id, normalized_name) WHERE deleted_at_utc IS NULL',
      ),
    );

    // Products: a table-level composite FK cannot be added with ALTER
    // TABLE, so rebuild (Drift copies rows and re-creates existing indexes).
    await m.alterTable(
      TableMigration(
        products,
        newColumns: [products.categoryId, products.searchText],
      ),
    );
    await m.createIndex(
      Index(
        'ix_products_store_category',
        'CREATE INDEX ix_products_store_category '
            'ON products (store_id, category_id)',
      ),
    );

    for (final column in [
      productVariants.costMode,
      productVariants.unitCostCentavos,
      productVariants.bulkCostCentavos,
      productVariants.bulkQuantity,
      productVariants.packagingCostCentavos,
    ]) {
      await m.addColumn(productVariants, column);
    }

    await m.createTable(productPhotos);
    await m.createIndex(
      Index(
        'ix_photos_product',
        'CREATE INDEX ix_photos_product ON product_photos (product_id)',
      ),
    );
    await m.createIndex(
      Index(
        'ux_photos_active_product',
        'CREATE UNIQUE INDEX ux_photos_active_product '
            "ON product_photos (product_id) WHERE status = 'active'",
      ),
    );

    // Outbox: explicit write order, preserving v1 insertion order.
    await m.addColumn(syncOutbox, syncOutbox.sequence);
    await customStatement(
      'UPDATE sync_outbox SET sequence = (SELECT r.rn FROM '
      '(SELECT operation_id, ROW_NUMBER() OVER '
      '(ORDER BY created_at_utc, rowid) AS rn FROM sync_outbox) r '
      'WHERE r.operation_id = sync_outbox.operation_id)',
    );
    await m.createIndex(
      Index(
        'ux_outbox_sequence',
        'CREATE UNIQUE INDEX ux_outbox_sequence ON sync_outbox (sequence)',
      ),
    );

    await rebuildSearchText();
  }

  /// Recomputes `products.search_text` for every product. Derived data only.
  Future<void> rebuildSearchText({String? productId}) async {
    final rows = await customSelect(
      'SELECT p.id, p.name, p.alias, p.sku, '
      '(SELECT group_concat(v.barcode, \' \') FROM product_variants v '
      'WHERE v.product_id = p.id AND v.deleted_at_utc IS NULL '
      'AND v.barcode IS NOT NULL) AS barcodes '
      'FROM products p${productId == null ? '' : ' WHERE p.id = ?'}',
      variables: [if (productId != null) Variable.withString(productId)],
      readsFrom: {products, productVariants},
    ).get();
    for (final r in rows) {
      await customUpdate(
        'UPDATE products SET search_text = ? WHERE id = ?',
        variables: [
          Variable.withString(
            SearchText.buildKey([
              r.read<String>('name'),
              r.readNullable<String>('alias'),
              r.read<String>('sku'),
              r.readNullable<String>('barcodes'),
            ]),
          ),
          Variable.withString(r.read<String>('id')),
        ],
        updates: {products},
      );
    }
  }
}
