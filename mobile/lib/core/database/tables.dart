// Drift's column `.check(...)` DSL refers to the column getter itself; the
// generator reads it statically, so this is not real recursion.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

// Conventions (see docs/architecture.md):
// - IDs are UUID v4 strings.
// - Timestamps are UTC epoch milliseconds (`...Utc` columns).
// - Money is integer centavos. Quantities are integer base units
//   (piece, gram or milliliter). No floating point for business values.

/// A store. Day 1 has exactly one local store per database file.
class Stores extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// True only for the debug demo database. Demo seeding refuses to run
  /// against a store where this is false.
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  IntColumn get createdAtUtc => integer()();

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

  @override
  Set<Column> get primaryKey => {storeId};
}

@TableIndex(name: 'ix_products_store', columns: {#storeId})
@TableIndex(name: 'ix_products_store_name', columns: {#storeId, #name})
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text().references(Stores, #id)();
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// Local/alternate name, e.g. "Mantika" for Cooking Oil.
  TextColumn get alias => text().nullable()();

  /// Normalized to trimmed upper case; unique within a store.
  TextColumn get sku => text().withLength(min: 1, max: 64)();
  TextColumn get category => text().nullable()();

  /// `piece`, `gram` or `milliliter`.
  TextColumn get baseUnit => text()();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();
  IntColumn get version => integer().check(version.isBiggerOrEqualValue(1))();

  /// Soft-delete tombstone (needed for future sync).
  IntColumn get deletedAtUtc => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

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

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (product_id, store_id) REFERENCES products (id, store_id)',
  ];
}

/// Local outbox of syncable operations, written in the same transaction as
/// the business record. Day 1 has no transport: rows stay `pending`.
@DataClassName('OutboxEntry')
@TableIndex(name: 'ix_outbox_status_created', columns: {#status, #createdAtUtc})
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

  @override
  Set<Column> get primaryKey => {operationId};
}
