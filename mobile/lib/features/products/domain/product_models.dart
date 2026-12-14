import '../../../core/text/search_text.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../catalog/domain/service_pricing.dart';
import 'pricing.dart';

/// The smallest unit a product is counted in. Quantities are integers of it.
enum BaseUnit {
  piece('piece'),
  gram('gram'),
  milliliter('milliliter');

  const BaseUnit(this.code);

  /// Value stored in SQLite.
  final String code;

  static BaseUnit fromCode(String code) =>
      BaseUnit.values.firstWhere((u) => u.code == code);
}

/// How a variant's cost is known. Stored in `product_variants.cost_mode`.
enum CostMode {
  /// Cost per piece/portion is known directly.
  unit('unit'),

  /// Cost is allocated from a bulk purchase (e.g. ₱350 for 5 L).
  bulk('bulk');

  const CostMode(this.code);
  final String code;

  static CostMode? fromCode(String? code) =>
      code == null ? null : CostMode.values.firstWhere((m) => m.code == code);
}

/// Cost basis of one variant. A variant without a [VariantCost] has an
/// unknown cost (profit is then unavailable, never assumed zero).
class VariantCost {
  const VariantCost.unit({
    required int this.unitCostCentavos,
    this.packagingCostCentavos = 0,
  }) : mode = CostMode.unit,
       bulkCostCentavos = null,
       bulkQuantity = null;

  const VariantCost.bulk({
    required int this.bulkCostCentavos,
    required int this.bulkQuantity,
    this.packagingCostCentavos = 0,
  }) : mode = CostMode.bulk,
       unitCostCentavos = null;

  final CostMode mode;
  final int? unitCostCentavos;
  final int? bulkCostCentavos;

  /// Bulk purchase size in the product's base unit.
  final int? bulkQuantity;

  /// Per-portion packaging (bottle, plastic, label).
  final int packagingCostCentavos;

  /// Exact cost of one portion of [portionQuantity] base units.
  Rational exactCost(int portionQuantity) => switch (mode) {
    CostMode.unit => PortionCost.unit(
      unitCostCentavos: unitCostCentavos!,
      packagingCentavos: packagingCostCentavos,
    ),
    CostMode.bulk => PortionCost.fromBulk(
      bulkCostCentavos: bulkCostCentavos!,
      bulkQuantity: bulkQuantity!,
      portionQuantity: portionQuantity,
      packagingCentavos: packagingCostCentavos,
    ),
  };

  @override
  bool operator ==(Object other) =>
      other is VariantCost &&
      other.mode == mode &&
      other.unitCostCentavos == unitCostCentavos &&
      other.bulkCostCentavos == bulkCostCentavos &&
      other.bulkQuantity == bulkQuantity &&
      other.packagingCostCentavos == packagingCostCentavos;

  @override
  int get hashCode => Object.hash(
    mode,
    unitCostCentavos,
    bulkCostCentavos,
    bulkQuantity,
    packagingCostCentavos,
  );
}

/// One sellable size of a product as shown in price lookup and lists.
class VariantPriceView {
  const VariantPriceView({
    required this.id,
    required this.label,
    required this.baseQuantity,
    required this.sellingPriceCentavos,
    this.barcode,
    this.pricingMode,
  });

  final String id;
  final String label;
  final int baseQuantity;
  final int sellingPriceCentavos;
  final String? barcode;

  /// Service/charge pricing (null for merchandise).
  final ServicePricingMode? pricingMode;
}

class ProductPriceView {
  const ProductPriceView({
    required this.productId,
    required this.name,
    required this.sku,
    required this.baseUnit,
    required this.variants,
    this.alias,
    this.categoryId,
    this.categoryName,
    this.legacyCategory,
    this.photoPath,
    this.kind = SellableKind.merchandise,
  });

  final String productId;
  final String name;

  /// Other names, comma-separated as typed.
  final String? alias;
  final String sku;
  final String? categoryId;
  final String? categoryName;

  /// v1 free-text category awaiting owner review (only when no
  /// [categoryId] is set).
  final String? legacyCategory;

  /// Relative path of the active photo, if any.
  final String? photoPath;
  final BaseUnit baseUnit;
  final List<VariantPriceView> variants;
  final SellableKind kind;
}

/// Full variant record, for editing and details.
class VariantDetail {
  const VariantDetail({
    required this.id,
    required this.version,
    required this.label,
    required this.baseQuantity,
    required this.sellingPriceCentavos,
    this.barcode,
    this.cost,
    this.pricing,
  });

  final String id;
  final int version;
  final String label;
  final int baseQuantity;
  final int sellingPriceCentavos;
  final String? barcode;
  final VariantCost? cost;

  /// Service/charge pricing (null for merchandise).
  final ServicePricingConfig? pricing;
}

class ProductPhotoInfo {
  const ProductPhotoInfo({
    required this.id,
    required this.relativePath,
    required this.mimeType,
    required this.sizeBytes,
  });

  final String id;
  final String relativePath;
  final String mimeType;
  final int sizeBytes;
}

/// Full product record, for editing and details.
class ProductDetail {
  const ProductDetail({
    required this.id,
    required this.version,
    required this.name,
    required this.sku,
    required this.baseUnit,
    required this.variants,
    this.alias,
    this.categoryId,
    this.categoryName,
    this.legacyCategory,
    this.photo,
    this.kind = SellableKind.merchandise,
    this.stockPolicy = StockPolicy.tracked,
    this.chargeClass,
  });

  final String id;
  final int version;
  final String name;
  final String? alias;
  final String sku;
  final String? categoryId;
  final String? categoryName;
  final String? legacyCategory;
  final BaseUnit baseUnit;
  final List<VariantDetail> variants;
  final ProductPhotoInfo? photo;
  final SellableKind kind;
  final StockPolicy stockPolicy;
  final ChargeClass? chargeClass;
}

/// Input for one variant. [id]/[expectedVersion] are null for a new row
/// and set (both) when editing an existing one.
class VariantInput {
  const VariantInput({
    required this.label,
    required this.baseQuantity,
    required this.sellingPriceCentavos,
    this.barcode,
    this.cost,
    this.id,
    this.expectedVersion,
    this.pricing,
  });

  final String? id;
  final int? expectedVersion;
  final String label;
  final int baseQuantity;
  final int sellingPriceCentavos;
  final String? barcode;
  final VariantCost? cost;

  /// Required for services and charges; null for merchandise.
  final ServicePricingConfig? pricing;
}

/// Day 1 name, kept for existing callers.
typedef NewVariant = VariantInput;

/// Input for creating or updating a product.
class ProductInput {
  const ProductInput({
    required this.name,
    this.sku = '',
    required this.baseUnit,
    required this.variants,
    this.alias,
    this.categoryId,
    this.kind = SellableKind.merchandise,
    this.stockPolicy,
    this.chargeClass,
  });

  final String name;
  final String? alias;

  /// Product code. Leave empty (the default): the repository assigns the
  /// next `TK-000001` code inside the create transaction. A non-empty
  /// value is kept as given (imports, demo data, existing tests). Ignored
  /// on update: a product's code never changes through editing.
  final String sku;

  /// NULL = Uncategorized.
  final String? categoryId;
  final BaseUnit baseUnit;
  final List<VariantInput> variants;
  final SellableKind kind;

  /// null = [StockPolicy.defaultFor] the kind.
  final StockPolicy? stockPolicy;

  /// Required for [SellableKind.charge]; must be null otherwise.
  final ChargeClass? chargeClass;
}

/// Day 1 name, kept for existing callers.
typedef NewProduct = ProductInput;

class CategoryView {
  const CategoryView({
    required this.id,
    required this.name,
    required this.version,
    required this.activeProductCount,
  });

  final String id;
  final String name;
  final int version;
  final int activeProductCount;
}

/// Input normalization shared by writes and search.
abstract final class ProductNormalizer {
  static const maxNameLength = 200;
  static const maxSkuLength = 64;
  static const maxLabelLength = 100;
  static const maxCategoryLength = 60;
  static const maxBarcodeLength = 64;

  static String sku(String raw) => raw.trim().toUpperCase();

  /// Automatic product codes: `TK-` and at least six digits.
  static const productCodePrefix = 'TK-';
  static String productCode(int n) =>
      '$productCodePrefix${n.toString().padLeft(6, '0')}';

  /// Blank barcodes become null so "no barcode" is never a unique value.
  /// Leading zeroes are preserved (barcodes are text).
  static String? barcode(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static String? optionalText(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Display name: trimmed, inner whitespace collapsed.
  static String name(String raw) => raw.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Category uniqueness key.
  static String categoryKey(String raw) => SearchText.normalize(raw);

  /// Escapes LIKE wildcards; use together with `ESCAPE '\'`.
  static String escapeLike(String input) => input
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');
}
