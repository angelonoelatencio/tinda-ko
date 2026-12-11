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

  @override
  String get errInvalidPricing =>
      'Check the pricing rule for this service or charge.';

  @override
  String get errInvalidUnit => 'Choose a valid unit for this pricing rule.';

  @override
  String get errInvalidChargeClass => 'Choose what kind of charge this is.';

  @override
  String get scanTitle => 'Scan barcode';

  @override
  String get scanHint => 'Point the camera at the barcode.';

  @override
  String scanFound(String code) {
    return 'Barcode: $code';
  }

  @override
  String get scanUse => 'Use this code';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get scanTypeManually => 'Type the barcode';

  @override
  String get scanTorch => 'Flashlight';

  @override
  String get scanPermissionDenied =>
      'TindaKo cannot use the camera. Allow camera access in the phone\'s Settings, or type the barcode.';

  @override
  String get scanUnavailable =>
      'The camera is not available. Type the barcode instead.';

  @override
  String get errInvalidBarcodeText => 'Type the barcode without spaces.';

  @override
  String get scanReplaceTitle => 'Replace barcode?';

  @override
  String scanReplaceBody(String oldCode, String newCode) {
    return 'This size already has barcode $oldCode. Replace it with $newCode? Nothing is saved until you tap Save.';
  }

  @override
  String get replaceAction => 'Replace';

  @override
  String get lookupUnknownTitle => 'Barcode not found';

  @override
  String lookupUnknownBody(String code) {
    return 'No item uses $code yet.';
  }

  @override
  String get lookupSearch => 'Search by name';

  @override
  String get lookupNewProduct => 'Add as new product';

  @override
  String get lookupDeletedTitle => 'Deleted item';

  @override
  String lookupDeletedBody(String name) {
    return '$name was deleted and cannot be sold. Its barcode stays reserved.';
  }

  @override
  String get kindMerchandise => 'Product';

  @override
  String get kindService => 'Service';

  @override
  String get kindCharge => 'Charge';

  @override
  String get allKinds => 'All types';

  @override
  String get fieldKind => 'Type';

  @override
  String get fieldChargeClass => 'Kind of charge';

  @override
  String get chargeClassPackaging => 'Packaging (Balot/Lalagyan)';

  @override
  String get chargeClassOther => 'Other charge';

  @override
  String get packagingChargeNote =>
      'A packaging charge is money the customer pays. Your own cost of the bag or container goes in the product\'s packaging cost, so it is never counted twice.';

  @override
  String get servicesTitle => 'Mga Serbisyo';

  @override
  String get fieldPricingMode => 'How it is priced';

  @override
  String get pricingFixed => 'Fixed price';

  @override
  String get pricingPerQuantity => 'Per unit (e.g. per page)';

  @override
  String get pricingPerDuration => 'Per time (e.g. per hour)';

  @override
  String get pricingManual => 'Amount typed when selling';

  @override
  String get fieldPricingUnit => 'Unit';

  @override
  String fieldRatePer(String unit) {
    return 'Price per $unit';
  }

  @override
  String get fieldSuggestedAmount => 'Usual amount';

  @override
  String get fieldManualMin => 'Lowest allowed (optional)';

  @override
  String get fieldManualMax => 'Highest allowed (optional)';

  @override
  String servicePreview(String qty, String unit, String total) {
    return 'Example: $qty $unit = $total';
  }

  @override
  String get unitPack => 'pack';

  @override
  String get unitBottle => 'bottle';

  @override
  String get unitBag => 'bag';

  @override
  String get unitCup => 'cup';

  @override
  String get unitPlate => 'plate';

  @override
  String get unitPage => 'page';

  @override
  String get unitSession => 'session';

  @override
  String get unitKilogram => 'kilogram';

  @override
  String get unitLiter => 'liter';

  @override
  String get unitMinute => 'minute';

  @override
  String get unitHour => 'hour';

  @override
  String get dimCount => 'Count';

  @override
  String get dimMass => 'Weight';

  @override
  String get dimVolume => 'Volume';

  @override
  String get dimTime => 'Time';

  @override
  String get settingsUnits => 'Units';

  @override
  String get unitsTitle => 'Units';

  @override
  String get addUnit => 'Add unit';

  @override
  String get newUnitTitle => 'New unit';

  @override
  String get editUnitTitle => 'Edit unit';

  @override
  String get fieldUnitName => 'Unit name';

  @override
  String get fieldDimension => 'Measures';

  @override
  String get fieldFactor => 'Size in base units';

  @override
  String get factorHelp =>
      'Base units: 1 piece, 1 gram, 1 milliliter or 1 minute. Example: a 30-minute session is 30.';

  @override
  String get unitStandard => 'Standard unit';

  @override
  String get unitCustom => 'Your unit';

  @override
  String unitSize(String dimension, int factor) {
    return '$dimension · $factor';
  }

  @override
  String unitUsage(int count) {
    return 'Used by $count price rules';
  }

  @override
  String get deleteUnitTitle => 'Delete unit?';

  @override
  String deleteUnitBody(String name) {
    return 'Delete $name? This cannot be undone.';
  }

  @override
  String get errUnitLabelTaken => 'Another unit already has this name.';

  @override
  String get errUnitInUse =>
      'Prices use this unit. You can rename it, but to change its size create a new unit.';

  @override
  String get errUnitStandard => 'Standard units cannot be changed.';

  @override
  String get errUnitFactor => 'Enter a whole number from 1 to 100,000,000.';

  @override
  String get errUnitBlank => 'Enter a unit name.';

  @override
  String get addonsHeader => 'Dagdag Bayad (add-ons)';

  @override
  String get addonsEmpty => 'No add-ons.';

  @override
  String get addAddon => 'Add add-on';

  @override
  String get newAddonTitle => 'New add-on';

  @override
  String get editAddonTitle => 'Edit add-on';

  @override
  String get fieldAddonItem => 'Add-on item';

  @override
  String get fieldAppliesTo => 'Applies to';

  @override
  String get allSizes => 'All sizes';

  @override
  String get addonRequired => 'Always included';

  @override
  String get addonOptional => 'Optional';

  @override
  String get fieldChargePer => 'Charged';

  @override
  String get chargePerUnit => 'For each item ordered';

  @override
  String get chargePerLine => 'Once per order';

  @override
  String get fieldDefaultQty => 'Usual quantity';

  @override
  String get fieldMinQty => 'Minimum';

  @override
  String get fieldMaxQty => 'Maximum';

  @override
  String get addonActive => 'Offered';

  @override
  String addonSummary(String rule, String per, int min, int max) {
    return '$rule · $per · $min–$max';
  }

  @override
  String get deleteAddonTitle => 'Remove add-on?';

  @override
  String deleteAddonBody(String name) {
    return 'Remove $name from this product\'s add-ons?';
  }

  @override
  String get errAddonSelf => 'An item cannot be its own add-on.';

  @override
  String get errAddonCycle =>
      'This would make the items add each other in a loop.';

  @override
  String get errAddonDuplicate => 'This add-on is already linked.';

  @override
  String get errAddonBounds =>
      'Check the quantities: minimum ≤ usual ≤ maximum, and an always-included add-on needs a minimum of at least 1.';

  @override
  String get errAddonInactive => 'That item is no longer available.';

  @override
  String get depositHeader => 'Deposito sa Bote';

  @override
  String get depositNone => 'No bottle deposit.';

  @override
  String depositSummary(String label, String amount, int count) {
    return '$label: $amount each, $count per item';
  }

  @override
  String get depositFormTitle => 'Bottle deposit';

  @override
  String get setDeposit => 'Set deposit';

  @override
  String get removeDeposit => 'Remove deposit';

  @override
  String get fieldContainerLabel => 'Container (e.g. Bote)';

  @override
  String get fieldDepositAmount => 'Deposit per container';

  @override
  String get fieldContainersPerUnit => 'Containers per item';

  @override
  String get depositNote =>
      'The deposit is returned when the empty comes back. It is not sales income.';

  @override
  String get errDeposit =>
      'Check the container name, deposit amount and number of containers.';

  @override
  String get previewAction => 'Price preview';

  @override
  String get previewTitle => 'Price preview';

  @override
  String get previewNote => 'Preview only. Nothing is sold or saved.';

  @override
  String get previewSize => 'Size';

  @override
  String get previewQty => 'Quantity';

  @override
  String get previewReturned => 'May Dalang Bote (empties returned)';

  @override
  String previewDepositLine(int count, String amount) {
    return 'Deposit: $count × $amount';
  }

  @override
  String get previewTotal => 'Total';

  @override
  String get previewSales => 'Sales';

  @override
  String get previewDepositsHeld => 'Deposits held';

  @override
  String get previewRequiredMissing => 'An always-included add-on is missing.';

  @override
  String get previewInvalid => 'Check the quantities.';

  @override
  String get moduleFavorites => 'Paborito';

  @override
  String get favoritesTitle => 'Paborito (favorites)';

  @override
  String get favoritesEmpty =>
      'No favorites yet. Open an item\'s details and tap the star.';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get settingsFinancial => 'Cash In / Cash Out fees';

  @override
  String get financialTitle => 'Cash In / Cash Out fees';

  @override
  String get financialNote =>
      'Fee settings only. TindaKo does not connect to GCash or any e-wallet and never asks for PINs or OTPs.';

  @override
  String get financialEmpty => 'No fee settings yet.';

  @override
  String get addFinancialService => 'Add fee setting';

  @override
  String get newFinancialTitle => 'New fee setting';

  @override
  String get editFinancialTitle => 'Edit fee setting';

  @override
  String get cashIn => 'Cash In';

  @override
  String get cashOut => 'Cash Out';

  @override
  String get fieldProvider => 'Wallet or provider name';

  @override
  String get fieldDirection => 'Service';

  @override
  String get fieldCollection => 'How the fee is paid';

  @override
  String get collectionAdded => 'Customer pays fee on top';

  @override
  String get collectionDeducted => 'Fee taken from the cash given out';

  @override
  String get collectionSeparate => 'Fee paid separately';

  @override
  String get fieldActive => 'In use';

  @override
  String get feeTiersHeader => 'Bayad sa Serbisyo (fee tiers)';

  @override
  String get addTier => 'Add tier';

  @override
  String removeTier(int n) {
    return 'Remove tier $n';
  }

  @override
  String tierHeading(int n) {
    return 'Tier $n';
  }

  @override
  String get fieldTierFrom => 'From amount';

  @override
  String get fieldTierTo => 'Up to amount (blank = no limit)';

  @override
  String get feeFixed => 'Fixed fee';

  @override
  String get feePercent => 'Percent';

  @override
  String get fieldFee => 'Fee';

  @override
  String get fieldPercent => 'Percent (%)';

  @override
  String get fieldMinFee => 'Minimum fee (optional)';

  @override
  String get fieldMaxFee => 'Maximum fee (optional)';

  @override
  String tierSummary(String from, String to, String fee) {
    return '$from – $to: $fee';
  }

  @override
  String get noLimit => 'no limit';

  @override
  String get feePreviewHeader => 'Example';

  @override
  String get fieldPrincipal => 'Amount';

  @override
  String get previewFee => 'Fee';

  @override
  String get previewCashDrawer => 'Cash drawer';

  @override
  String get previewWallet => 'Wallet balance';

  @override
  String get previewFeeIncome => 'Fee income';

  @override
  String get deleteFinancialTitle => 'Delete fee setting?';

  @override
  String deleteFinancialBody(String name) {
    return 'Delete $name? This cannot be undone.';
  }

  @override
  String get errFeeProvider => 'Enter the wallet or provider name.';

  @override
  String get errFeeCollection =>
      'This way of paying the fee does not fit this service.';

  @override
  String get errFeeNoTiers => 'Add at least one tier.';

  @override
  String get errFeeBounds => 'Check the from/up to amounts of each tier.';

  @override
  String get errFeeOverlap =>
      'Tiers overlap. Each amount must fall in one tier only.';

  @override
  String get errFeeGap =>
      'There is a gap between tiers. The next tier must start one centavo after the previous one ends.';

  @override
  String get errFeeOpenTier => 'Only the last tier may have no upper limit.';

  @override
  String get errFeeValue => 'Check the fee amounts.';

  @override
  String get errFeeUnavailable => 'No tier covers this amount.';

  @override
  String feeMinShort(String amount) {
    return 'min $amount';
  }

  @override
  String feeMaxShort(String amount) {
    return 'max $amount';
  }

  @override
  String deleteDependentsNote(int addons, int deposits, int favorites) {
    return 'This also removes $addons add-on links, $deposits bottle deposits and $favorites favorites that use it.';
  }

  @override
  String get homeScanBarcode => 'Scan Barcode';

  @override
  String get homeScanHint => 'Check a price or add a new item';

  @override
  String get scanLookingUp => 'Looking it up…';

  @override
  String get scanLookupError =>
      'Could not look up this barcode. Please scan again.';

  @override
  String get scanResultPrice => 'Price';

  @override
  String get scanResultSize => 'Size';

  @override
  String scanResultBarcode(String code) {
    return 'Barcode $code';
  }

  @override
  String get scanFullDetails => 'Full details';

  @override
  String get scanDone => 'Done';

  @override
  String get scanRegister => 'Register as a new product';

  @override
  String get scanLinkExisting => 'Link to an existing product';

  @override
  String get scanAnotherProduct => 'Scan Another Product';

  @override
  String get scanRegistered => 'New product saved.';

  @override
  String get scanLinked => 'Barcode linked.';

  @override
  String get scanDeletedNoRegister =>
      'This barcode stays reserved for the deleted item, so it cannot be registered again.';

  @override
  String get linkTitle => 'Link barcode';

  @override
  String linkHint(String code) {
    return 'Choose the size that uses barcode $code.';
  }

  @override
  String get linkEmpty => 'No matching products.';

  @override
  String get linkNoBarcode => 'No barcode yet';

  @override
  String linkCurrentBarcode(String code) {
    return 'Barcode now: $code';
  }

  @override
  String get linkConfirm => 'Link';

  @override
  String linkConfirmBody(String code, String item) {
    return 'Use barcode $code for $item?';
  }

  @override
  String get settingsScanner => 'Scanner';

  @override
  String get scanSoundSetting => 'Beep when scanning';

  @override
  String get scanVolumeSetting => 'Beep volume';

  @override
  String scanVolumeValue(int percent) {
    return '$percent%';
  }

  @override
  String get scanVibrationSetting => 'Vibrate when scanning';

  @override
  String get scanTestSound => 'Test the beeps';

  @override
  String get scanFeedbackNote =>
      'One beep: the item was found. Two beeps: the barcode is not in the list.';
}
