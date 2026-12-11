// Drift's column `.check(...)` DSL refers to the column getter itself; the
// generator reads it statically, so this is not real recursion.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

// Conventions (see docs/architecture.md):
// - IDs are UUID v4 strings.
// - Timestamps are UTC epoch milliseconds (`...Utc` columns).
// - Money is integer centavos. Quantities are integer base units
//   (piece, gram or milliliter). No floating point for business values.

/// A store. Exactly one local store per database file.
class Stores extends Table {
  TextColumn get id => text()();

  /// Display name. Set by the owner during first-run setup (v2).
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// True only for the debug demo database. Demo seeding refuses to run
  /// against a store where this is false.
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  IntColumn get createdAtUtc => integer()();

  // ---- Added in schema v2 ----
  IntColumn get version => integer()
      .withDefault(const Constant(1))
      .check(version.isBiggerOrEqualValue(1))();
  IntColumn get updatedAtUtc => integer().nullable()();

  /// When the owner confirmed the store name. NULL = setup still needed.
  /// Demo stores are always considered set up.
  IntColumn get setupCompletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// This phone's identity within a store. Local-only on Day 1.
@TableIndex(name: 'ix_devices_store', columns: {#storeId})
class Devices extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  IntColumn get createdAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Local presentation preferences. One row per store. Local-only.
@DataClassName('AppSettingsRow')
class AppSettings extends Table {
  TextColumn get storeId => text().references(Stores, #id)();

  /// `fil` or `en`.
  TextColumn get locale => text().withDefault(const Constant('fil'))();

  /// `normal`, `large` or `extraLarge`. Multiplies the system font scale.
  TextColumn get textSizePreference =>
      text().withDefault(const Constant('normal'))();

  /// `simple` or `owner`. Presentation only. This is NOT authorization.
  TextColumn get selectedMode => text().withDefault(const Constant('simple'))();

  // ---- Added in schema v2 ----
  /// Last backup the owner exported successfully (local info only).
  IntColumn get lastBackupAtUtc => integer().nullable()();
  TextColumn get lastBackupFileName => text().nullable()();

  // ---- Added in schema v4 ----
  /// Scanner feedback (device preference; not synced). Volume is 0–100.
  BoolColumn get scanSoundEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get scanVolume => integer()
      .withDefault(const Constant(80))
      .check(scanVolume.isBetweenValues(0, 100))();
  BoolColumn get scanVibrationEnabled =>
      boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {storeId};
}

/// Product category (schema v2). Names are unique per store among active
/// (not deleted) categories, compared by [normalizedName].
@TableIndex(name: 'ix_categories_store', columns: {#storeId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_categories_store_name '
  'ON categories (store_id, normalized_name) WHERE deleted_at_utc IS NULL',
)
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// Folded with `SearchText.normalize`; used for uniqueness.
  TextColumn get normalizedName => text()();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    // Target of the composite FK on products (store-consistent category).
    {id, storeId},
  ];
}

@TableIndex(name: 'ix_products_store', columns: {#storeId})
@TableIndex(name: 'ix_products_store_name', columns: {#storeId, #name})
@TableIndex(
  name: 'ix_products_store_category',
  columns: {#storeId, #categoryId},
)
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// Other names, comma-separated, e.g. "Mantika" for Cooking Oil.
  TextColumn get alias => text().nullable()();

  /// Normalized to trimmed upper case; unique within a store, including
  /// soft-deleted products (identifiers are never silently reused).
  TextColumn get sku => text().withLength(min: 1, max: 64)();

  /// LEGACY (v1) free-text category. Kept untouched by the v2 migration to
  /// avoid guessing; new code uses [categoryId].
  TextColumn get category => text().nullable()();

  /// `piece`, `gram` or `milliliter`.
  TextColumn get baseUnit => text()();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();

  /// Soft-delete tombstone (needed for future sync).
  IntColumn get deletedAtUtc => integer().nullable()();

  // ---- Added in schema v2 ----
  /// NULL = Uncategorized.
  TextColumn get categoryId => text().nullable()();

  /// Local search key: folded name, aliases, SKU and active barcodes.
  /// Derived data; never synced.
  TextColumn get searchText => text().withDefault(const Constant(''))();

  // ---- Added in schema v3: sellable classification ----
  /// `merchandise`, `service` or `charge`. v1/v2 rows become merchandise.
  TextColumn get kind => text()
      .withDefault(const Constant('merchandise'))
      .check(kind.isIn(const ['merchandise', 'service', 'charge']))();

  /// `tracked`, `bulk_shared`, `prepared`, `untracked` or `optional_supplies`.
  /// Metadata only on Day 2: no stock is counted or deducted.
  TextColumn get stockPolicy => text()
      .withDefault(const Constant('tracked'))
      .check(
        stockPolicy.isIn(const [
          'tracked',
          'bulk_shared',
          'prepared',
          'untracked',
          'optional_supplies',
        ]),
      )();

  /// For `charge` items only: `packaging` (non-refundable container fee) or
  /// `other`. Refundable bottle deposits are NOT charges; see [DepositRules].
  TextColumn get chargeClass =>
      text().nullable().check(chargeClass.isIn(const ['packaging', 'other']))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (category_id, store_id) REFERENCES categories (id, store_id)',
  ];

  @override
  List<Set<Column>> get uniqueKeys => [
    {storeId, sku},
    // Target of the composite foreign key on product_variants, which
    // guarantees a variant belongs to the same store as its product.
    {id, storeId},
  ];
}

/// A sellable size/pack of a product, e.g. Cooking Oil 250 mL.
/// There is intentionally no stock column: future stock derives from a
/// movement ledger.
@TableIndex(name: 'ix_variants_product', columns: {#productId})
@TableIndex(name: 'ix_variants_store', columns: {#storeId})
// v3: target of composite store-consistent FKs (add-ons, deposits, favorites).
@TableIndex(
  name: 'ux_variants_id_store',
  columns: {#id, #storeId},
  unique: true,
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_variants_store_barcode '
  'ON product_variants (store_id, barcode) WHERE barcode IS NOT NULL',
)
class ProductVariants extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get label => text().withLength(min: 1, max: 100)();

  /// Quantity in the product's base unit. Always positive.
  IntColumn get baseQuantity =>
      integer().check(baseQuantity.isBiggerThanValue(0))();

  /// Selling price in centavos. Never negative.
  IntColumn get sellingPriceCentavos =>
      integer().check(sellingPriceCentavos.isBiggerOrEqualValue(0))();

  /// Optional. Empty strings are normalized to NULL before writing.
  TextColumn get barcode => text().nullable()();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  // ---- Added in schema v2: pricing metadata (NULL = unknown, not zero) ----
  /// `unit` (cost per piece/portion) or `bulk` (cost allocated from a bulk
  /// purchase). NULL = cost unknown.
  TextColumn get costMode => text().nullable()();
  IntColumn get unitCostCentavos =>
      integer().nullable().check(unitCostCentavos.isBiggerOrEqualValue(0))();
  IntColumn get bulkCostCentavos =>
      integer().nullable().check(bulkCostCentavos.isBiggerOrEqualValue(0))();

  /// Bulk purchase size in the product's base unit (e.g. 5000 mL).
  IntColumn get bulkQuantity =>
      integer().nullable().check(bulkQuantity.isBiggerThanValue(0))();

  /// Per-portion packaging (bottle, plastic). Added to the portion cost.
  IntColumn get packagingCostCentavos => integer().nullable().check(
    packagingCostCentavos.isBiggerOrEqualValue(0),
  )();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (product_id, store_id) REFERENCES products (id, store_id)',
  ];
}

/// Local product photo metadata (schema v2). The image file lives in
/// app-private storage at [relativePath] under the profile's photo folder.
/// At most one `active` photo per product.
@TableIndex(name: 'ix_photos_product', columns: {#productId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_photos_active_product '
  "ON product_photos (product_id) WHERE status = 'active'",
)
class ProductPhotos extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get productId => text()();

  /// e.g. `3f2c….jpg`, relative to the photo folder. Never absolute.
  TextColumn get relativePath => text()();
  TextColumn get mimeType => text()();
  IntColumn get sizeBytes => integer().check(sizeBytes.isBiggerThanValue(0))();
  TextColumn get sha256 => text()();

  /// `active`, `replaced` or `removed`.
  TextColumn get status => text()();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (product_id, store_id) REFERENCES products (id, store_id)',
  ];
}

// ======================= Schema v3 (Day 2, revision 3) =======================

/// Store-scoped unit of measure (v3). Standard units have a [code] and
/// deterministic IDs per store; owner units have a [label]. [factor] is the
/// exact number of base units (piece, gram, mL, minute) in one unit.
@TableIndex(name: 'ix_units_store', columns: {#storeId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_units_store_code '
  'ON unit_definitions (store_id, code) WHERE code IS NOT NULL',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_units_store_label '
  'ON unit_definitions (store_id, normalized_label) '
  'WHERE normalized_label IS NOT NULL AND deleted_at_utc IS NULL',
)
class UnitDefinitions extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();

  /// Standard unit key (`piece`, `pack`, `hour`, …); NULL for owner units.
  TextColumn get code => text().nullable()();

  /// Owner-defined label; NULL for standard units (localized in the app).
  TextColumn get label => text().nullable().withLength(min: 1, max: 40)();
  TextColumn get normalizedLabel => text().nullable()();

  /// `count`, `mass`, `volume` or `time`.
  TextColumn get dimension =>
      text().check(dimension.isIn(const ['count', 'mass', 'volume', 'time']))();

  /// Base units per one of this unit (kg = 1000 g, hour = 60 minutes).
  IntColumn get factor => integer().check(factor.isBiggerThanValue(0))();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK ((code IS NULL) <> (label IS NULL))',
  ];
}

/// How a service or charge variant is priced (v3). The rate is the
/// variant's `selling_price_centavos` per one [unitId] (or per session).
@DataClassName('ServicePricingRow')
@TableIndex(name: 'ix_service_pricing_unit', columns: {#unitId})
class ServicePricing extends Table {
  TextColumn get variantId => text()();
  TextColumn get storeId => text().references(Stores, #id)();

  /// `fixed`, `per_quantity`, `per_duration` or `manual`.
  TextColumn get mode => text().check(
    mode.isIn(const ['fixed', 'per_quantity', 'per_duration', 'manual']),
  )();

  /// Required for per_quantity (count unit) and per_duration (time unit).
  TextColumn get unitId => text().nullable()();

  /// Bounds for `manual` amounts (inclusive). Never negative.
  IntColumn get manualMinCentavos =>
      integer().nullable().check(manualMinCentavos.isBiggerOrEqualValue(0))();
  IntColumn get manualMaxCentavos =>
      integer().nullable().check(manualMaxCentavos.isBiggerOrEqualValue(0))();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {variantId};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (variant_id, store_id) '
        'REFERENCES product_variants (id, store_id)',
    'FOREIGN KEY (unit_id, store_id) '
        'REFERENCES unit_definitions (id, store_id)',
    'CHECK (manual_min_centavos IS NULL OR manual_max_centavos IS NULL '
        'OR manual_min_centavos <= manual_max_centavos)',
  ];
}

/// Add-on link (v3): selling [parentProductId] (or only [parentVariantId])
/// may include [addonVariantId], e.g. Pancit Canton + paluto + plate.
/// A variant-level link overrides a product-level link to the same add-on.
@TableIndex(name: 'ix_addons_parent', columns: {#parentProductId})
@TableIndex(name: 'ix_addons_target', columns: {#addonVariantId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_addons_active '
  "ON addon_links (parent_product_id, COALESCE(parent_variant_id, ''), "
  'addon_variant_id) WHERE deleted_at_utc IS NULL',
)
class AddonLinks extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get parentProductId => text()();
  TextColumn get parentVariantId => text().nullable()();
  TextColumn get addonVariantId => text()();
  BoolColumn get required => boolean().withDefault(const Constant(false))();

  /// `unit` (per parent unit sold) or `line` (once per cart line).
  TextColumn get chargePer =>
      text().check(chargePer.isIn(const ['unit', 'line']))();
  IntColumn get defaultQuantity =>
      integer().check(defaultQuantity.isBiggerOrEqualValue(0))();
  IntColumn get minQuantity =>
      integer().check(minQuantity.isBiggerOrEqualValue(0))();
  IntColumn get maxQuantity =>
      integer().check(maxQuantity.isBiggerThanValue(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (parent_product_id, store_id) '
        'REFERENCES products (id, store_id)',
    'FOREIGN KEY (parent_variant_id, store_id) '
        'REFERENCES product_variants (id, store_id)',
    'FOREIGN KEY (addon_variant_id, store_id) '
        'REFERENCES product_variants (id, store_id)',
    'CHECK (min_quantity <= default_quantity '
        'AND default_quantity <= max_quantity)',
    'CHECK (required = 0 OR min_quantity >= 1)',
  ];
}

/// Refundable container deposit (v3), e.g. ₱5 per softdrink bottle.
/// Configuration only on Day 2: no liability or refund is recorded.
@DataClassName('DepositRuleRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_deposits_active_variant '
  'ON deposit_rules (variant_id) WHERE deleted_at_utc IS NULL',
)
class DepositRules extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get variantId => text()();
  TextColumn get containerLabel => text().withLength(min: 1, max: 60)();
  IntColumn get depositCentavos =>
      integer().check(depositCentavos.isBiggerThanValue(0))();
  IntColumn get containersPerUnit =>
      integer().check(containersPerUnit.isBiggerThanValue(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (variant_id, store_id) '
        'REFERENCES product_variants (id, store_id)',
  ];
}

/// Quick-access favorite (v3). Store-shared, so it is synced and backed up.
@TableIndex(name: 'ix_favorites_store_order', columns: {#storeId, #sortOrder})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_favorites_active_variant '
  'ON favorites (store_id, variant_id) WHERE deleted_at_utc IS NULL',
)
class Favorites extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get variantId => text()();
  IntColumn get sortOrder => integer()();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (variant_id, store_id) '
        'REFERENCES product_variants (id, store_id)',
  ];
}

/// Financial service configuration (v3), e.g. GCash cash-in. Fee rules only:
/// no transfers, balances or postings exist before Day 6.
@TableIndex(name: 'ix_fin_services_store', columns: {#storeId})
class FinancialServices extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get providerLabel => text().withLength(min: 1, max: 60)();

  /// `cash_in` or `cash_out`.
  TextColumn get direction =>
      text().check(direction.isIn(const ['cash_in', 'cash_out']))();

  /// `added` (cash-in: customer pays principal + fee), `deducted`
  /// (cash-out: fee taken from payout) or `separate` (fee paid in cash).
  TextColumn get feeCollection => text().check(
    feeCollection.isIn(const ['added', 'deducted', 'separate']),
  )();
  TextColumn get currency =>
      text().withDefault(const Constant('PHP')).check(currency.equals('PHP'))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];
}

/// One fee bracket of a financial service (v3). Bounds are inclusive
/// centavos; [upperCentavos] NULL = open-ended final tier.
@DataClassName('FeeTierRow')
@TableIndex(name: 'ix_fee_tiers_service', columns: {#serviceId})
class FeeTiers extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get serviceId => text()();
  IntColumn get lowerCentavos =>
      integer().check(lowerCentavos.isBiggerThanValue(0))();
  IntColumn get upperCentavos => integer().nullable()();

  /// `fixed` or `percent`.
  TextColumn get feeMode =>
      text().check(feeMode.isIn(const ['fixed', 'percent']))();
  IntColumn get fixedCentavos =>
      integer().nullable().check(fixedCentavos.isBiggerOrEqualValue(0))();
  IntColumn get percentBps =>
      integer().nullable().check(percentBps.isBetweenValues(0, 10000))();
  IntColumn get minFeeCentavos =>
      integer().nullable().check(minFeeCentavos.isBiggerOrEqualValue(0))();
  IntColumn get maxFeeCentavos =>
      integer().nullable().check(maxFeeCentavos.isBiggerOrEqualValue(0))();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (service_id, store_id) '
        'REFERENCES financial_services (id, store_id)',
    'CHECK (upper_centavos IS NULL OR upper_centavos >= lower_centavos)',
    "CHECK ((fee_mode = 'fixed' AND fixed_centavos IS NOT NULL) "
        "OR (fee_mode = 'percent' AND percent_bps IS NOT NULL))",
  ];
}

/// Local outbox of syncable operations, written in the same transaction as
/// the business record. Day 1 has no transport: rows stay `pending`.
@DataClassName('OutboxEntry')
@TableIndex(name: 'ix_outbox_status_created', columns: {#status, #createdAtUtc})
@TableIndex(name: 'ux_outbox_sequence', columns: {#sequence}, unique: true)
class SyncOutbox extends Table {
  TextColumn get operationId => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get deviceId => text().references(Devices, #id)();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();

  /// `create`, `update` or `delete`.
  TextColumn get operationType => text()();
  TextColumn get payloadJson => text()();
  IntColumn get payloadVersion => integer()();
  IntColumn get createdAtUtc => integer()();

  /// `pending` only on Day 1.
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  // ---- Added in schema v2 ----
  /// Monotonic write order (1, 2, 3, …). Operations are pushed in this
  /// order so dependencies (category → product → variant → photo) hold.
  /// Explicit because SQLite rowids may be renumbered by VACUUM.
  IntColumn get sequence => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {operationId};
}

// ======================= Schema v5 (Day 3, inventory) =======================

/// A stock pool (v5): the thing whose quantity is counted. One pool may serve
/// several sizes of a product (shared bulk, e.g. oil in mL), or each size may
/// have its own pool (packaged stock). Supplies and empty containers are
/// explicit pools without a product. Quantities are integer base units of
/// [dimension] (piece, gram, mL); the dimension never changes.
@DataClassName('InventoryItemRow')
@TableIndex(name: 'ix_inv_items_store', columns: {#storeId, #itemKind})
@TableIndex(name: 'ix_inv_items_product', columns: {#productId})
class InventoryItems extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();

  /// `product` (stock of a product as bought), `finished` (repacked or
  /// portioned stock of a product), `supply` or `container` (empties).
  TextColumn get itemKind => text().check(
    itemKind.isIn(const ['product', 'finished', 'supply', 'container']),
  )();
  TextColumn get productId => text().nullable()();

  /// Required for supplies/containers; optional extra name for a product
  /// pool (e.g. "bulk" or "repacked 250 mL").
  TextColumn get label => text().withLength(min: 1, max: 60).nullable()();

  /// `count`, `mass` or `volume`.
  TextColumn get dimension =>
      text().check(dimension.isIn(const ['count', 'mass', 'volume']))();

  /// Low-stock threshold in base units; 0 disables the low alert.
  IntColumn get reorderThreshold => integer()
      .withDefault(const Constant(0))
      .check(reorderThreshold.isBiggerOrEqualValue(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  /// Set by the opening document. NULL = not yet initialized (unknown
  /// stock), which is different from an initialized zero.
  IntColumn get initializedAtUtc => integer().nullable()();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (product_id, store_id) REFERENCES products (id, store_id)',
    "CHECK (item_kind NOT IN ('product', 'finished') OR product_id IS NOT NULL)",
    "CHECK (item_kind IN ('product', 'finished') "
        'OR (label IS NOT NULL AND product_id IS NULL))',
  ];
}

/// Which pool a product size draws from, and how many base units one sale
/// unit takes (v5). One active map per variant.
@DataClassName('InventoryVariantMapRow')
@TableIndex(name: 'ix_inv_maps_item', columns: {#itemId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_inv_maps_variant '
  'ON inventory_variant_maps (variant_id) WHERE deleted_at_utc IS NULL',
)
class InventoryVariantMaps extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get variantId => text()();
  TextColumn get itemId => text()();
  IntColumn get quantityPerUnit =>
      integer().check(quantityPerUnit.isBiggerThanValue(0))();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (variant_id, store_id) '
        'REFERENCES product_variants (id, store_id)',
    'FOREIGN KEY (item_id, store_id) REFERENCES inventory_items (id, store_id)',
  ];
}

/// Cached balance of a pool (v5). Derived from the ledger, which is
/// authoritative; never edited except by posting a document.
///
/// [unknownCostQuantity] is the part of [quantity] whose cost is not known;
/// [valueCentavos] is the carrying value of the known-cost part only.
@DataClassName('InventoryBalanceRow')
class InventoryBalances extends Table {
  TextColumn get itemId => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  IntColumn get quantity => integer().check(quantity.isBiggerOrEqualValue(0))();
  IntColumn get unknownCostQuantity =>
      integer().check(unknownCostQuantity.isBiggerOrEqualValue(0))();
  IntColumn get valueCentavos =>
      integer().check(valueCentavos.isBiggerOrEqualValue(0))();

  /// Sequence of the last movement applied.
  IntColumn get lastSequence => integer().withDefault(const Constant(0))();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();

  @override
  Set<Column> get primaryKey => {itemId};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (item_id, store_id) REFERENCES inventory_items (id, store_id)',
    'CHECK (unknown_cost_quantity <= quantity)',
    'CHECK (quantity - unknown_cost_quantity > 0 OR value_centavos = 0)',
  ];
}

/// Posted inventory document header (v5). Append-only: a correction is a
/// new document (a reversal references the original, at most once).
@DataClassName('InventoryDocumentRow')
@TableIndex(name: 'ix_inv_docs_store_posted', columns: {#storeId, #postedAtUtc})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_inv_docs_operation '
  'ON inventory_documents (store_id, operation_id)',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_inv_docs_reverses '
  'ON inventory_documents (reverses_document_id) '
  'WHERE reverses_document_id IS NOT NULL',
)
class InventoryDocuments extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get deviceId => text()();

  /// Idempotency key chosen by the caller (one per intended posting).
  TextColumn get operationId => text()();

  /// SHA-256 of the canonical command; a retry with the same operation id
  /// must carry the same payload.
  TextColumn get payloadHash => text()();
  TextColumn get docType => text().check(
    docType.isIn(const [
      'opening',
      'receipt',
      'adjustment',
      'count',
      'repack',
      'container_exchange',
      'cost_correction',
      'reversal',
    ]),
  )();

  /// Adjustment reason: count, damage, expiry, loss, supplier_return,
  /// found, other.
  TextColumn get reason => text().nullable()();
  TextColumn get reference => text().withLength(max: 80).nullable()();
  TextColumn get notes => text().withLength(max: 500).nullable()();

  /// Optional local business date, `YYYY-MM-DD`.
  TextColumn get businessDate =>
      text().withLength(min: 10, max: 10).nullable()();

  /// Repack: base units of source written off as waste, and the carrying
  /// value removed with it (kept for the Day 7 expense report).
  IntColumn get wasteQuantity =>
      integer().nullable().check(wasteQuantity.isBiggerOrEqualValue(0))();
  IntColumn get wasteValueCentavos =>
      integer().nullable().check(wasteValueCentavos.isBiggerOrEqualValue(0))();
  TextColumn get reversesDocumentId => text().nullable()();
  IntColumn get sequence => integer()();
  IntColumn get postedAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (reverses_document_id, store_id) '
        'REFERENCES inventory_documents (id, store_id)',
    "CHECK (doc_type <> 'reversal' OR reverses_document_id IS NOT NULL)",
  ];
}

/// One immutable ledger line (v5): signed quantity, unknown-cost quantity
/// and carrying-value deltas for one pool, with the balance after it.
@DataClassName('InventoryMovementRow')
@TableIndex(name: 'ix_inv_moves_item_seq', columns: {#itemId, #sequence})
@TableIndex(name: 'ix_inv_moves_document', columns: {#documentId})
@TableIndex(name: 'ix_inv_moves_store_seq', columns: {#storeId, #sequence})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_inv_moves_sequence '
  'ON inventory_movements (store_id, sequence)',
)
class InventoryMovements extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get documentId => text()();
  TextColumn get itemId => text()();
  IntColumn get lineNo => integer()();
  IntColumn get quantityDelta => integer()();
  IntColumn get unknownCostDelta => integer()();
  IntColumn get valueDelta => integer()();

  /// Size that caused the movement, when relevant (scan, repack output).
  TextColumn get variantId => text().nullable()();

  /// Repack: source base units per output base unit.
  IntColumn get sourcePerUnit => integer().nullable()();
  IntColumn get quantityAfter =>
      integer().check(quantityAfter.isBiggerOrEqualValue(0))();
  IntColumn get unknownAfter =>
      integer().check(unknownAfter.isBiggerOrEqualValue(0))();
  IntColumn get valueAfter =>
      integer().check(valueAfter.isBiggerOrEqualValue(0))();
  IntColumn get sequence => integer()();
  IntColumn get postedAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (document_id, store_id) '
        'REFERENCES inventory_documents (id, store_id)',
    'FOREIGN KEY (item_id, store_id) REFERENCES inventory_items (id, store_id)',
    'FOREIGN KEY (variant_id, store_id) '
        'REFERENCES product_variants (id, store_id)',
    'CHECK (quantity_delta <> 0 OR value_delta <> 0 OR unknown_cost_delta <> 0)',
  ];
}

/// Empty-container pool used by a beverage size (v5), e.g. 8 oz returnable
/// bottles for Softdrink 8oz. The full count is the beverage's own pool.
@DataClassName('InventoryContainerLinkRow')
@TableIndex(name: 'ix_inv_containers_item', columns: {#containerItemId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_inv_containers_variant '
  'ON inventory_container_links (variant_id) WHERE deleted_at_utc IS NULL',
)
class InventoryContainerLinks extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get containerItemId => text()();
  TextColumn get variantId => text()();
  IntColumn get containersPerUnit =>
      integer().check(containersPerUnit.isBiggerThanValue(0))();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (container_item_id, store_id) '
        'REFERENCES inventory_items (id, store_id)',
    'FOREIGN KEY (variant_id, store_id) '
        'REFERENCES product_variants (id, store_id)',
  ];
}

/// Supply used by a service or item when sold (v5), e.g. printing 1 page →
/// 1 sheet of paper. Configuration and preview only until Day 4.
@DataClassName('InventorySupplyLinkRow')
@TableIndex(name: 'ix_inv_supplies_item', columns: {#itemId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_inv_supplies_variant_item '
  'ON inventory_supply_links (variant_id, item_id) '
  'WHERE deleted_at_utc IS NULL',
)
class InventorySupplyLinks extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get variantId => text()();
  TextColumn get itemId => text()();
  IntColumn get quantityPerUnit =>
      integer().check(quantityPerUnit.isBiggerThanValue(0))();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (variant_id, store_id) '
        'REFERENCES product_variants (id, store_id)',
    'FOREIGN KEY (item_id, store_id) REFERENCES inventory_items (id, store_id)',
  ];
}
