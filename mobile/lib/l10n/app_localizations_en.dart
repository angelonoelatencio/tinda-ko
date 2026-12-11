// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TindaKo';

  @override
  String get greeting => 'Good day!';

  @override
  String get offlineStatus => 'Offline mode — saved on this phone';

  @override
  String get demoBanner => 'DEMO MODE — sample products and prices only';

  @override
  String get moduleSell => 'Sell';

  @override
  String get modulePrices => 'Prices';

  @override
  String get moduleCredit => 'Credit';

  @override
  String get moduleProducts => 'Products';

  @override
  String get moduleAddStock => 'Add Stock';

  @override
  String get moduleSales => 'Sales';

  @override
  String get notYetAvailableShort => 'Not available yet';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String comingSoonBody(String module) {
    return '$module is not available yet. It will be added in a future update.';
  }

  @override
  String get goBack => 'Go back';

  @override
  String get searchLabel => 'Search products';

  @override
  String get searchHint => 'Name, SKU or barcode';

  @override
  String get clearSearch => 'Clear search';

  @override
  String noResults(String query) {
    return 'No products found for \"$query\". Check the spelling or try another name.';
  }

  @override
  String get emptyCatalog => 'No products yet.';

  @override
  String productActions(String name) {
    return 'More actions for $name';
  }

  @override
  String get viewDetails => 'View details';

  @override
  String get detailsTitle => 'Product details';

  @override
  String get close => 'Close';

  @override
  String get fieldAlias => 'Other name';

  @override
  String get fieldSku => 'SKU';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldBaseUnit => 'Unit';

  @override
  String get fieldBarcode => 'Barcode';

  @override
  String get fieldPrices => 'Prices';

  @override
  String get noBarcode => 'No barcode';

  @override
  String get unitPiece => 'piece';

  @override
  String get unitGram => 'gram';

  @override
  String get unitMilliliter => 'milliliter';

  @override
  String get stockNotAvailable => 'Stock tracking is not available yet.';

  @override
  String variantPriceSemantics(String label, String price) {
    return '$label, $price';
  }

  @override
  String get loadError =>
      'Could not load data. Please close and reopen the app.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageFilipino => 'Filipino';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get textSizeNote => 'Adds to your phone\'s own font size setting.';

  @override
  String get settingsMode => 'Display mode';

  @override
  String get modeSimple => 'Simple';

  @override
  String get modeOwner => 'Owner view';

  @override
  String get modeNote =>
      'Display preference only. This is not a password or security lock.';

  @override
  String get settingsAbout => 'About';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get offlineOnlyNote =>
      'This app works offline only. Data is saved on this phone and is not synced. Make a backup above and keep a copy off the phone.';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get editAction => 'Edit';

  @override
  String get deleteAction => 'Delete';

  @override
  String get renameAction => 'Rename';

  @override
  String get deleted => 'Deleted.';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardBody => 'Your changes have not been saved.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get setupTitle => 'Set up your store';

  @override
  String get setupBody =>
      'Enter your store\'s name. You can change it later in Settings. No account or internet is needed.';

  @override
  String get setupSave => 'Start using TindaKo';

  @override
  String get storeNameLabel => 'Store name';

  @override
  String get storeNameBlank => 'Please enter the store name.';

  @override
  String storeNameTooLong(int max) {
    return 'Use at most $max characters.';
  }

  @override
  String get renameStoreTitle => 'Change store name';

  @override
  String get settingsStore => 'Store';

  @override
  String get settingsCategories => 'Product categories';

  @override
  String get productsTitle => 'Products';

  @override
  String get addProduct => 'Add product';

  @override
  String get allCategories => 'All';

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get productsEmpty =>
      'No products yet. Tap \"Add product\" to add your first one.';

  @override
  String moreVariants(int count) {
    return '+$count more';
  }

  @override
  String get newProductTitle => 'New product';

  @override
  String get editProductTitle => 'Edit product';

  @override
  String get savedProduct => 'Saved.';

  @override
  String get fieldName => 'Product name';

  @override
  String get fieldAliases => 'Other names (separate with commas)';

  @override
  String get skuHelp =>
      'Short code for this product. It must be unique and is never reused.';

  @override
  String get generateSku => 'Make a SKU';

  @override
  String legacyCategoryNote(String name) {
    return 'Old category: \"$name\". Please choose a category.';
  }

  @override
  String get photoLabel => 'Photo';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get choosePhoto => 'Choose from gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoPermissionDenied =>
      'Camera or photo access was not allowed. You can allow it in the phone\'s settings.';

  @override
  String get photoUnavailable => 'Could not open the camera or gallery.';

  @override
  String get photoInvalid =>
      'That image cannot be used. Please try another photo.';

  @override
  String get photoRecovered => 'A photo taken earlier was recovered.';

  @override
  String get variantsHeader => 'Sizes and prices';

  @override
  String variantHeading(int number) {
    return 'Size $number';
  }

  @override
  String removeVariant(String label) {
    return 'Remove $label';
  }

  @override
  String get addVariant => 'Add size';

  @override
  String get fieldLabel => 'Size name (e.g. 250 mL, 1 pack)';

  @override
  String get fieldQuantity => 'Amount';

  @override
  String get fieldSellingPrice => 'Selling price';

  @override
  String get fieldBarcodeOptional => 'Barcode (optional)';

  @override
  String get ownerOnlyNote =>
      'Cost and profit are shown in Owner view only. This is a display setting, not security.';

  @override
  String get costSection => 'Purchase cost';

  @override
  String get costUnknown => 'Not known';

  @override
  String get costModeUnit => 'Per piece (tingi)';

  @override
  String get costModeBulk => 'Bulk (maramihan)';

  @override
  String get fieldUnitCost => 'Purchase cost';

  @override
  String get fieldBulkCost => 'Bulk purchase cost';

  @override
  String get fieldBulkQuantity => 'Bulk amount';

  @override
  String get fieldPackagingCost => 'Packaging per portion';

  @override
  String get packagingNote =>
      'Packaging is added to each portion. Estimates do not include spills or waste.';

  @override
  String get openCalculator => 'Price calculator';

  @override
  String get fieldProfit => 'Profit';

  @override
  String get fieldMargin => 'Margin';

  @override
  String get fieldMarkup => 'Markup';

  @override
  String profitSummary(String cost, String profit, String margin) {
    return 'Cost $cost · Profit $profit · Margin $margin';
  }

  @override
  String get profitUnknown => 'Profit unknown (no purchase cost entered).';

  @override
  String get belowCostWarning => 'The selling price is below cost.';

  @override
  String get confirmBelowCostTitle => 'Sell below cost?';

  @override
  String confirmBelowCostBody(String label) {
    return '$label is priced below what it costs. Save anyway?';
  }

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String deleteProductTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteProductBody =>
      'It will be removed from the product list and price lookup with all its sizes. Its history is kept.';

  @override
  String get calcTitle => 'Price calculator';

  @override
  String calcFor(String label) {
    return 'For: $label';
  }

  @override
  String get calcMarkupHelp =>
      'Markup is profit compared to cost. 20% markup on a ₱19.00 cost gives ₱22.80.';

  @override
  String get calcMarginHelp =>
      'Margin is the share of the selling price that is profit. A 20% margin on a ₱19.00 cost gives ₱23.75.';

  @override
  String get calcPercentLabel => 'Target percent';

  @override
  String get calcRounding => 'Round the price up to';

  @override
  String get roundCentavo => 'Centavo';

  @override
  String get roundPeso => 'Whole peso';

  @override
  String get calcPortionCost => 'Cost per portion';

  @override
  String get calcSuggested => 'Suggested price';

  @override
  String calcAtPrice(String price) {
    return 'At $price';
  }

  @override
  String calcAtCurrent(String price) {
    return 'At the current price $price';
  }

  @override
  String get calcApply => 'Use this price';

  @override
  String get calcNeedInputs =>
      'Enter the cost and a target percent to see a suggestion.';

  @override
  String get calcNeedQuantity => 'Enter this size\'s amount first.';

  @override
  String get calcMarginTooHigh => 'Margin must be below 100%.';

  @override
  String errInVariant(int number, String message) {
    return 'Size $number: $message';
  }

  @override
  String get errBlankName => 'Please enter the product name.';

  @override
  String get errTooLong => 'This is too long.';

  @override
  String get errBlankSku => 'Please enter a SKU, or tap \"Make a SKU\".';

  @override
  String get errDuplicateSku =>
      'This SKU is already used (or was used by a deleted product).';

  @override
  String get errNoVariants => 'Add at least one size with a price.';

  @override
  String get errBlankLabel => 'Please enter a size name.';

  @override
  String get errInvalidQuantity =>
      'Enter an amount above zero (whole grams, milliliters or pieces).';

  @override
  String get errInvalidAmount => 'Enter a valid peso amount, e.g. 23 or 23.50.';

  @override
  String get errAmountTooLarge => 'The amount is too large.';

  @override
  String get errInvalidCost => 'Please check the cost amounts.';

  @override
  String get errPortionExceedsBulk =>
      'This size is bigger than the bulk purchase.';

  @override
  String get errDuplicateBarcodeInForm => 'Two sizes have the same barcode.';

  @override
  String get errDuplicateBarcode =>
      'This barcode is already used (or was used by a deleted item).';

  @override
  String get errInvalidCategory =>
      'That category no longer exists. Please choose another.';

  @override
  String get errCategoryNameTaken =>
      'A category with this name already exists.';

  @override
  String get errBlankCategoryName => 'Please enter a category name.';

  @override
  String errCategoryInUse(int count) {
    return '$count products still use this category.';
  }

  @override
  String get errStaleVersion =>
      'This was changed on another screen. Please close it and open it again.';

  @override
  String get errNotFound => 'This item no longer exists.';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get addCategory => 'Add category';

  @override
  String get newCategoryTitle => 'New category';

  @override
  String get renameCategoryTitle => 'Rename category';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get categoriesEmpty =>
      'No categories yet. Tap \"Add category\" to add one.';

  @override
  String categoryProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
      zero: 'No products',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryTitle(String name) {
    return 'Delete category \"$name\"?';
  }

  @override
  String deleteCategoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products use this category. Move them to:',
      one: '1 product uses this category. Move it to:',
    );
    return '$_temp0';
  }

  @override
  String get deleteCategoryBody => 'No products will be deleted.';

  @override
  String get moveAndDelete => 'Move and delete';

  @override
  String get settingsBackup => 'Backup';

  @override
  String get backupNote =>
      'A backup copies your products, photos, settings and pending changes into one file. Save it, then keep a copy off this phone (for example on a computer). Uninstalling the app can erase data kept only on this phone.';

  @override
  String get backupPrivacyNote =>
      'The backup file is not encrypted and contains private store data. Keep it somewhere safe.';

  @override
  String get backupCreate => 'Make a backup';

  @override
  String get backupNever => 'No backup yet.';

  @override
  String backupLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String get backupInProgress => 'Making the backup…';

  @override
  String backupSaved(String file) {
    return 'Backup saved: $file';
  }

  @override
  String get backupCancelled => 'The backup was not saved.';

  @override
  String get backupFailed =>
      'The backup could not be made. Your data was not changed.';

  @override
  String get restoreAction => 'Restore from backup';

  @override
  String get restoreChecking => 'Checking the backup file…';

  @override
  String get restoreConfirmTitle => 'Replace all data with this backup?';

  @override
  String restoreConfirmBody(String store, String date, int count) {
    return 'Backup of $store from $date ($count products).\n\nEverything in TindaKo on this phone will be REPLACED by this backup. Changes made after $date will be lost. A safety copy of the current data is saved first.';
  }

  @override
  String get restoreConfirm => 'Replace data';

  @override
  String get restoreInProgress =>
      'Restoring the backup… Please do not close the app.';

  @override
  String get restoreDone => 'The backup was restored.';

  @override
  String get restoreFailedKept =>
      'The restore did not finish. Your previous data was kept.';

  @override
  String get restoreInterruptedRecovered =>
      'The last restore did not finish. Your previous data was kept.';

  @override
  String get backupErrNotArchive =>
      'This is not a TindaKo backup file, or it is damaged.';

  @override
  String get backupErrDamaged =>
      'The backup file is damaged (its checks do not match).';

  @override
  String get backupErrUnsafe =>
      'The file has unexpected content and was rejected.';

  @override
  String get backupErrNewer =>
      'This backup is from a newer TindaKo version. Update the app first.';

  @override
  String get backupErrWrongProfile =>
      'This backup is from the demo (or the real) store and cannot be restored here.';

  @override
  String get backupErrDifferentStore =>
      'This backup belongs to a different store. Restoring another store is not supported yet.';

  @override
  String get backupErrTooLarge => 'The backup file is too large.';
}
