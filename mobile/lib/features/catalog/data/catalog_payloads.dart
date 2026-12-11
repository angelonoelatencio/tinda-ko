import '../../../core/database/app_database.dart';

// Outbox payloads (payload version 3) for the v3 catalog entities. Shared by
// every writer so a future server sees one shape. IDs only, no joins.

Map<String, Object?> unitPayload(UnitDefinition u) => {
  'id': u.id,
  'storeId': u.storeId,
  'code': u.code,
  'label': u.label,
  'dimension': u.dimension,
  'factor': u.factor,
  'createdAtUtc': u.createdAtUtc,
  'updatedAtUtc': u.updatedAtUtc,
  'version': u.version,
  'deletedAtUtc': u.deletedAtUtc,
};

Map<String, Object?> servicePricingPayload(ServicePricingRow s) => {
  'variantId': s.variantId,
  'storeId': s.storeId,
  'mode': s.mode,
  'unitId': s.unitId,
  'manualMinCentavos': s.manualMinCentavos,
  'manualMaxCentavos': s.manualMaxCentavos,
  'createdAtUtc': s.createdAtUtc,
  'updatedAtUtc': s.updatedAtUtc,
  'version': s.version,
  'deletedAtUtc': s.deletedAtUtc,
};

Map<String, Object?> addonPayload(AddonLink a) => {
  'id': a.id,
  'storeId': a.storeId,
  'parentProductId': a.parentProductId,
  'parentVariantId': a.parentVariantId,
  'addonVariantId': a.addonVariantId,
  'required': a.required,
  'chargePer': a.chargePer,
  'defaultQuantity': a.defaultQuantity,
  'minQuantity': a.minQuantity,
  'maxQuantity': a.maxQuantity,
  'sortOrder': a.sortOrder,
  'active': a.active,
  'createdAtUtc': a.createdAtUtc,
  'updatedAtUtc': a.updatedAtUtc,
  'version': a.version,
  'deletedAtUtc': a.deletedAtUtc,
};

Map<String, Object?> depositPayload(DepositRuleRow d) => {
  'id': d.id,
  'storeId': d.storeId,
  'variantId': d.variantId,
  'containerLabel': d.containerLabel,
  'depositCentavos': d.depositCentavos,
  'containersPerUnit': d.containersPerUnit,
  'active': d.active,
  'createdAtUtc': d.createdAtUtc,
  'updatedAtUtc': d.updatedAtUtc,
  'version': d.version,
  'deletedAtUtc': d.deletedAtUtc,
};

Map<String, Object?> favoritePayload(Favorite f) => {
  'id': f.id,
  'storeId': f.storeId,
  'variantId': f.variantId,
  'sortOrder': f.sortOrder,
  'createdAtUtc': f.createdAtUtc,
  'updatedAtUtc': f.updatedAtUtc,
  'version': f.version,
  'deletedAtUtc': f.deletedAtUtc,
};

Map<String, Object?> financialServicePayload(FinancialService s) => {
  'id': s.id,
  'storeId': s.storeId,
  'providerLabel': s.providerLabel,
  'direction': s.direction,
  'feeCollection': s.feeCollection,
  'currency': s.currency,
  'active': s.active,
  'createdAtUtc': s.createdAtUtc,
  'updatedAtUtc': s.updatedAtUtc,
  'version': s.version,
  'deletedAtUtc': s.deletedAtUtc,
};

Map<String, Object?> feeTierPayload(FeeTierRow t) => {
  'id': t.id,
  'storeId': t.storeId,
  'serviceId': t.serviceId,
  'lowerCentavos': t.lowerCentavos,
  'upperCentavos': t.upperCentavos,
  'feeMode': t.feeMode,
  'fixedCentavos': t.fixedCentavos,
  'percentBps': t.percentBps,
  'minFeeCentavos': t.minFeeCentavos,
  'maxFeeCentavos': t.maxFeeCentavos,
  'createdAtUtc': t.createdAtUtc,
  'updatedAtUtc': t.updatedAtUtc,
  'version': t.version,
  'deletedAtUtc': t.deletedAtUtc,
};
