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
      // v6 (Day 4): stock taken by a sale; empties received for a
      // deposit refund. Both are undone only through the sales ledger.
      'sale',
      'deposit_refund',
      // v7 (Day 4.1): stock back from a compensating sale return.
      'sale_return',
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

// ======================= Schema v6 (Day 4, POS) =======================
//
// Financial records are append-only: a posted sale, refund or reversal is
// never edited or deleted. Corrections are new rows that reference the
// original (at most one reversal per original). Money is integer centavos;
// signed columns say so. Every row is store-scoped with composite FKs.

/// A completed sale (v6): the immutable header. Amounts are the quoted
/// totals at posting; revenue excludes the refundable deposit.
@DataClassName('SaleRow')
@TableIndex(name: 'ix_sales_store_date', columns: {#storeId, #businessDate})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_sales_operation ON sales (store_id, operation_id)',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_sales_receipt ON sales (store_id, receipt_number)',
)
class Sales extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get deviceId => text().references(Devices, #id)();

  /// Idempotency key of the checkout (stable across retries and restarts).
  TextColumn get operationId => text()();

  /// SHA-256 of the canonical checkout command.
  TextColumn get payloadHash => text()();

  /// 1, 2, 3, … per store; assigned in the posting transaction and never
  /// reused (a reversed sale keeps its number).
  IntColumn get receiptNumber =>
      integer().check(receiptNumber.isBiggerOrEqualValue(1))();

  /// Local business date `YYYY-MM-DD` in the store's time zone
  /// (Asia/Manila, UTC+8), fixed at posting.
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();
  TextColumn get currency =>
      text().withDefault(const Constant('PHP')).check(currency.equals('PHP'))();
  IntColumn get merchandiseCentavos =>
      integer().check(merchandiseCentavos.isBiggerOrEqualValue(0))();
  IntColumn get serviceCentavos =>
      integer().check(serviceCentavos.isBiggerOrEqualValue(0))();
  IntColumn get chargeCentavos =>
      integer().check(chargeCentavos.isBiggerOrEqualValue(0))();

  /// Refundable bottle deposits collected (a liability, not revenue).
  IntColumn get depositCentavos =>
      integer().check(depositCentavos.isBiggerOrEqualValue(0))();
  IntColumn get totalCentavos =>
      integer().check(totalCentavos.isBiggerOrEqualValue(0))();

  /// `cash` or `gcash` (one payment method per sale). v8: for a credit sale
  /// the method of the initial payment, or `credit` when nothing was paid
  /// (not a money method: there is no payment row).
  TextColumn get paymentMethod =>
      text().check(paymentMethod.isIn(const ['cash', 'gcash', 'credit']))();

  /// v8: the customer who owes [creditCentavos] (credit sales only).
  TextColumn get customerId => text().nullable()();

  /// v8: the financed part of the total (0 for a paid sale). Deposits are
  /// never financed.
  IntColumn get creditCentavos => integer()
      .withDefault(const Constant(0))
      .check(creditCentavos.isBiggerOrEqualValue(0))();
  IntColumn get lineCount => integer().check(lineCount.isBiggerThanValue(0))();

  /// Known cost of the stock issued (weighted average at posting).
  IntColumn get costKnownCentavos =>
      integer().check(costKnownCentavos.isBiggerOrEqualValue(0))();

  /// True when part of the cost is unknown or not recorded (untracked
  /// items): profit cannot be complete.
  BoolColumn get costIncomplete => boolean()();

  /// The `sale` inventory document, when the sale moved any stock.
  TextColumn get inventoryDocumentId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (inventory_document_id, store_id) '
        'REFERENCES inventory_documents (id, store_id)',
    'CHECK (total_centavos = merchandise_centavos + service_centavos '
        '+ charge_centavos + deposit_centavos)',
    // v8 credit sales.
    'FOREIGN KEY (customer_id, store_id) REFERENCES customers (id, store_id)',
    'CHECK (credit_centavos <= total_centavos - deposit_centavos)',
    'CHECK ((credit_centavos > 0) = (customer_id IS NOT NULL))',
    "CHECK ((payment_method = 'credit') = "
        '(credit_centavos > 0 AND credit_centavos = total_centavos))',
  ];
}

/// One immutable sale line (v6): a sold item, or an add-on of the item line
/// [parentLineId]. Names, prices, deposit terms and cost are snapshots, so
/// later catalog changes never alter history.
@DataClassName('SaleLineRow')
@TableIndex(name: 'ix_sale_lines_sale', columns: {#saleId})
@TableIndex(name: 'ix_sale_lines_variant', columns: {#variantId})
class SaleLines extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get saleId => text()();
  IntColumn get lineNo => integer().check(lineNo.isBiggerOrEqualValue(1))();

  /// `item` or `addon`.
  TextColumn get role => text().check(role.isIn(const ['item', 'addon']))();
  TextColumn get parentLineId => text().nullable()();
  TextColumn get variantId => text()();
  TextColumn get productId => text()();
  TextColumn get productName => text()();
  TextColumn get variantLabel => text()();
  TextColumn get sku => text()();
  TextColumn get barcode => text().nullable()();

  /// `merchandise`, `service` or `charge` (also the revenue category).
  TextColumn get kind =>
      text().check(kind.isIn(const ['merchandise', 'service', 'charge']))();
  TextColumn get chargeClass =>
      text().nullable().check(chargeClass.isIn(const ['packaging', 'other']))();

  /// Selling units (sessions for a quoted service; add-on units).
  IntColumn get quantity => integer().check(quantity.isBiggerThanValue(0))();

  /// Service pricing mode at posting; NULL for a plain priced item.
  TextColumn get pricingMode => text().nullable()();

  /// Pages, pieces or minutes for a quoted service.
  IntColumn get serviceQuantity =>
      integer().nullable().check(serviceQuantity.isBiggerThanValue(0))();
  IntColumn get unitPriceCentavos =>
      integer().check(unitPriceCentavos.isBiggerOrEqualValue(0))();
  IntColumn get amountCentavos =>
      integer().check(amountCentavos.isBiggerOrEqualValue(0))();

  /// Deposit terms (item lines with a deposit rule only).
  TextColumn get depositRuleId => text().nullable()();
  TextColumn get containerItemId => text().nullable()();
  TextColumn get containerLabel => text().nullable()();
  IntColumn get depositRateCentavos => integer()
      .withDefault(const Constant(0))
      .check(depositRateCentavos.isBiggerOrEqualValue(0))();
  IntColumn get containersRequired => integer()
      .withDefault(const Constant(0))
      .check(containersRequired.isBiggerOrEqualValue(0))();

  /// Empty bottles physically received at the sale (May Dalang Bote).
  IntColumn get emptiesAccepted => integer()
      .withDefault(const Constant(0))
      .check(emptiesAccepted.isBiggerOrEqualValue(0))();
  IntColumn get containersCharged => integer()
      .withDefault(const Constant(0))
      .check(containersCharged.isBiggerOrEqualValue(0))();
  IntColumn get depositCentavos => integer()
      .withDefault(const Constant(0))
      .check(depositCentavos.isBiggerOrEqualValue(0))();

  /// Cost snapshot of the stock this line took (own stock and supplies).
  IntColumn get costKnownCentavos => integer()
      .withDefault(const Constant(0))
      .check(costKnownCentavos.isBiggerOrEqualValue(0))();

  /// Base units issued whose cost is unknown.
  IntColumn get costUnknownQuantity => integer()
      .withDefault(const Constant(0))
      .check(costUnknownQuantity.isBiggerOrEqualValue(0))();

  /// False when the line took no stock, so no cost was recorded.
  BoolColumn get costRecorded => boolean()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
    {saleId, lineNo},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id)',
    'FOREIGN KEY (parent_line_id, store_id) '
        'REFERENCES sale_lines (id, store_id)',
    'FOREIGN KEY (variant_id, store_id) '
        'REFERENCES product_variants (id, store_id)',
    'FOREIGN KEY (container_item_id, store_id) '
        'REFERENCES inventory_items (id, store_id)',
    "CHECK ((role = 'item') = (parent_line_id IS NULL))",
    'CHECK (containers_required = empties_accepted + containers_charged)',
    'CHECK (deposit_centavos = containers_charged * deposit_rate_centavos)',
  ];
}

/// A refund of bottle deposits from an earlier sale line (v6): the customer
/// brought back [containers] empties and got [amountCentavos] back.
@DataClassName('DepositRefundRow')
@TableIndex(name: 'ix_refunds_sale', columns: {#saleId})
@TableIndex(name: 'ix_refunds_store_date', columns: {#storeId, #businessDate})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_refunds_operation '
  'ON deposit_refunds (store_id, operation_id)',
)
class DepositRefunds extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get deviceId => text().references(Devices, #id)();
  TextColumn get operationId => text()();
  TextColumn get payloadHash => text()();
  TextColumn get saleId => text()();
  TextColumn get saleLineId => text()();
  IntColumn get containers =>
      integer().check(containers.isBiggerThanValue(0))();

  /// The rate of the original sale line (never today's rate).
  IntColumn get rateCentavos =>
      integer().check(rateCentavos.isBiggerThanValue(0))();
  IntColumn get amountCentavos =>
      integer().check(amountCentavos.isBiggerThanValue(0))();
  TextColumn get paymentMethod =>
      text().check(paymentMethod.isIn(const ['cash', 'gcash']))();
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();
  TextColumn get inventoryDocumentId => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id)',
    'FOREIGN KEY (sale_line_id, store_id) REFERENCES sale_lines (id, store_id)',
    'FOREIGN KEY (inventory_document_id, store_id) '
        'REFERENCES inventory_documents (id, store_id)',
    'CHECK (amount_centavos = containers * rate_centavos)',
  ];
}

/// The full reversal of one sale or one deposit refund (v6), booked on its
/// own business date. Amounts are what was reversed (positive).
@DataClassName('SaleReversalRow')
@TableIndex(name: 'ix_reversals_store_date', columns: {#storeId, #businessDate})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_reversals_operation '
  'ON sale_reversals (store_id, operation_id)',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_reversals_sale ON sale_reversals (sale_id) '
  'WHERE sale_id IS NOT NULL',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_reversals_refund ON sale_reversals (refund_id) '
  'WHERE refund_id IS NOT NULL',
)
class SaleReversals extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get deviceId => text().references(Devices, #id)();
  TextColumn get operationId => text()();
  TextColumn get payloadHash => text()();

  /// Exactly one of [saleId] (a sale) and [refundId] (a deposit refund).
  TextColumn get saleId => text().nullable()();
  TextColumn get refundId => text().nullable()();
  TextColumn get reason => text().withLength(min: 1, max: 200)();
  IntColumn get merchandiseCentavos =>
      integer().check(merchandiseCentavos.isBiggerOrEqualValue(0))();
  IntColumn get serviceCentavos =>
      integer().check(serviceCentavos.isBiggerOrEqualValue(0))();
  IntColumn get chargeCentavos =>
      integer().check(chargeCentavos.isBiggerOrEqualValue(0))();
  IntColumn get depositCentavos =>
      integer().check(depositCentavos.isBiggerOrEqualValue(0))();
  IntColumn get totalCentavos =>
      integer().check(totalCentavos.isBiggerOrEqualValue(0))();
  TextColumn get paymentMethod =>
      text().check(paymentMethod.isIn(const ['cash', 'gcash', 'credit']))();

  /// v8 cancellation breakdown (total = paid + repayments + cancelled):
  /// the initial payment refunded by the original method, repayments
  /// allocated to the sale refunded by theirs, and debt cancelled.
  IntColumn get paidRefundCentavos => integer()
      .withDefault(const Constant(0))
      .check(paidRefundCentavos.isBiggerOrEqualValue(0))();
  IntColumn get repaymentRefundCentavos => integer()
      .withDefault(const Constant(0))
      .check(repaymentRefundCentavos.isBiggerOrEqualValue(0))();
  IntColumn get creditCancelledCentavos => integer()
      .withDefault(const Constant(0))
      .check(creditCancelledCentavos.isBiggerOrEqualValue(0))();
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();
  TextColumn get inventoryDocumentId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id)',
    'FOREIGN KEY (refund_id, store_id) '
        'REFERENCES deposit_refunds (id, store_id)',
    'FOREIGN KEY (inventory_document_id, store_id) '
        'REFERENCES inventory_documents (id, store_id)',
    'CHECK ((sale_id IS NULL) <> (refund_id IS NULL))',
    'CHECK (total_centavos = merchandise_centavos + service_centavos '
        '+ charge_centavos + deposit_centavos)',
  ];
}

/// Money in or out (v6). Signed: [netCentavos] > 0 received by the store,
/// < 0 paid back. Cash records the tender and change; GCash is a manual
/// external transfer the attendant confirmed (no API, no verification).
@DataClassName('SalePaymentRow')
@TableIndex(name: 'ix_payments_sale', columns: {#saleId})
@TableIndex(name: 'ix_payments_store_date', columns: {#storeId, #businessDate})
class SalePayments extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get saleId => text()();

  /// `sale`, `deposit_refund`, `sale_reversal` or `refund_reversal`.
  TextColumn get kind => text().check(
    kind.isIn(const [
      'sale',
      'deposit_refund',
      'sale_reversal',
      'refund_reversal',
      // v7: money given back by a compensating return.
      'sale_return',
    ]),
  )();
  TextColumn get refundId => text().nullable()();
  TextColumn get reversalId => text().nullable()();

  /// The compensating return this money belongs to (v7).
  TextColumn get returnId => text().nullable()();
  TextColumn get method => text().check(method.isIn(const ['cash', 'gcash']))();
  IntColumn get tenderedCentavos =>
      integer().nullable().check(tenderedCentavos.isBiggerOrEqualValue(0))();
  IntColumn get changeCentavos =>
      integer().nullable().check(changeCentavos.isBiggerOrEqualValue(0))();
  IntColumn get netCentavos => integer()();

  /// Optional GCash reference typed by the attendant (not verified).
  TextColumn get reference => text().withLength(max: 40).nullable()();
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id)',
    'FOREIGN KEY (refund_id, store_id) '
        'REFERENCES deposit_refunds (id, store_id)',
    'FOREIGN KEY (reversal_id, store_id) '
        'REFERENCES sale_reversals (id, store_id)',
    'FOREIGN KEY (return_id, store_id) REFERENCES sale_returns (id, store_id)',
    "CHECK ((kind IN ('sale', 'refund_reversal')) = (net_centavos >= 0))",
    "CHECK ((kind = 'sale_return') = (return_id IS NOT NULL))",
    "CHECK (method <> 'gcash' OR (tendered_centavos IS NULL "
        'AND change_centavos IS NULL))',
    'CHECK (tendered_centavos IS NULL OR change_centavos IS NULL '
        'OR tendered_centavos - change_centavos = net_centavos)',
  ];
}

/// Deposit liability log (v6), one row per change: collected at a sale,
/// refunded, or undone by a reversal. Signed: [containers] and
/// [amountCentavos] > 0 increase what the store owes customers.
@DataClassName('DepositEventRow')
@TableIndex(name: 'ix_deposit_events_line', columns: {#saleLineId})
@TableIndex(
  name: 'ix_deposit_events_store_date',
  columns: {#storeId, #businessDate},
)
class DepositEvents extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get saleId => text()();
  TextColumn get saleLineId => text()();

  /// `collected`, `refunded`, `refund_reversed` or `sale_reversed`.
  TextColumn get kind => text().check(
    kind.isIn(const [
      'collected',
      'refunded',
      'refund_reversed',
      'sale_reversed',
      // v7: liability cancelled by a compensating return.
      'sale_returned',
    ]),
  )();
  TextColumn get refundId => text().nullable()();
  TextColumn get reversalId => text().nullable()();

  /// The compensating return that cancelled this liability (v7).
  TextColumn get returnId => text().nullable()();
  IntColumn get containers => integer()();
  IntColumn get amountCentavos => integer()();
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id)',
    'FOREIGN KEY (sale_line_id, store_id) REFERENCES sale_lines (id, store_id)',
    'FOREIGN KEY (refund_id, store_id) '
        'REFERENCES deposit_refunds (id, store_id)',
    'FOREIGN KEY (reversal_id, store_id) '
        'REFERENCES sale_reversals (id, store_id)',
    "CHECK ((kind IN ('collected', 'refund_reversed')) "
        '= (containers > 0 AND amount_centavos > 0))',
    'FOREIGN KEY (return_id, store_id) REFERENCES sale_returns (id, store_id)',
    "CHECK ((kind IN ('refunded', 'sale_reversed', 'sale_returned')) "
        '= (containers < 0 AND amount_centavos < 0))',
    "CHECK ((kind = 'sale_returned') = (return_id IS NOT NULL))",
  ];
}

/// The cart being rung up on this phone (v6). Local working state: never
/// synced, no outbox. At most one open draft per store. Its
/// [operationId] is the checkout's idempotency key, so a retry after a
/// crash posts the sale at most once.
@DataClassName('SaleDraftRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_sale_drafts_open ON sale_drafts (store_id) '
  "WHERE status = 'open'",
)
class SaleDrafts extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get operationId => text()();

  /// `open`, `completed` or `discarded`.
  TextColumn get status =>
      text().check(status.isIn(const ['open', 'completed', 'discarded']))();

  /// Cart lines as JSON (variant, quantities, add-ons, empties). Prices are
  /// never trusted from here: every checkout re-quotes from the catalog.
  TextColumn get linesJson => text()();
  TextColumn get saleId => text().nullable()();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id)',
  ];
}

/// A compensating return of a whole sale (v7, Day 4.1), used when the
/// exact reversal is unsafe because stock moved after the sale. Dated on
/// its own business date; the original sale is never changed. At most one
/// per sale, and never together with an exact reversal (enforced in the
/// posting transaction and by `salesInconsistencySql`).
@DataClassName('SaleReturnRow')
@TableIndex(name: 'ix_returns_store_date', columns: {#storeId, #businessDate})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_returns_operation '
  'ON sale_returns (store_id, operation_id)',
)
@TableIndex.sql('CREATE UNIQUE INDEX ux_returns_sale ON sale_returns (sale_id)')
class SaleReturns extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get deviceId => text().references(Devices, #id)();
  TextColumn get operationId => text()();
  TextColumn get payloadHash => text()();
  TextColumn get saleId => text()();
  TextColumn get reason => text().withLength(min: 1, max: 200)();

  /// Amounts given back (the original sale's, positive).
  IntColumn get merchandiseCentavos =>
      integer().check(merchandiseCentavos.isBiggerOrEqualValue(0))();
  IntColumn get serviceCentavos =>
      integer().check(serviceCentavos.isBiggerOrEqualValue(0))();
  IntColumn get chargeCentavos =>
      integer().check(chargeCentavos.isBiggerOrEqualValue(0))();
  IntColumn get depositCentavos =>
      integer().check(depositCentavos.isBiggerOrEqualValue(0))();
  IntColumn get totalCentavos =>
      integer().check(totalCentavos.isBiggerOrEqualValue(0))();

  /// The original sale's method (no fallback to another method).
  TextColumn get paymentMethod =>
      text().check(paymentMethod.isIn(const ['cash', 'gcash', 'credit']))();

  /// v8 cancellation breakdown (total = paid + repayments + cancelled):
  /// the initial payment refunded by the original method, repayments
  /// allocated to the sale refunded by theirs, and debt cancelled.
  IntColumn get paidRefundCentavos => integer()
      .withDefault(const Constant(0))
      .check(paidRefundCentavos.isBiggerOrEqualValue(0))();
  IntColumn get repaymentRefundCentavos => integer()
      .withDefault(const Constant(0))
      .check(repaymentRefundCentavos.isBiggerOrEqualValue(0))();
  IntColumn get creditCancelledCentavos => integer()
      .withDefault(const Constant(0))
      .check(creditCancelledCentavos.isBiggerOrEqualValue(0))();

  /// Known cost the sale issued, back in stock, and lost (not recoverable).
  IntColumn get originalCostCentavos =>
      integer().check(originalCostCentavos.isBiggerOrEqualValue(0))();
  IntColumn get recoveredCostCentavos =>
      integer().check(recoveredCostCentavos.isBiggerOrEqualValue(0))();
  IntColumn get unrecoveredCostCentavos =>
      integer().check(unrecoveredCostCentavos.isBiggerOrEqualValue(0))();

  /// True when part of the cost is unknown (never treated as zero).
  BoolColumn get costIncomplete => boolean()();
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();
  TextColumn get inventoryDocumentId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id)',
    'FOREIGN KEY (inventory_document_id, store_id) '
        'REFERENCES inventory_documents (id, store_id)',
    'CHECK (total_centavos = merchandise_centavos + service_centavos '
        '+ charge_centavos + deposit_centavos)',
    'CHECK (original_cost_centavos = recovered_cost_centavos '
        '+ unrecovered_cost_centavos)',
  ];
}

/// What happened to one stock movement of the returned sale (v7). One row
/// per original movement (unique), so no pool is restocked twice.
///
/// - `restock`: back on the shelf at the original issued value and
///   unknown-cost quantity (stock deltas = original).
/// - `not_recoverable`: damaged, consumed or a supply; no stock change, the
///   original cost is kept as unrecovered.
/// - `empties_back`: empty bottles accepted at the sale handed back to the
///   customer, issued now at the current average.
@DataClassName('SaleReturnLineRow')
@TableIndex(name: 'ix_return_lines_return', columns: {#returnId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_return_lines_movement '
  'ON sale_return_lines (movement_id)',
)
class SaleReturnLines extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get returnId => text()();
  IntColumn get lineNo => integer().check(lineNo.isBiggerOrEqualValue(1))();

  /// The original sale movement.
  TextColumn get movementId => text()();
  TextColumn get itemId => text()();
  TextColumn get disposition => text().check(
    disposition.isIn(const ['restock', 'not_recoverable', 'empties_back']),
  )();

  /// Base units of the original movement (positive).
  IntColumn get quantity => integer().check(quantity.isBiggerThanValue(0))();
  IntColumn get originalValueCentavos =>
      integer().check(originalValueCentavos.isBiggerOrEqualValue(0))();
  IntColumn get originalUnknownQuantity =>
      integer().check(originalUnknownQuantity.isBiggerOrEqualValue(0))();

  /// Signed stock change made by the return for this movement.
  IntColumn get stockQuantityDelta => integer()();
  IntColumn get stockValueDelta => integer()();
  IntColumn get stockUnknownDelta => integer()();
  IntColumn get unrecoveredValueCentavos =>
      integer().check(unrecoveredValueCentavos.isBiggerOrEqualValue(0))();
  IntColumn get unrecoveredUnknownQuantity =>
      integer().check(unrecoveredUnknownQuantity.isBiggerOrEqualValue(0))();

  /// The return document's movement, when stock changed.
  TextColumn get returnMovementId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (return_id, store_id) REFERENCES sale_returns (id, store_id)',
    'FOREIGN KEY (movement_id) REFERENCES inventory_movements (id)',
    'FOREIGN KEY (item_id, store_id) REFERENCES inventory_items (id, store_id)',
    'FOREIGN KEY (return_movement_id) REFERENCES inventory_movements (id)',
    "CHECK (disposition <> 'restock' OR (stock_quantity_delta = quantity "
        'AND stock_value_delta = original_value_centavos '
        'AND stock_unknown_delta = original_unknown_quantity '
        'AND unrecovered_value_centavos = 0 '
        'AND unrecovered_unknown_quantity = 0))',
    "CHECK (disposition <> 'not_recoverable' OR (stock_quantity_delta = 0 "
        'AND stock_value_delta = 0 AND stock_unknown_delta = 0 '
        'AND unrecovered_value_centavos = original_value_centavos '
        'AND unrecovered_unknown_quantity = original_unknown_quantity))',
    "CHECK (disposition <> 'empties_back' OR (stock_quantity_delta = "
        '-quantity AND stock_value_delta <= 0 AND stock_unknown_delta <= 0 '
        'AND unrecovered_value_centavos = 0 '
        'AND unrecovered_unknown_quantity = 0))',
    'CHECK ((stock_quantity_delta = 0) = (return_movement_id IS NULL))',
  ];
}

/// The store's one-time opening of bottle deposits already with customers
/// before TindaKo (v7). No sale, cash or stock: only the liability.
@DataClassName('DepositOpeningBatchRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_opening_batches_store '
  'ON deposit_opening_batches (store_id)',
)
class DepositOpeningBatches extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get deviceId => text().references(Devices, #id)();
  TextColumn get operationId => text()();
  TextColumn get payloadHash => text()();

  /// Effective Manila business date of the opening.
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();
  IntColumn get cohortCount =>
      integer().check(cohortCount.isBiggerThanValue(0))();
  IntColumn get totalContainers =>
      integer().check(totalContainers.isBiggerThanValue(0))();
  IntColumn get totalCentavos =>
      integer().check(totalCentavos.isBiggerThanValue(0))();
  TextColumn get notes => text().withLength(max: 500).nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];
}

/// One rate cohort of the opening (v7): bottles of one empty-bottle pool
/// at one original rate. Immutable; changes are opening events.
@DataClassName('DepositOpeningCohortRow')
@TableIndex(name: 'ix_opening_cohorts_batch', columns: {#batchId})
class DepositOpeningCohorts extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get batchId => text()();
  IntColumn get cohortNo => integer().check(cohortNo.isBiggerOrEqualValue(1))();
  TextColumn get containerItemId => text()();
  TextColumn get containerLabel => text().withLength(min: 1, max: 80)();
  IntColumn get rateCentavos =>
      integer().check(rateCentavos.isBiggerThanValue(0))();
  IntColumn get openingContainers =>
      integer().check(openingContainers.isBiggerThanValue(0))();

  /// Optional customer name or reference (not verified).
  TextColumn get reference => text().withLength(max: 60).nullable()();
  TextColumn get notes => text().withLength(max: 200).nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
    {batchId, cohortNo},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (batch_id, store_id) '
        'REFERENCES deposit_opening_batches (id, store_id)',
    'FOREIGN KEY (container_item_id, store_id) '
        'REFERENCES inventory_items (id, store_id)',
  ];
}

/// Opening-deposit liability log (v7), signed per cohort. `opening` and
/// `refund_undo` raise what the store owes; `refund` lowers it and pays
/// money out; `adjustment` is an audited correction either way. Money
/// moves only for `refund` (out) and `refund_undo` (back in).
@DataClassName('DepositOpeningEventRow')
@TableIndex(name: 'ix_opening_events_cohort', columns: {#cohortId})
@TableIndex(
  name: 'ix_opening_events_store_date',
  columns: {#storeId, #businessDate},
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_opening_events_operation '
  'ON deposit_opening_events (store_id, operation_id)',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_opening_events_reverses '
  'ON deposit_opening_events (reverses_event_id) '
  'WHERE reverses_event_id IS NOT NULL',
)
class DepositOpeningEvents extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get deviceId => text().references(Devices, #id)();
  TextColumn get cohortId => text()();
  TextColumn get operationId => text()();
  TextColumn get payloadHash => text()();
  TextColumn get kind => text().check(
    kind.isIn(const ['opening', 'adjustment', 'refund', 'refund_undo']),
  )();
  IntColumn get containers => integer()();

  /// The cohort's original rate (snapshot).
  IntColumn get rateCentavos =>
      integer().check(rateCentavos.isBiggerThanValue(0))();
  IntColumn get amountCentavos => integer()();

  /// Cash or GCash for refunds and their undo; NULL otherwise.
  TextColumn get paymentMethod =>
      text().nullable().check(paymentMethod.isIn(const ['cash', 'gcash']))();
  TextColumn get reason => text().withLength(max: 200).nullable()();
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();

  /// Empties received (refund) or sent back out (undo).
  TextColumn get inventoryDocumentId => text().nullable()();

  /// The refund this event undoes (`refund_undo` only).
  TextColumn get reversesEventId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (cohort_id, store_id) '
        'REFERENCES deposit_opening_cohorts (id, store_id)',
    'FOREIGN KEY (inventory_document_id, store_id) '
        'REFERENCES inventory_documents (id, store_id)',
    'FOREIGN KEY (reverses_event_id, store_id) '
        'REFERENCES deposit_opening_events (id, store_id)',
    'CHECK (containers <> 0)',
    'CHECK (amount_centavos = containers * rate_centavos)',
    "CHECK (kind <> 'opening' OR (containers > 0 AND payment_method IS NULL "
        'AND inventory_document_id IS NULL AND reverses_event_id IS NULL))',
    "CHECK (kind <> 'adjustment' OR (reason IS NOT NULL "
        'AND payment_method IS NULL AND inventory_document_id IS NULL '
        'AND reverses_event_id IS NULL))',
    "CHECK (kind <> 'refund' OR (containers < 0 AND payment_method IS NOT "
        'NULL AND inventory_document_id IS NOT NULL '
        'AND reverses_event_id IS NULL))',
    "CHECK (kind <> 'refund_undo' OR (containers > 0 AND payment_method IS "
        'NOT NULL AND inventory_document_id IS NOT NULL '
        'AND reverses_event_id IS NOT NULL AND reason IS NOT NULL))',
  ];
}

// ---------------------------------------------------------------------------
// v8 (Day 5): palista / customer credit
// ---------------------------------------------------------------------------

/// A customer who may buy on credit (v8). Only the name is required; no
/// government ID, address or contact permission. Never hard-deleted:
/// [archivedAtUtc] is the tombstone, allowed only at a zero balance.
@DataClassName('CustomerRow')
@TableIndex(name: 'ix_customers_store_search', columns: {#storeId, #searchText})
@TableIndex(
  name: 'ix_customers_store_balance',
  columns: {#storeId, #balanceCentavos},
)
class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get displayName => text().withLength(min: 1, max: 80)();

  /// Folded name, alias and phone for search (derived).
  TextColumn get searchText => text()();
  TextColumn get alias => text().withLength(max: 60).nullable()();
  TextColumn get phone => text().withLength(max: 20).nullable()();

  /// Private owner notes: never on a receipt or statement summary.
  TextColumn get notes => text().withLength(max: 200).nullable()();

  /// NULL = no limit; 0 = no new credit.
  IntColumn get creditLimitCentavos =>
      integer().nullable().check(creditLimitCentavos.isBiggerOrEqualValue(0))();

  /// Default days until a credit sale is due (NULL = no due date).
  IntColumn get termDays =>
      integer().nullable().check(termDays.isBetweenValues(1, 365))();

  /// Cached Σ debt events, kept in the posting transaction and checked by
  /// `salesInconsistencySql`. Never negative.
  IntColumn get balanceCentavos => integer()
      .withDefault(const Constant(0))
      .check(balanceCentavos.isBiggerOrEqualValue(0))();
  IntColumn get version => integer()
      .withDefault(const Constant(1))
      .check(version.isBiggerOrEqualValue(1))();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get archivedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];
}

/// One signed change of a customer's debt (v8), append-only. Positive:
/// sale credit, opening debt, upward correction, undo of a reduction.
/// Negative: repayment, downward correction, cancelled credit sale. One
/// event per operation; [sequence] is the store-wide posting order.
@DataClassName('CustomerDebtEventRow')
@TableIndex(name: 'ix_debt_events_customer', columns: {#customerId, #sequence})
@TableIndex(
  name: 'ix_debt_events_store_date',
  columns: {#storeId, #businessDate},
)
@TableIndex(name: 'ix_debt_events_sale', columns: {#saleId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_debt_events_operation '
  'ON customer_debt_events (store_id, operation_id)',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_debt_events_sequence '
  'ON customer_debt_events (store_id, sequence)',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_debt_events_reverses '
  'ON customer_debt_events (reverses_event_id) '
  'WHERE reverses_event_id IS NOT NULL',
)
class CustomerDebtEvents extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get deviceId => text().references(Devices, #id)();
  TextColumn get customerId => text()();
  TextColumn get operationId => text()();
  TextColumn get payloadHash => text()();
  IntColumn get sequence => integer().check(sequence.isBiggerOrEqualValue(1))();
  TextColumn get kind => text().check(
    kind.isIn(const [
      'sale_credit',
      'opening',
      'correction_up',
      'correction_down',
      'correction_undo',
      'repayment',
      'repayment_undo',
      'sale_cancel',
    ]),
  )();
  IntColumn get amountCentavos => integer()();
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();
  TextColumn get reason => text().withLength(max: 200).nullable()();
  TextColumn get saleId => text().nullable()();
  TextColumn get reversalId => text().nullable()();
  TextColumn get returnId => text().nullable()();

  /// The event this one undoes (`*_undo` only).
  TextColumn get reversesEventId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (customer_id, store_id) REFERENCES customers (id, store_id)',
    'FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id)',
    'FOREIGN KEY (reversal_id, store_id) '
        'REFERENCES sale_reversals (id, store_id)',
    'FOREIGN KEY (return_id, store_id) REFERENCES sale_returns (id, store_id)',
    'FOREIGN KEY (reverses_event_id, store_id) '
        'REFERENCES customer_debt_events (id, store_id)',
    "CHECK ((kind IN ('sale_credit', 'opening', 'correction_up', "
        "'correction_undo', 'repayment_undo')) = (amount_centavos > 0))",
    'CHECK (amount_centavos <> 0)',
    "CHECK ((kind IN ('sale_credit', 'sale_cancel')) = (sale_id IS NOT NULL))",
    "CHECK ((kind = 'sale_cancel') = "
        '((reversal_id IS NOT NULL) OR (return_id IS NOT NULL)))',
    'CHECK (reversal_id IS NULL OR return_id IS NULL)',
    "CHECK ((kind IN ('correction_undo', 'repayment_undo')) = "
        '(reverses_event_id IS NOT NULL))',
    "CHECK (kind NOT IN ('correction_up', 'correction_down', "
        "'correction_undo', 'repayment_undo') OR reason IS NOT NULL)",
  ];
}

/// What one positive origin event created (v8): an immutable amount owed,
/// reduced only through allocations. FIFO order: [businessDate], then
/// [sequence].
@DataClassName('CustomerDebtObligationRow')
@TableIndex(
  name: 'ix_obligations_customer',
  columns: {#customerId, #businessDate, #sequence},
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_obligations_event '
  'ON customer_debt_obligations (event_id)',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_obligations_sale '
  'ON customer_debt_obligations (sale_id) WHERE sale_id IS NOT NULL',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_obligations_opening '
  "ON customer_debt_obligations (customer_id) WHERE kind = 'opening'",
)
class CustomerDebtObligations extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get customerId => text()();

  /// The positive event that created it.
  TextColumn get eventId => text()();
  TextColumn get kind =>
      text().check(kind.isIn(const ['sale', 'opening', 'correction']))();
  TextColumn get saleId => text().nullable()();
  IntColumn get amountCentavos =>
      integer().check(amountCentavos.isBiggerThanValue(0))();
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();

  /// Opening debt only: the date in the old notebook (metadata).
  TextColumn get originalDate =>
      text().withLength(min: 10, max: 10).nullable()();
  TextColumn get dueDate => text().withLength(min: 10, max: 10).nullable()();
  IntColumn get sequence => integer().check(sequence.isBiggerOrEqualValue(1))();
  IntColumn get postedAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (customer_id, store_id) REFERENCES customers (id, store_id)',
    'FOREIGN KEY (event_id, store_id) '
        'REFERENCES customer_debt_events (id, store_id)',
    'FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id)',
    "CHECK ((kind = 'sale') = (sale_id IS NOT NULL))",
    "CHECK (kind = 'opening' OR original_date IS NULL)",
  ];
}

/// Money a customer paid on their debt (v8): one tender, never revenue.
@DataClassName('CustomerRepaymentRow')
@TableIndex(name: 'ix_repayments_customer', columns: {#customerId})
@TableIndex(
  name: 'ix_repayments_store_date',
  columns: {#storeId, #businessDate},
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_repayments_event ON customer_repayments (event_id)',
)
class CustomerRepayments extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get deviceId => text().references(Devices, #id)();
  TextColumn get customerId => text()();

  /// The `repayment` debt event (operation ID and hash live there).
  TextColumn get eventId => text()();
  TextColumn get method => text().check(method.isIn(const ['cash', 'gcash']))();
  IntColumn get amountCentavos =>
      integer().check(amountCentavos.isBiggerThanValue(0))();
  IntColumn get tenderedCentavos =>
      integer().nullable().check(tenderedCentavos.isBiggerOrEqualValue(0))();
  IntColumn get changeCentavos =>
      integer().nullable().check(changeCentavos.isBiggerOrEqualValue(0))();
  TextColumn get reference => text().withLength(max: 40).nullable()();
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (customer_id, store_id) REFERENCES customers (id, store_id)',
    'FOREIGN KEY (event_id, store_id) '
        'REFERENCES customer_debt_events (id, store_id)',
    "CHECK (method <> 'gcash' OR (tendered_centavos IS NULL "
        'AND change_centavos IS NULL))',
    "CHECK (method <> 'cash' OR (tendered_centavos IS NOT NULL "
        'AND change_centavos IS NOT NULL '
        'AND tendered_centavos - change_centavos = amount_centavos))',
  ];
}

/// How one reduction (repayment, downward correction, cancellation) was
/// applied to one obligation (v8). Append-only: an undo adds a negative
/// row that references the original ([reversesAllocationId]).
@DataClassName('CustomerDebtAllocationRow')
@TableIndex(name: 'ix_allocations_obligation', columns: {#obligationId})
@TableIndex(name: 'ix_allocations_event', columns: {#eventId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX ux_allocations_reverses '
  'ON customer_debt_allocations (reverses_allocation_id) '
  'WHERE reverses_allocation_id IS NOT NULL',
)
class CustomerDebtAllocations extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get customerId => text()();
  TextColumn get obligationId => text()();

  /// The reducing event (or the undo event for a negative row).
  TextColumn get eventId => text()();
  IntColumn get lineNo => integer().check(lineNo.isBiggerOrEqualValue(1))();
  IntColumn get amountCentavos => integer()();
  TextColumn get reversesAllocationId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {id, storeId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (customer_id, store_id) REFERENCES customers (id, store_id)',
    'FOREIGN KEY (obligation_id, store_id) '
        'REFERENCES customer_debt_obligations (id, store_id)',
    'FOREIGN KEY (event_id, store_id) '
        'REFERENCES customer_debt_events (id, store_id)',
    'FOREIGN KEY (reverses_allocation_id, store_id) '
        'REFERENCES customer_debt_allocations (id, store_id)',
    'CHECK (amount_centavos <> 0)',
    'CHECK ((amount_centavos < 0) = (reverses_allocation_id IS NOT NULL))',
  ];
}

/// Money given back from a repayment (v8), by its original method:
/// `undo` (the whole repayment, with its undo event) or `sale_cancel` (the
/// part allocated to a reversed/returned credit sale).
@DataClassName('CustomerRepaymentRefundRow')
@TableIndex(name: 'ix_repayment_refunds_repayment', columns: {#repaymentId})
@TableIndex(
  name: 'ix_repayment_refunds_store_date',
  columns: {#storeId, #businessDate},
)
@TableIndex(name: 'ix_repayment_refunds_sale', columns: {#saleId})
class CustomerRepaymentRefunds extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get repaymentId => text()();
  TextColumn get kind =>
      text().check(kind.isIn(const ['undo', 'sale_cancel']))();
  TextColumn get method => text().check(method.isIn(const ['cash', 'gcash']))();
  IntColumn get amountCentavos =>
      integer().check(amountCentavos.isBiggerThanValue(0))();

  /// The `repayment_undo` event (`undo` only).
  TextColumn get eventId => text().nullable()();
  TextColumn get saleId => text().nullable()();
  TextColumn get reversalId => text().nullable()();
  TextColumn get returnId => text().nullable()();
  TextColumn get businessDate => text().withLength(min: 10, max: 10)();
  IntColumn get postedAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (repayment_id, store_id) '
        'REFERENCES customer_repayments (id, store_id)',
    'FOREIGN KEY (event_id, store_id) '
        'REFERENCES customer_debt_events (id, store_id)',
    'FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id)',
    'FOREIGN KEY (reversal_id, store_id) '
        'REFERENCES sale_reversals (id, store_id)',
    'FOREIGN KEY (return_id, store_id) REFERENCES sale_returns (id, store_id)',
    "CHECK ((kind = 'undo') = (event_id IS NOT NULL))",
    "CHECK ((kind = 'sale_cancel') = (sale_id IS NOT NULL))",
    "CHECK (kind <> 'sale_cancel' OR "
        '((reversal_id IS NULL) <> (return_id IS NULL)))',
    "CHECK (kind = 'sale_cancel' OR "
        '(reversal_id IS NULL AND return_id IS NULL))',
  ];
}
