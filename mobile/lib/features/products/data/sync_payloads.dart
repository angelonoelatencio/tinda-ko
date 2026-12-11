import '../../../core/database/app_database.dart';

/// Outbox payload (version 3) for a product row. Shared by every writer so
/// a future server sees one shape.
Map<String, Object?> productPayload(Product p) => {
  'id': p.id,
  'storeId': p.storeId,
  'name': p.name,
  'alias': p.alias,
  'sku': p.sku,
  'categoryId': p.categoryId,
  'legacyCategory': p.category,
  'baseUnit': p.baseUnit,
  'kind': p.kind,
  'stockPolicy': p.stockPolicy,
  'chargeClass': p.chargeClass,
  'createdAtUtc': p.createdAtUtc,
  'updatedAtUtc': p.updatedAtUtc,
  'version': p.version,
  'deletedAtUtc': p.deletedAtUtc,
};
