/// Why a product or category write was refused. The UI maps each code to a
/// localized, friendly message; repositories never show raw SQL errors.
enum ProductErrorCode {
  blankName,
  nameTooLong,
  blankSku,
  skuTooLong,
  duplicateSku,
  noVariants,
  blankLabel,
  labelTooLong,
  invalidQuantity,
  negativePrice,
  priceTooLarge,
  invalidCost,
  portionExceedsBulk,
  barcodeTooLong,

  /// Same barcode on two rows of one form.
  duplicateBarcodeInForm,

  /// Barcode already used by another (possibly deleted) item in the store.
  duplicateBarcode,
  invalidCategory,
  categoryNameTaken,
  blankCategoryName,
  categoryNameTooLong,
  categoryInUse,

  /// Someone (another screen) changed the record since it was opened.
  staleVersion,
  notFound,

  /// A variant id that does not belong to the product.
  invalidVariant,

  /// Services/charges need a valid pricing rule; merchandise has none.
  invalidPricing,

  /// Pricing unit missing, deleted or of the wrong kind (count vs time).
  invalidUnit,

  /// A charge needs a classification (packaging or other); others none.
  invalidChargeClass,

  /// The product or size still has stock on hand (inventory, v5).
  hasStock,

  /// Kind, stock policy or base unit cannot change once the product has
  /// stock pools.
  stockLocked,
}

class ProductException implements Exception {
  const ProductException(this.code, {this.variantIndex, this.count});

  final ProductErrorCode code;

  /// Index into the submitted variant list, when the error is row-specific.
  final int? variantIndex;

  /// For [ProductErrorCode.categoryInUse]: active products referencing it.
  final int? count;

  @override
  String toString() =>
      'ProductException(${code.name}'
      '${variantIndex == null ? '' : ', variant $variantIndex'})';
}
