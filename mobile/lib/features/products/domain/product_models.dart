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

/// One sellable size of a product as shown in price lookup.
class VariantPriceView {
  const VariantPriceView({
    required this.id,
    required this.label,
    required this.baseQuantity,
    required this.sellingPriceCentavos,
    this.barcode,
  });

  final String id;
  final String label;
  final int baseQuantity;
  final int sellingPriceCentavos;
  final String? barcode;
}

/// A product with all its active variants, sorted by base quantity.
class ProductPriceView {
  const ProductPriceView({
    required this.productId,
    required this.name,
    required this.sku,
    required this.baseUnit,
    required this.variants,
    this.alias,
    this.category,
  });

  final String productId;
  final String name;
  final String? alias;
  final String sku;
  final String? category;
  final BaseUnit baseUnit;
  final List<VariantPriceView> variants;
}

class NewVariant {
  const NewVariant({
    required this.label,
    required this.baseQuantity,
    required this.sellingPriceCentavos,
    this.barcode,
  });

  final String label;
  final int baseQuantity;
  final int sellingPriceCentavos;
  final String? barcode;
}

class NewProduct {
  const NewProduct({
    required this.name,
    required this.sku,
    required this.baseUnit,
    required this.variants,
    this.alias,
    this.category,
  });

  final String name;
  final String? alias;
  final String sku;
  final String? category;
  final BaseUnit baseUnit;
  final List<NewVariant> variants;
}

/// Input normalization shared by writes and search.
abstract final class ProductNormalizer {
  static String sku(String raw) => raw.trim().toUpperCase();

  /// Blank barcodes become null so "no barcode" is never a unique value.
  static String? barcode(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static String? optionalText(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Escapes LIKE wildcards; use together with `ESCAPE '\'`.
  static String escapeLike(String input) => input
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');
}
