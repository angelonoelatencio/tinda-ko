import 'package:drift/drift.dart';

import '../text/search_text.dart';
import 'standard_units.dart';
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
    UnitDefinitions,
    ServicePricing,
    AddonLinks,
    DepositRules,
    Favorites,
    FinancialServices,
    FeeTiers,
    InventoryItems,
    InventoryVariantMaps,
    InventoryBalances,
    InventoryDocuments,
    InventoryMovements,
    InventoryContainerLinks,
    InventorySupplyLinks,
    Sales,
    SaleLines,
    DepositRefunds,
    SaleReversals,
    SalePayments,
    DepositEvents,
    SaleDrafts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Current schema. Bump only together with an explicit step in [migration]
  /// and a `drift_schemas/drift_schema_vN.json` export.
  static const currentSchemaVersion = 6;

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
        if (from < 3) await _migrateV2ToV3(m);
        if (from < 4) await _migrateV3ToV4(m);
        if (from < 5) await _migrateV4ToV5(m);
        if (from < 6) await _migrateV5ToV6(m);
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
        // The rebuild uses the *current* table definition, so columns added
        // by later versions are created here too (with their defaults);
        // later steps then skip them (see [_addMissingColumn]).
        newColumns: [
          products.categoryId,
          products.searchText,
          products.kind,
          products.stockPolicy,
          products.chargeClass,
        ],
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

  /// v2 → v3: sellable classification, units, service pricing, add-ons,
  /// deposits, favorites and financial-service fee configuration.
  ///
  /// Purely additive. Existing products become `merchandise` with the
  /// `tracked` stock policy (metadata only; no stock is created). Standard
  /// units are inserted per store with deterministic IDs. No outbox rows:
  /// no existing business record changes meaning, and reference units are
  /// derivable by any future server.
  Future<void> _migrateV2ToV3(Migrator m) async {
    for (final c in [
      products.kind,
      products.stockPolicy,
      products.chargeClass,
    ]) {
      await _addMissingColumn(m, products, c);
    }
    await m.createIndex(
      Index(
        'ux_variants_id_store',
        'CREATE UNIQUE INDEX ux_variants_id_store '
            'ON product_variants (id, store_id)',
      ),
    );
    for (final table in <TableInfo>[
      unitDefinitions,
      servicePricing,
      addonLinks,
      depositRules,
      favorites,
      financialServices,
      feeTiers,
    ]) {
      await m.createTable(table);
    }
    for (final index in _v3Indexes) {
      await m.createIndex(index);
    }
    final stores = await customSelect('SELECT id, created_at_utc FROM stores')
        .get();
    for (final s in stores) {
      await ensureStandardUnits(
        s.read<String>('id'),
        s.read<int>('created_at_utc'),
      );
    }
  }

  static final _v3Indexes = [
    Index(
      'ix_units_store',
      'CREATE INDEX ix_units_store ON unit_definitions (store_id)',
    ),
    Index(
      'ux_units_store_code',
      'CREATE UNIQUE INDEX ux_units_store_code '
          'ON unit_definitions (store_id, code) WHERE code IS NOT NULL',
    ),
    Index(
      'ux_units_store_label',
      'CREATE UNIQUE INDEX ux_units_store_label '
          'ON unit_definitions (store_id, normalized_label) '
          'WHERE normalized_label IS NOT NULL AND deleted_at_utc IS NULL',
    ),
    Index(
      'ix_service_pricing_unit',
      'CREATE INDEX ix_service_pricing_unit ON service_pricing (unit_id)',
    ),
    Index(
      'ix_addons_parent',
      'CREATE INDEX ix_addons_parent ON addon_links (parent_product_id)',
    ),
    Index(
      'ix_addons_target',
      'CREATE INDEX ix_addons_target ON addon_links (addon_variant_id)',
    ),
    Index(
      'ux_addons_active',
      'CREATE UNIQUE INDEX ux_addons_active '
          "ON addon_links (parent_product_id, COALESCE(parent_variant_id, ''), "
          'addon_variant_id) WHERE deleted_at_utc IS NULL',
    ),
    Index(
      'ux_deposits_active_variant',
      'CREATE UNIQUE INDEX ux_deposits_active_variant '
          'ON deposit_rules (variant_id) WHERE deleted_at_utc IS NULL',
    ),
    Index(
      'ix_favorites_store_order',
      'CREATE INDEX ix_favorites_store_order '
          'ON favorites (store_id, sort_order)',
    ),
    Index(
      'ux_favorites_active_variant',
      'CREATE UNIQUE INDEX ux_favorites_active_variant '
          'ON favorites (store_id, variant_id) WHERE deleted_at_utc IS NULL',
    ),
    Index(
      'ix_fin_services_store',
      'CREATE INDEX ix_fin_services_store ON financial_services (store_id)',
    ),
    Index(
      'ix_fee_tiers_service',
      'CREATE INDEX ix_fee_tiers_service ON fee_tiers (service_id)',
    ),
  ];

  /// v3 → v4: scanner sound, volume and vibration preferences. Additive
  /// columns with defaults (sound and vibration on, volume 80).
  Future<void> _migrateV3ToV4(Migrator m) async {
    for (final c in [
      appSettings.scanSoundEnabled,
      appSettings.scanVolume,
      appSettings.scanVibrationEnabled,
    ]) {
      await _addMissingColumn(m, appSettings, c);
    }
  }

  /// v4 → v5: inventory (pools, size maps, cached balances, append-only
  /// documents and movements, container and supply links).
  ///
  /// Purely additive and seeds nothing: every existing product starts with
  /// **no opening balance recorded** (not zero), and no pool is created
  /// until the owner chooses shared or separate stock.
  Future<void> _migrateV4ToV5(Migrator m) async {
    for (final table in <TableInfo>[
      inventoryItems,
      inventoryVariantMaps,
      inventoryBalances,
      inventoryDocuments,
      inventoryMovements,
      inventoryContainerLinks,
      inventorySupplyLinks,
    ]) {
      await m.createTable(table);
    }
    for (final entity in allSchemaEntities) {
      if (entity is Index && entity.entityName.contains('_inv_')) {
        await m.createIndex(entity);
      }
    }
  }

  /// v5 → v6: point of sale (sales, lines, payments, deposit refunds and
  /// liability events, reversals, the local cart draft) and two new
  /// inventory document types, `sale` and `deposit_refund`.
  ///
  /// New tables are created empty: no sale, payment or opening deposit
  /// liability is invented. The `doc_type` CHECK of `inventory_documents`
  /// cannot be altered in place, so the table is rebuilt with Drift's
  /// supported copy-and-rename (same rows, IDs, sequences, payload hashes
  /// and self references; its indexes are re-created). FK enforcement is
  /// off during upgrades and `foreign_key_check` runs afterwards.
  Future<void> _migrateV5ToV6(Migrator m) async {
    await m.alterTable(TableMigration(inventoryDocuments));
    for (final table in <TableInfo>[
      sales,
      saleLines,
      depositRefunds,
      saleReversals,
      salePayments,
      depositEvents,
      saleDrafts,
    ]) {
      await m.createTable(table);
    }
    for (final index in allSchemaEntities.whereType<Index>()) {
      if (_v6IndexPrefixes.any(index.entityName.contains)) {
        await m.createIndex(index);
      }
    }
  }

  static const _v6IndexPrefixes = [
    '_sales_',
    '_sale_lines_',
    '_refunds_',
    '_reversals_',
    '_payments_',
    '_deposit_events_',
    '_sale_drafts_',
  ];

  /// Adds [column] unless an earlier step's table rebuild already did.
  Future<void> _addMissingColumn(
    Migrator m,
    TableInfo table,
    GeneratedColumn column,
  ) async {
    final existing = await customSelect(
      'SELECT 1 FROM pragma_table_info(?) WHERE name = ?',
      variables: [
        Variable.withString(table.actualTableName),
        Variable.withString(column.name),
      ],
    ).get();
    if (existing.isEmpty) await m.addColumn(table, column);
  }

  /// Inserts the standard units for [storeId] if missing (idempotent).
  Future<void> ensureStandardUnits(String storeId, int nowUtc) async {
    for (final (sql, args) in StandardUnits.insertStatements(storeId, nowUtc)) {
      await customInsert(
        sql,
        variables: [
          for (final a in args)
            a is int ? Variable.withInt(a) : Variable.withString(a as String),
        ],
        updates: {unitDefinitions},
      );
    }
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
