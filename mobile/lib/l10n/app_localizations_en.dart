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

  @override
  String get errHasStock =>
      'This item still has stock. Count or adjust it to zero first.';

  @override
  String get errStockLocked =>
      'This item already has inventory, so its kind, stock setting and base unit can\'t change.';

  @override
  String get moduleInventory => 'Inventory';

  @override
  String invPieces(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n pieces',
      one: '$n piece',
    );
    return '$_temp0';
  }

  @override
  String get invBasePiece => 'piece';

  @override
  String get invStatusUninitialized => 'Not counted yet';

  @override
  String get invStatusInStock => 'In stock';

  @override
  String get invStatusLow => 'Low stock';

  @override
  String get invStatusOut => 'Out of stock';

  @override
  String get invKindProduct => 'Products';

  @override
  String get invKindFinished => 'Repacked';

  @override
  String get invKindSupply => 'Supplies';

  @override
  String get invKindContainer => 'Empty Bottles';

  @override
  String get invDocOpening => 'Opening Stock';

  @override
  String get invDocReceipt => 'Stock In';

  @override
  String get invDocAdjustment => 'Stock Adjustment';

  @override
  String get invDocCount => 'Stock Count';

  @override
  String get invDocRepack => 'Repack';

  @override
  String get invDocExchange => 'Bottle exchange';

  @override
  String get invDocCostCorrection => 'Cost correction';

  @override
  String get invDocReversal => 'Undo';

  @override
  String get invReasonCount => 'Count correction';

  @override
  String get invReasonDamage => 'Damaged';

  @override
  String get invReasonExpiry => 'Expired';

  @override
  String get invReasonLoss => 'Lost or missing';

  @override
  String get invReasonSupplierReturn => 'Returned to supplier';

  @override
  String get invReasonFound => 'Found stock';

  @override
  String get invReasonOther => 'Other (note required)';

  @override
  String get invReasonTitle => 'Reason';

  @override
  String get invAdds => 'Adds stock';

  @override
  String get invRemoves => 'Removes stock';

  @override
  String get invEitherWay => 'Adds or removes';

  @override
  String get invErrGeneric => 'Could not save. Nothing was changed.';

  @override
  String get invErrNotFound => 'This item no longer exists.';

  @override
  String get invErrStale =>
      'The stock changed while this was open. Close and open it again.';

  @override
  String get invErrNotTracked =>
      'This item is not stock-tracked (service, charge or not counted).';

  @override
  String get invErrAlreadyMapped => 'That size or link is already set up.';

  @override
  String get invErrDimension => 'These units don\'t match (e.g. grams and mL).';

  @override
  String get invErrAlreadyInitialized =>
      'Opening stock was already recorded. Use Stock Count or Adjustment instead.';

  @override
  String get invErrNotInitialized => 'Record the opening stock first.';

  @override
  String get invErrInsufficient =>
      'Not enough stock. Stock can never go below zero.';

  @override
  String get invErrQuantity => 'Enter a valid whole number.';

  @override
  String get invErrCost =>
      'Enter the cost, or choose \"I don\'t know the cost\".';

  @override
  String get invErrTooLarge => 'That number is too large.';

  @override
  String get invErrMixedCost =>
      'Some of this stock has no known cost. Correct the cost first.';

  @override
  String get invErrNotConserved =>
      'The amounts don\'t add up. Enter the waste if some was lost.';

  @override
  String get invErrConflict =>
      'This was already saved with different details. Close and try again.';

  @override
  String get invErrAlreadyReversed => 'This was already undone.';

  @override
  String get invErrReversalUnsafe =>
      'Stock moved after this, so it can\'t be undone exactly. Use an adjustment instead.';

  @override
  String get invErrNotReversible => 'This entry can\'t be undone.';

  @override
  String get invErrInactive => 'This item is inactive.';

  @override
  String get invErrContainer => 'Those bottles don\'t belong to that drink.';

  @override
  String get invErrNoteRequired => 'Please write a note.';

  @override
  String get invErrBatch => 'Too many lines at once (200 maximum).';

  @override
  String get invErrBlankLabel => 'Enter a name.';

  @override
  String get invErrDuplicateConsumption =>
      'This would deduct the same stock twice (it\'s already an add-on or the item itself).';

  @override
  String get invErrSameItem => 'Each item can appear only once here.';

  @override
  String get invErrReason => 'That reason doesn\'t fit adding or removing.';

  @override
  String get invErrHasHistory =>
      'This stock already has history, so its sizes can\'t change.';

  @override
  String get invErrTextTooLong => 'That text is too long.';

  @override
  String invAveragePer(String amount, String unit) {
    return 'Average cost $amount per $unit';
  }

  @override
  String get invCostUnknown => 'Cost unknown';

  @override
  String get invConfirmPost => 'Yes, save';

  @override
  String get invQuantityLabel => 'Quantity';

  @override
  String get invCostTitle => 'Cost';

  @override
  String get invCostTotal => 'Total cost';

  @override
  String get invCostPerUnit => 'Cost each';

  @override
  String invCostPerUnitOf(String unit) {
    return 'Cost per $unit';
  }

  @override
  String get invCostUnknownOption => 'I don\'t know the cost';

  @override
  String get invCostUnknownHint =>
      'The stock value will show as incomplete until you correct it.';

  @override
  String get invCostFreeHint => 'Type 0 only if it was free.';

  @override
  String get invPreviewTitle => 'After saving';

  @override
  String invPreviewNow(String quantity) {
    return 'Now: $quantity';
  }

  @override
  String invPreviewAfter(String quantity) {
    return 'New stock: $quantity';
  }

  @override
  String get invPreviewAfterMissing =>
      'Enter the quantity and cost to see the new stock.';

  @override
  String invPreviewValue(String before, String after) {
    return 'Value: $before → $after';
  }

  @override
  String invValueIncomplete(String amount) {
    return '$amount (incomplete)';
  }

  @override
  String invValueTotal(String amount) {
    return 'Stock value $amount';
  }

  @override
  String invUnknownQty(String quantity) {
    return '$quantity with unknown cost';
  }

  @override
  String get invNoteOptional => 'Note (optional)';

  @override
  String get invNoteRequired => 'Note (required)';

  @override
  String get invNewItem => 'New stock item';

  @override
  String get invEditItem => 'Edit stock item';

  @override
  String get invItemType => 'What will you count?';

  @override
  String get invSupplyHint => 'Paper, cups, plates used for services';

  @override
  String get invContainerHint =>
      'Returnable bottles, counted separately from drinks';

  @override
  String get invNoCandidates =>
      'No counted products found. Products must be merchandise with a counted stock setting.';

  @override
  String get invChange => 'Change';

  @override
  String get invPickSizes => 'Choose the sizes';

  @override
  String get invSizeHasStock => 'Already has stock set up';

  @override
  String invSizeUses(String quantity) {
    return 'Each one uses $quantity';
  }

  @override
  String get invShared => 'One shared stock for these sizes';

  @override
  String get invSharedOn =>
      'Sold from one bulk stock (e.g. oil by 250 mL and 500 mL from one 5 L).';

  @override
  String get invSharedOff => 'Each size is counted on its own.';

  @override
  String get invFinished => 'Repacked in the store';

  @override
  String get invFinishedHint => 'Packs made from bulk stock with Repack.';

  @override
  String get invCountPieces => 'Count these in pieces';

  @override
  String get invMeasuredIn => 'Counted in';

  @override
  String get invItemName => 'Name';

  @override
  String get invPoolLabelOptional => 'Extra name (optional, e.g. \"bulk\")';

  @override
  String get invThreshold => 'Low stock level';

  @override
  String get invThresholdHint =>
      'Shown as Low Stock at or below this. 0 turns the warning off.';

  @override
  String get invThresholdOff => 'No low-stock warning';

  @override
  String invThresholdValue(String quantity) {
    return 'Low stock at $quantity';
  }

  @override
  String get invActive => 'Active';

  @override
  String get invInactive => 'Inactive';

  @override
  String get invOpeningTitle => 'Opening Stock';

  @override
  String get invOpeningHint =>
      'Count what is on the shelf now. Enter 0 if there is none.';

  @override
  String invOpeningConfirm(String item, String quantity) {
    return 'Record $quantity as the opening stock of $item? This is done only once.';
  }

  @override
  String get invSaveOpening => 'Save opening stock';

  @override
  String get invCountedNow => 'Counted now';

  @override
  String get invCountTitle => 'Stock Count';

  @override
  String get invCountMatches => 'Matches the records';

  @override
  String invCountDifference(String quantity) {
    return 'Difference: $quantity';
  }

  @override
  String invCountConfirm(String counted, String difference) {
    return 'Counted $counted. Change: $difference. Save?';
  }

  @override
  String get invSurplusCostHint =>
      'There is more than recorded. What did the extra cost?';

  @override
  String get invSaveCount => 'Save count';

  @override
  String get invAdjustTitle => 'Stock Adjustment';

  @override
  String invAdjustConfirm(String reason, String quantity, String item) {
    return '$reason: $quantity of $item. Save?';
  }

  @override
  String get invQuantityToAdd => 'Quantity to add';

  @override
  String get invQuantityToRemove => 'Quantity to remove';

  @override
  String get invSaveAdjustment => 'Save adjustment';

  @override
  String get invStockInTitle => 'Stock In';

  @override
  String get invStockInScan => 'Stock In by Scan';

  @override
  String get invAddItem => 'Find item';

  @override
  String get invNoLines => 'Scan or find the items you received.';

  @override
  String get invRemoveLine => 'Remove line';

  @override
  String get invStartAtZero => 'The shelf was empty before this';

  @override
  String get invStartAtZeroHint =>
      'No opening stock yet. Tick only if there was none; otherwise count it first.';

  @override
  String get invNeedsOpening =>
      'Some items have no opening stock. Count them first, or confirm the shelf was empty.';

  @override
  String get invSupplierReference => 'Supplier / receipt no. (optional)';

  @override
  String get invAddLineFirst => 'Add at least one item.';

  @override
  String invLineError(String item, String error) {
    return '$item: $error';
  }

  @override
  String invKnownCostTotal(String amount) {
    return 'Total cost: $amount';
  }

  @override
  String get invSomeCostUnknown => 'Some costs are unknown.';

  @override
  String get invSaveStockIn => 'Save stock in';

  @override
  String get invDiscardTitle => 'Discard this list?';

  @override
  String get invDiscardBody => 'The items you entered will not be saved.';

  @override
  String get invDiscard => 'Discard';

  @override
  String get invKeepEditing => 'Keep editing';

  @override
  String get invScanNoPool => 'This size has no stock set up yet.';

  @override
  String get invScanDeleted =>
      'This barcode belongs to a deleted item. It can\'t be stocked.';

  @override
  String get invScanUnknownUseScanner =>
      'Unknown barcode. Use \"Stock In by Scan\" to register it first.';

  @override
  String invScanUnknown(String code) {
    return 'Unknown barcode $code';
  }

  @override
  String get invScanNotTracked =>
      'This item\'s stock is not counted (service, charge or not tracked). Nothing to add.';

  @override
  String get invSetUpStock => 'Set up stock';

  @override
  String invScanConfirm(String quantity, String item) {
    return 'Add $quantity to $item?';
  }

  @override
  String invScanSaved(String quantity) {
    return 'Saved: $quantity';
  }

  @override
  String get invPickItem => 'Choose item';

  @override
  String get invPickSize => 'Choose product size';

  @override
  String get invEmpty =>
      'No stock items yet. Tap \"New stock item\" to start counting.';

  @override
  String get invEmptySearch => 'Nothing matches.';

  @override
  String invItemActions(String item) {
    return 'Actions for $item';
  }

  @override
  String invHomeAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count low or out',
      one: '1 low or out',
    );
    return '$_temp0';
  }

  @override
  String get invRepackTitle => 'Repack';

  @override
  String get invRepackSourceQty => 'Amount used from bulk';

  @override
  String get invRepackOutputs => 'Packs made';

  @override
  String get invRepackAddOutput => 'Add pack type';

  @override
  String get invRepackMade => 'Number made';

  @override
  String get invRepackPerPiece => 'Bulk amount in each piece';

  @override
  String get invRepackWasteLabel => 'Waste (spilled or lost)';

  @override
  String get invRepackWasteHint =>
      'Its cost is removed from stock value, not added to the packs.';

  @override
  String get invRepackPackagingNone => 'No tracked packaging';

  @override
  String get invRepackPackagingHint =>
      'Bottles or bags from Supplies; their cost goes into the packs.';

  @override
  String get invRepackPackagingQty => 'Packaging used';

  @override
  String invRepackNotConserved(String used, String accounted) {
    return 'Used $used, but packs and waste add up to $accounted.';
  }

  @override
  String get invRepackIncomplete => 'Fill in the amounts first.';

  @override
  String invRepackUses(String quantity, String item) {
    return 'Uses $quantity of $item';
  }

  @override
  String invRepackWaste(String quantity) {
    return 'Waste: $quantity';
  }

  @override
  String invRepackWasteValue(String amount) {
    return 'Value removed as waste: $amount';
  }

  @override
  String get invSaveRepack => 'Save repack';

  @override
  String get invExchangeTitle => 'Bottle exchange with supplier';

  @override
  String get invExchangePickDrink => 'Choose the drink received.';

  @override
  String get invExchangeNoDrinks =>
      'No drinks use these bottles yet. Link them first.';

  @override
  String get invExchangeFull => 'Full drinks received';

  @override
  String get invExchangeEmpties => 'Empty bottles given back';

  @override
  String invExchangeConfirm(String quantity, String item, String empties) {
    return 'Receive $quantity of $item and give back $empties empties?';
  }

  @override
  String get invSaveExchange => 'Save exchange';

  @override
  String get invCostCorrectionTitle => 'Cost correction';

  @override
  String get invCostCorrectionHint =>
      'Changes only the value, not the quantity. The old entries stay in the history.';

  @override
  String invCostResolveQty(String quantity) {
    return 'Quantity now given a cost (up to $quantity)';
  }

  @override
  String get invCostNewTotal => 'Correct total value';

  @override
  String invCostCurrentTotal(String amount) {
    return 'Now $amount';
  }

  @override
  String invCostCorrectionConfirm(String before, String after) {
    return 'Change the stock value from $before to $after?';
  }

  @override
  String get invSaveCorrection => 'Save correction';

  @override
  String get invLinksAction => 'Linked items';

  @override
  String get invContainerLinksTitle => 'Drinks in these bottles';

  @override
  String get invContainerLinksHint =>
      'Full bottles are counted in the drink\'s own stock; these are the empties.';

  @override
  String get invSupplyLinksTitle => 'Used by';

  @override
  String get invSupplyLinksHint =>
      'Shown as a preview now. Sales will deduct supplies when selling is available.';

  @override
  String get invNoLinks => 'Nothing linked yet.';

  @override
  String get invAddLink => 'Link a product';

  @override
  String invUsesPerUnit(String quantity) {
    return 'Uses $quantity each';
  }

  @override
  String invSupplyPerUnitTitle(String item) {
    return 'How much does one $item use?';
  }

  @override
  String get invUnlinkTitle => 'Remove link?';

  @override
  String invUnlinkBody(String item) {
    return '$item will no longer be linked.';
  }

  @override
  String get invUnlink => 'Remove link';

  @override
  String get invRecentMovements => 'Latest movements';

  @override
  String get invNoMovements => 'No movements yet.';

  @override
  String invMovementQty(String change, String after) {
    return '$change → $after';
  }

  @override
  String invMovementValue(String amount) {
    return 'Value $amount';
  }

  @override
  String get invReversedTag => 'undone';

  @override
  String get invHistoryTitle => 'Stock Movements';

  @override
  String get invMovementActions => 'Movement actions';

  @override
  String get invReverseTitle => 'Undo this entry?';

  @override
  String invReverseBody(String entry) {
    return 'A new entry will undo this $entry exactly. The original stays in the history.';
  }

  @override
  String get invReverse => 'Undo';

  @override
  String get invReversed => 'Undone.';

  @override
  String get invShowMore => 'Show more';

  @override
  String get invValuationTitle => 'Inventory Value';

  @override
  String get invValuationIncomplete =>
      'Incomplete: some stock has no known cost or was never counted.';

  @override
  String invValuationPools(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stock items',
      one: '1 stock item',
    );
    return '$_temp0';
  }

  @override
  String invValuationUnknownPools(int count) {
    return '$count with unknown cost';
  }

  @override
  String invValuationUncounted(int count) {
    return '$count not counted yet';
  }

  @override
  String get invValuationNote =>
      'Purchase cost of stock on hand. Services, fees and customer bottle deposits are not included. This is not profit.';

  @override
  String get scanTestFoundSound => 'Test Success Sound';

  @override
  String get scanTestUnknownSound => 'Test Not Found Sound';

  @override
  String get errAddonDoubleStock =>
      'This add-on uses the same stock as a supply already linked to this item, so one sale would deduct it twice. Remove the supply link first.';

  @override
  String get invDocSale => 'Sale';

  @override
  String get invDocDepositRefund => 'Bottle deposit refund';

  @override
  String get invErrOwnedBySales =>
      'This came from a sale or a deposit refund. Undo it from Sales (Mga Benta) so the money and deposit are undone too.';

  @override
  String get posScan => 'Scan items';

  @override
  String get posSearch => 'Search item';

  @override
  String get posCartEmpty => 'The cart is empty. Scan or search an item.';

  @override
  String get posTotal => 'Total';

  @override
  String get posCheckout => 'Pay';

  @override
  String get posClearCart => 'Clear cart';

  @override
  String get posClearConfirm =>
      'Remove all items from the cart? Nothing is sold and stock does not change.';

  @override
  String posItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get posEditLine => 'Change';

  @override
  String get posRemoveLine => 'Remove';

  @override
  String get posMoreActions => 'More actions';

  @override
  String get posIncrease => 'Add one';

  @override
  String get posDecrease => 'Remove one';

  @override
  String posPriceChanged(String before, String now) {
    return 'Price changed: was $before, now $now';
  }

  @override
  String get posAcceptPrices => 'Use new prices';

  @override
  String posDepositLine(int count, String rate) {
    return 'Deposit: $count × $rate (refundable)';
  }

  @override
  String posEmptiesLine(int count) {
    return 'Empty bottles returned: $count';
  }

  @override
  String posAdded(String name) {
    return 'Added: $name';
  }

  @override
  String get posAddOneMore => '+1 more';

  @override
  String get posGoToCart => 'Done – go to cart';

  @override
  String get posAddToCart => 'Add to cart';

  @override
  String get posQuantity => 'Quantity';

  @override
  String get posEmptiesReturned => 'Empty bottles returned';

  @override
  String posDepositHint(String rate) {
    return 'Deposit $rate for each bottle not returned. Refundable later.';
  }

  @override
  String posServiceQuantity(String unit) {
    return 'How many ($unit)';
  }

  @override
  String get posMinutes => 'Minutes';

  @override
  String get posManualAmount => 'Amount (₱)';

  @override
  String posManualRange(String min, String max) {
    return 'From $min to $max';
  }

  @override
  String get posAddons => 'Add-ons';

  @override
  String get posRequired => 'Required';

  @override
  String posLineTotal(String amount) {
    return 'Line total: $amount';
  }

  @override
  String posStockLeft(int count) {
    return '$count left';
  }

  @override
  String get posNoStockSetup => 'Stock not set up';

  @override
  String get posScanDeleted => 'This item was deleted. It cannot be sold.';

  @override
  String posScanUnknown(String code) {
    return 'Not registered: $code. Register it or link it to an item, then add it.';
  }

  @override
  String get posChooseFirst => 'Choose the options, then add.';

  @override
  String get posNoResults => 'No matching items';

  @override
  String get payTitle => 'Payment';

  @override
  String get payCash => 'Cash';

  @override
  String get payGcash => 'GCash';

  @override
  String get payCashReceived => 'Cash received';

  @override
  String get payChange => 'Change';

  @override
  String get payExact => 'Exact';

  @override
  String payGcashConfirm(String amount) {
    return 'I checked my GCash app: $amount was received';
  }

  @override
  String get payGcashNote =>
      'TindaKo does not connect to GCash. Check the payment on your phone first.';

  @override
  String get payReference => 'GCash reference (optional)';

  @override
  String get payZeroConfirm => 'The total is ₱0.00. Record it as a free sale';

  @override
  String get payComplete => 'Complete sale';

  @override
  String payShort(String amount) {
    return 'Not enough: $amount more needed';
  }

  @override
  String payDepositIncluded(String amount) {
    return 'Includes refundable deposit $amount';
  }

  @override
  String get saleDoneTitle => 'Sale complete';

  @override
  String saleReceipt(String number) {
    return 'Receipt $number';
  }

  @override
  String saleGiveChange(String amount) {
    return 'Give change: $amount';
  }

  @override
  String get saleNotOfficial =>
      'Store summary only – not an official receipt or BIR invoice.';

  @override
  String get saleNew => 'New sale';

  @override
  String get salesSearch => 'Search receipt no. or item';

  @override
  String get salesToday => 'Today';

  @override
  String get salesAllDates => 'All dates';

  @override
  String get salesAll => 'All';

  @override
  String get salesEmpty => 'No sales yet';

  @override
  String get salesViewDetails => 'View details';

  @override
  String get salesRefundDeposit => 'Refund deposit';

  @override
  String get salesReverse => 'Reverse sale';

  @override
  String get salesReversed => 'Reversed';

  @override
  String get salesDailyTitle => 'Today\'s totals';

  @override
  String salesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '1 sale',
    );
    return '$_temp0';
  }

  @override
  String get salesGross => 'Sales';

  @override
  String get salesReversals => 'Reversals';

  @override
  String get salesNet => 'Net sales';

  @override
  String get salesCashNet => 'Cash (net)';

  @override
  String get salesGcashNet => 'GCash (net)';

  @override
  String get salesDepositsHeld => 'Deposits held (to refund)';

  @override
  String get salesKnownCost => 'Known cost';

  @override
  String get salesCostIncomplete => 'Some costs are unknown';

  @override
  String salesReference(String reference) {
    return 'Ref: $reference';
  }

  @override
  String salesReversalReason(String reason) {
    return 'Reversed: $reason';
  }

  @override
  String salesRefundRow(int count, String amount) {
    return '$count bottle(s) refunded: $amount';
  }

  @override
  String get salesUndoRefund => 'Undo refund';

  @override
  String get refundBottles => 'Bottles returned now';

  @override
  String refundRemaining(int count) {
    return '$count bottle(s) can still be refunded';
  }

  @override
  String refundAmount(String amount) {
    return 'Give back: $amount';
  }

  @override
  String get refundBottlesReceived => 'I have the empty bottles';

  @override
  String get refundMoneyGiven => 'I gave the money back';

  @override
  String get refundConfirm => 'Record refund';

  @override
  String get refundMethod => 'Paid back with';

  @override
  String get reverseReason => 'Reason';

  @override
  String get reverseGoods => 'The items (and bottles) are back in the store';

  @override
  String get reverseMoney => 'The money was returned';

  @override
  String get reverseWarning =>
      'The whole sale is undone: stock, money and deposits go back.';

  @override
  String homeTodaySales(String amount) {
    return 'Today: $amount';
  }

  @override
  String get saleErrEmptyCart => 'The cart is empty.';

  @override
  String get saleErrTooManyLines => 'The cart is full. Finish this sale first.';

  @override
  String saleErrUnavailable(String name) {
    return '$name can no longer be sold.';
  }

  @override
  String get saleErrInvalidQuantity => 'Check the quantity.';

  @override
  String saleErrServiceInput(String name) {
    return 'Enter how many or the amount for $name.';
  }

  @override
  String saleErrManualRange(String name) {
    return 'The amount for $name is outside the allowed range.';
  }

  @override
  String saleErrAddon(String name) {
    return 'Check the add-ons of $name.';
  }

  @override
  String saleErrDuplicate(String name) {
    return '$name would take the same stock twice. Fix its add-ons or supplies in Products.';
  }

  @override
  String saleErrAmbiguousSupply(String name) {
    return '$name is timed and uses supplies; supply use cannot be computed. Remove its supply link.';
  }

  @override
  String saleErrStockSetup(String name) {
    return 'Set up the stock of $name in Inventory first.';
  }

  @override
  String saleErrInsufficient(String name) {
    return 'Not enough stock: $name.';
  }

  @override
  String saleErrDepositSetup(String name) {
    return '$name has a deposit but no empty-bottle stock. Link it in Inventory.';
  }

  @override
  String get saleErrExcessEmpties => 'More empty bottles than items bought.';

  @override
  String get saleErrQuoteChanged =>
      'Prices or stock changed. Check the cart again.';

  @override
  String get saleErrTooLarge => 'The amount is too large.';

  @override
  String get saleErrPaymentShort => 'The cash received is less than the total.';

  @override
  String get saleErrGcash => 'Confirm that the GCash payment was received.';

  @override
  String get saleErrZero => 'Confirm the free sale.';

  @override
  String get saleErrConflict =>
      'This sale was already recorded differently. Start a new sale.';

  @override
  String get saleErrNotFound => 'Not found.';

  @override
  String get saleErrAlreadyReversed => 'Already reversed.';

  @override
  String get saleErrReversalUnsafe =>
      'Stock moved after this sale, so it can no longer be reversed exactly. Use Return Sale instead.';

  @override
  String get saleErrHasRefunds =>
      'Undo the deposit refunds of this sale first.';

  @override
  String get saleErrNothingToRefund => 'No deposit to refund on this item.';

  @override
  String get saleErrRefundExceeds => 'More bottles than can still be refunded.';

  @override
  String get saleErrConfirm => 'Tick both confirmations first.';

  @override
  String get saleErrReason => 'Enter a reason.';

  @override
  String get saleErrTooLong => 'The text is too long.';

  @override
  String get saleErrGeneric =>
      'Could not save. Nothing was recorded; try again.';

  @override
  String get salesPickDate => 'Pick a date';

  @override
  String get posSearchInstead => 'Search item instead';

  @override
  String get fieldProductCode => 'Product Code';

  @override
  String get invDocSaleReturn => 'Sale return';

  @override
  String get saleErrAlreadyReturned => 'This sale was already returned.';

  @override
  String saleErrDisposition(String name) {
    return 'Choose if $name goes back to stock or not.';
  }

  @override
  String saleErrCannotRestock(String name) {
    return '$name is a supply that was used up. It cannot go back to stock.';
  }

  @override
  String get saleErrReturnUnsupported =>
      'Not enough empty bottles in stock to give back to the customer. Count the empties first, or ask the owner.';

  @override
  String get saleErrOpeningExists =>
      'The opening deposits were already entered. Use a correction instead.';

  @override
  String get saleErrLiabilityNegative =>
      'That would make the bottles owed less than zero.';

  @override
  String get posScanSameHint =>
      'Same item again? Move the barcode away for a moment, or tap +1 more.';

  @override
  String get invSetupTitle => 'Set Up Stock';

  @override
  String get invSetupAction => 'Set Up Stock';

  @override
  String get invSetupEmpty => 'All tracked products are ready to sell.';

  @override
  String get invSetupNoPool => 'No stock yet: choose own or shared stock';

  @override
  String get invSetupNotCounted => 'Not counted yet: enter the opening stock';

  @override
  String get invSetupInactive => 'Stock is turned off';

  @override
  String get invSetupZero => 'Out of stock: stock in when it arrives';

  @override
  String get invSetupTurnOn => 'Turn stock back on';

  @override
  String get returnTitle => 'Return Sale';

  @override
  String get returnReason => 'Reason for Return';

  @override
  String get returnRestock => 'Back to Stock';

  @override
  String get returnNotRecoverable => 'Cannot Go Back to Stock';

  @override
  String get returnMoneyGiven => 'Money Returned to the customer';

  @override
  String get returnGoodsHandled =>
      'Items received back (or confirmed unusable)';

  @override
  String get returnDepositsReviewed =>
      'I checked the bottles and deposits above';

  @override
  String get returnTryReverse =>
      'Was this sale entered by mistake? Undo it exactly instead.';

  @override
  String returnMoneyBack(String amount, String method) {
    return 'Give back $amount by $method.';
  }

  @override
  String returnEmptiesBack(int count, String name) {
    return 'Give back $count empty $name the customer left.';
  }

  @override
  String returnDepositIncluded(String amount) {
    return 'The bottle deposit of $amount is included and cancelled.';
  }

  @override
  String get returnBlockedRefunds =>
      'Undo the bottle refunds of this sale first.';

  @override
  String returnBlockedEmpties(String name) {
    return 'Not enough empty $name in stock to give back.';
  }

  @override
  String returnDetail(String amount, String method, String reason) {
    return 'Returned: $amount by $method · $reason';
  }

  @override
  String returnCostLine(String recovered, String lost) {
    return 'Cost back in stock $recovered · lost $lost';
  }

  @override
  String get salesReturned => 'Returned';

  @override
  String get salesReturns => 'Returns';

  @override
  String get openingTitle => 'Opening Deposits';

  @override
  String get openingEmpty => 'No opening bottle deposits yet.';

  @override
  String get openingHint =>
      'Bottle deposits customers paid before TindaKo. Not a sale: no cash or stock moves.';

  @override
  String get openingContainer => 'Empty bottle';

  @override
  String get openingRate => 'Deposit per bottle';

  @override
  String get openingCount => 'Number of bottles';

  @override
  String get openingReference => 'Note or customer (optional)';

  @override
  String get openingAddRow => 'Add another rate';

  @override
  String get openingRemoveRow => 'Remove';

  @override
  String openingTotal(String amount) {
    return 'Total owed: $amount';
  }

  @override
  String get openingConfirm =>
      'The counts are right. This is entered once only.';

  @override
  String get openingSave => 'Save Opening Deposits';

  @override
  String get openingErrRows => 'Complete every row: bottle, deposit and count.';

  @override
  String get openingNoContainers =>
      'Add an empty-bottle stock item in Inventory first.';

  @override
  String openingOutstanding(int count, String amount) {
    return 'Remaining Deposit: $count · $amount';
  }

  @override
  String get openingAdjust => 'Correct the count';

  @override
  String get openingLess => 'Fewer';

  @override
  String get openingMore => 'More';

  @override
  String get openingRefundCount => 'Bottles brought back';

  @override
  String openingRefundAmount(String amount) {
    return 'Pay back $amount';
  }

  @override
  String get openingMoneyGiven => 'Money given to the customer';

  @override
  String get openingUndoBottles => 'The bottles went back to the customer';

  @override
  String get reviewTitle => 'Review Sales';

  @override
  String get reviewSales => 'Sales';

  @override
  String reviewReversals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count undone sales',
      one: '1 undone sale',
    );
    return '$_temp0';
  }

  @override
  String reviewReturns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count returns',
      one: '1 return',
    );
    return '$_temp0';
  }

  @override
  String get reviewMoney => 'Money';

  @override
  String get reviewOpeningRefunds => 'Opening deposits paid back';

  @override
  String get reviewCashMovement => 'Net cash movement (not a drawer count)';

  @override
  String get reviewDeposits => 'Bottle deposits';

  @override
  String get reviewDepositsIn => 'Deposits collected';

  @override
  String reviewOpeningRefundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opening refunds',
      one: '1 opening refund',
    );
    return '$_temp0';
  }

  @override
  String get reviewSaleDepositsOwed => 'Still owed (sales)';

  @override
  String get reviewOpeningOwed => 'Still owed (opening)';

  @override
  String get reviewReturnCost => 'Cost of returns';

  @override
  String get reviewCostIncomplete => 'Some costs are unknown.';

  @override
  String get reviewChecking => 'Checking records…';

  @override
  String get reviewNoIssues => 'No problems found in the records.';

  @override
  String reviewIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records need checking',
      one: '1 record needs checking',
    );
    return '$_temp0';
  }

  @override
  String get palistaTitle => 'Palista';

  @override
  String palistaTileSubtitle(String amount, int count) {
    return '$amount owed · $count customers';
  }

  @override
  String get custSearch => 'Search name, nickname or phone';

  @override
  String get custFilterOwing => 'With debt';

  @override
  String get custFilterPaid => 'Paid up';

  @override
  String get custFilterAll => 'All';

  @override
  String get custFilterArchived => 'Archived';

  @override
  String get custAdd => 'New customer';

  @override
  String get custEmpty => 'No customers here yet';

  @override
  String custOwes(String amount) {
    return 'Owes $amount';
  }

  @override
  String get custPaidUp => 'Paid up';

  @override
  String get custOverdue => 'Past due date';

  @override
  String get custOverLimit => 'Over credit limit';

  @override
  String get custActionView => 'View details';

  @override
  String get custActionRepay => 'Receive payment';

  @override
  String get custActionEdit => 'Edit';

  @override
  String get custActionArchive => 'Archive';

  @override
  String get custActionReactivate => 'Bring back to list';

  @override
  String get custMoreActions => 'More actions';

  @override
  String get custFormTitleNew => 'New customer';

  @override
  String get custFormTitleEdit => 'Edit customer';

  @override
  String get custName => 'Name';

  @override
  String get custAlias => 'Nickname (optional)';

  @override
  String get custPhone => 'Phone (optional)';

  @override
  String get custNotes => 'Private notes (optional)';

  @override
  String get custLimit => 'Credit limit (optional)';

  @override
  String get custLimitHelp => 'Blank = no limit. ₱0 = no new credit.';

  @override
  String get custTerm => 'Usual time to pay';

  @override
  String get custTermNone => 'No due date';

  @override
  String custTermDays(int days) {
    return '$days days';
  }

  @override
  String get custDuplicate =>
      'Another customer has this name. Add a nickname so you can tell them apart.';

  @override
  String get custSave => 'Save';

  @override
  String get custOwnerNote =>
      'Owner mode is not a lock: anyone holding the phone can turn it on (a PIN comes later).';

  @override
  String custArchiveConfirm(String name) {
    return 'Archive $name? The history is kept and you can bring them back.';
  }

  @override
  String get custBalance => 'Remaining debt';

  @override
  String custLimitShown(String amount) {
    return 'Credit limit: $amount';
  }

  @override
  String get custNoLimit => 'No credit limit';

  @override
  String custTermShown(int days) {
    return 'Usual time to pay: $days days';
  }

  @override
  String get custOpenItems => 'Still unpaid';

  @override
  String get custHistory => 'History';

  @override
  String get custPeriodAll => 'All';

  @override
  String get custPeriod30 => 'Last 30 days';

  @override
  String custBalanceBefore(String amount) {
    return 'Debt before this: $amount';
  }

  @override
  String custRunning(String amount) {
    return 'Debt $amount';
  }

  @override
  String custDue(String date) {
    return 'Due $date';
  }

  @override
  String custOriginalDate(String date) {
    return 'From the old notebook, $date';
  }

  @override
  String get custTotalCredit => 'Bought on credit';

  @override
  String get custTotalOpening => 'Opening debt';

  @override
  String get custTotalRepaid => 'Payments';

  @override
  String get custTotalRefunded => 'Money given back';

  @override
  String get custTotalCorrections => 'Corrections';

  @override
  String get custTotalCancelled => 'Cancelled by returns';

  @override
  String evtSaleCredit(String receipt) {
    return 'Credit sale #$receipt';
  }

  @override
  String get evtOpening => 'Opening debt';

  @override
  String get evtCorrectionUp => 'Correction (added)';

  @override
  String get evtCorrectionDown => 'Correction (reduced)';

  @override
  String get evtCorrectionUndo => 'Correction undone';

  @override
  String evtRepayment(String method) {
    return 'Payment ($method)';
  }

  @override
  String get evtRepaymentUndo => 'Payment undone';

  @override
  String evtSaleCancel(String receipt) {
    return 'Sale #$receipt cancelled';
  }

  @override
  String get evtUndone => 'Undone';

  @override
  String get evtUndoRepayment => 'Undo this payment';

  @override
  String get evtUndoCorrection => 'Undo this correction';

  @override
  String oblSale(String receipt) {
    return 'Receipt #$receipt';
  }

  @override
  String get oblCorrection => 'Correction';

  @override
  String oblRemaining(String left, String total) {
    return '$left of $total left';
  }

  @override
  String get repayTitle => 'Receive payment';

  @override
  String get repayAmount => 'Amount paid on the debt';

  @override
  String get repayFull => 'Whole debt';

  @override
  String get repayCashReceived => 'Cash received';

  @override
  String repayChange(String amount) {
    return 'Change: $amount';
  }

  @override
  String get repayPreview => 'Paid off (oldest first)';

  @override
  String repayAfter(String amount) {
    return 'Remaining debt after: $amount';
  }

  @override
  String get repayConfirm => 'Receive payment';

  @override
  String repayDone(String amount, String method, String left) {
    return 'Received $amount ($method). Remaining debt $left.';
  }

  @override
  String get repayNotReceipt => 'Not an official receipt.';

  @override
  String get repayDoneButton => 'Done';

  @override
  String get openingHelp =>
      'Debt from your old notebook. It is not a sale and moves no cash or stock.';

  @override
  String get openingAmount => 'Amount owed';

  @override
  String get openingDate => 'Date in the old notebook (optional)';

  @override
  String get openingNoDate => 'No date';

  @override
  String get openingPickDate => 'Choose date';

  @override
  String get openingNote => 'Note (optional)';

  @override
  String get openingOverLimit =>
      'This is over the credit limit. New credit stays blocked until the debt is lower.';

  @override
  String get correctTitle => 'Correct the debt';

  @override
  String get correctUp => 'Add';

  @override
  String get correctDown => 'Reduce';

  @override
  String get correctAmount => 'Amount';

  @override
  String get correctReason => 'Reason (required)';

  @override
  String get correctWarning =>
      'Not for payments or returned goods: use Receive payment or Return.';

  @override
  String get correctSave => 'Save correction';

  @override
  String get undoTitle => 'Undo';

  @override
  String undoMoneyBack(String amount, String method) {
    return 'I gave back $amount ($method)';
  }

  @override
  String undoDebtBack(String amount) {
    return 'The debt goes back up by $amount.';
  }

  @override
  String get undoConfirm => 'Undo';

  @override
  String get creditPay => 'On credit';

  @override
  String get creditCustomer => 'Customer';

  @override
  String get creditPickCustomer => 'Find customer';

  @override
  String get creditChangeCustomer => 'Change customer';

  @override
  String creditQuickAdd(String name) {
    return 'Add “$name” as a new customer';
  }

  @override
  String creditCurrentDebt(String amount) {
    return 'Current debt: $amount';
  }

  @override
  String get creditPaidNow => 'Paid now (optional)';

  @override
  String creditDepositNote(String amount) {
    return 'Bottle deposit $amount must be paid now.';
  }

  @override
  String creditNewDebt(String amount) {
    return 'New debt: $amount';
  }

  @override
  String creditResulting(String amount) {
    return 'Total debt after: $amount';
  }

  @override
  String get creditDue => 'Due date';

  @override
  String creditConfirm(String name) {
    return 'Put on $name\'s credit';
  }

  @override
  String creditDone(String name, String amount) {
    return 'Recorded. $name now owes $amount.';
  }

  @override
  String get settleCredit => 'On credit';

  @override
  String get settlePartly => 'Partly paid';

  @override
  String get settleSettled => 'Paid';

  @override
  String get salesFilterCredit => 'On credit';

  @override
  String saleDetailCustomer(String name) {
    return 'Customer: $name';
  }

  @override
  String saleDetailCredit(String credit, String left) {
    return 'On credit $credit · $left left';
  }

  @override
  String returnCreditCancel(String amount) {
    return 'Debt cancelled (not refunded): $amount';
  }

  @override
  String returnCreditRefund(String amount, String method) {
    return 'Give back $amount ($method)';
  }

  @override
  String get returnBlockedNoncash =>
      'A debt correction is applied to this sale. Undo that correction in Palista first.';

  @override
  String get reviewPalista => 'Palista (customer credit)';

  @override
  String get reviewCreditSales => 'Sales on credit (revenue)';

  @override
  String get reviewNewDebt => 'New debt from sales';

  @override
  String get reviewCollectionsCash => 'Debt payments, cash';

  @override
  String get reviewCollectionsGcash => 'Debt payments, GCash';

  @override
  String get reviewRepayRefundCash => 'Payments given back, cash';

  @override
  String get reviewRepayRefundGcash => 'Payments given back, GCash';

  @override
  String get reviewCreditCancelled => 'Debt cancelled by returns';

  @override
  String get reviewOpeningDebt => 'Opening debt (not a sale)';

  @override
  String get reviewCorrections => 'Debt corrections (no cash)';

  @override
  String get reviewReceivables => 'Total owed by customers (end of day)';

  @override
  String get credErrNameRequired => 'Type the customer\'s name.';

  @override
  String get credErrTooLong => 'That text is too long.';

  @override
  String get credErrAmount => 'Type an amount more than ₱0.';

  @override
  String get credErrTooLarge => 'That amount is too large.';

  @override
  String get credErrLimit => 'The credit limit is not valid.';

  @override
  String get credErrTerm => 'Choose a time to pay between 1 and 365 days.';

  @override
  String get credErrDate => 'That date is not valid.';

  @override
  String get credErrNotFound => 'This customer was not found.';

  @override
  String get credErrArchived =>
      'This customer is archived. Bring them back to the list first.';

  @override
  String get credErrBalanceNotZero =>
      'Only a customer with no debt can be archived.';

  @override
  String get credErrOpeningExists =>
      'This customer\'s opening debt was already recorded. Use Correct the debt instead.';

  @override
  String get credErrNothingToCredit =>
      'Nothing left to put on credit. Use Cash or GCash.';

  @override
  String get credErrDeposit =>
      'The bottle deposit must be paid now, not on credit.';

  @override
  String get credErrLimitExceeded =>
      'This goes over the customer\'s credit limit. Lower the amount or collect a payment first.';

  @override
  String get credErrExceedsBalance => 'That is more than the customer owes.';

  @override
  String get credErrPreviewChanged =>
      'The debt changed. Check the new breakdown and confirm again.';

  @override
  String get credErrPaymentShort => 'Cash received is less than the amount.';

  @override
  String get credErrGcash => 'Confirm that the GCash transfer arrived.';

  @override
  String get credErrConfirm => 'Please confirm first.';

  @override
  String get credErrReason => 'Type the reason.';

  @override
  String get credErrObligationCancelled =>
      'This payment went to a sale that was returned. It cannot be undone.';

  @override
  String get credErrRepaymentRefunded =>
      'Part of this payment was already given back. It cannot be undone.';

  @override
  String get credErrAlreadyUndone => 'This was already undone.';

  @override
  String get credErrNoncash =>
      'A debt correction is applied to this sale. Undo that correction in Palista first.';

  @override
  String get credErrConflict =>
      'This was already saved with different details. Start again.';

  @override
  String get debtOpeningTitle => 'Opening debt';

  @override
  String get debtOpeningConfirm =>
      'I checked this amount against the old notebook';

  @override
  String get debtOpeningSave => 'Record opening debt';

  @override
  String get custActionOpening => 'Opening debt';

  @override
  String get custActionCorrect => 'Correct the debt';

  @override
  String get creditNoCustomers => 'No customer found';

  @override
  String creditLimitLeft(String amount) {
    return 'Can still borrow $amount';
  }

  @override
  String get creditBlocked => 'No new credit for this customer';
}
