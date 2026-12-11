import '../../../l10n/app_localizations.dart';
import '../domain/product_errors.dart';

/// Friendly, localized text for a refused product/category write.
String productErrorText(AppLocalizations l10n, ProductException e) {
  final message = switch (e.code) {
    ProductErrorCode.blankName => l10n.errBlankName,
    ProductErrorCode.nameTooLong => l10n.errTooLong,
    ProductErrorCode.blankSku => l10n.errBlankSku,
    ProductErrorCode.skuTooLong => l10n.errTooLong,
    ProductErrorCode.duplicateSku => l10n.errDuplicateSku,
    ProductErrorCode.noVariants => l10n.errNoVariants,
    ProductErrorCode.blankLabel => l10n.errBlankLabel,
    ProductErrorCode.labelTooLong => l10n.errTooLong,
    ProductErrorCode.invalidQuantity => l10n.errInvalidQuantity,
    ProductErrorCode.negativePrice => l10n.errInvalidAmount,
    ProductErrorCode.priceTooLarge => l10n.errAmountTooLarge,
    ProductErrorCode.invalidCost => l10n.errInvalidCost,
    ProductErrorCode.portionExceedsBulk => l10n.errPortionExceedsBulk,
    ProductErrorCode.barcodeTooLong => l10n.errTooLong,
    ProductErrorCode.duplicateBarcodeInForm => l10n.errDuplicateBarcodeInForm,
    ProductErrorCode.duplicateBarcode => l10n.errDuplicateBarcode,
    ProductErrorCode.invalidCategory => l10n.errInvalidCategory,
    ProductErrorCode.categoryNameTaken => l10n.errCategoryNameTaken,
    ProductErrorCode.blankCategoryName => l10n.errBlankCategoryName,
    ProductErrorCode.categoryNameTooLong => l10n.errTooLong,
    ProductErrorCode.categoryInUse => l10n.errCategoryInUse(e.count ?? 0),
    ProductErrorCode.staleVersion => l10n.errStaleVersion,
    ProductErrorCode.notFound => l10n.errNotFound,
    ProductErrorCode.invalidVariant => l10n.errStaleVersion,
    ProductErrorCode.invalidPricing => l10n.errInvalidPricing,
    ProductErrorCode.invalidUnit => l10n.errInvalidUnit,
    ProductErrorCode.invalidChargeClass => l10n.errInvalidChargeClass,
    ProductErrorCode.hasStock => l10n.errHasStock,
    ProductErrorCode.stockLocked => l10n.errStockLocked,
  };
  final row = e.variantIndex;
  return row == null ? message : l10n.errInVariant(row + 1, message);
}
