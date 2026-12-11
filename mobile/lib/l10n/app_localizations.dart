import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fil.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fil'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TindaKo'**
  String get appTitle;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Good day!'**
  String get greeting;

  /// No description provided for @offlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Offline mode — saved on this phone'**
  String get offlineStatus;

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO MODE — sample products and prices only'**
  String get demoBanner;

  /// No description provided for @moduleSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get moduleSell;

  /// No description provided for @modulePrices.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get modulePrices;

  /// No description provided for @moduleCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get moduleCredit;

  /// No description provided for @moduleProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get moduleProducts;

  /// No description provided for @moduleAddStock.
  ///
  /// In en, this message translates to:
  /// **'Add Stock'**
  String get moduleAddStock;

  /// No description provided for @moduleSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get moduleSales;

  /// No description provided for @notYetAvailableShort.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get notYetAvailableShort;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'{module} is not available yet. It will be added in a future update.'**
  String comingSoonBody(String module);

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @searchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get searchLabel;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, SKU or barcode'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No products found for \"{query}\". Check the spelling or try another name.'**
  String noResults(String query);

  /// No description provided for @emptyCatalog.
  ///
  /// In en, this message translates to:
  /// **'No products yet.'**
  String get emptyCatalog;

  /// No description provided for @productActions.
  ///
  /// In en, this message translates to:
  /// **'More actions for {name}'**
  String productActions(String name);

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get detailsTitle;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @fieldAlias.
  ///
  /// In en, this message translates to:
  /// **'Other name'**
  String get fieldAlias;

  /// No description provided for @fieldSku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get fieldSku;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldBaseUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get fieldBaseUnit;

  /// No description provided for @fieldBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get fieldBarcode;

  /// No description provided for @fieldPrices.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get fieldPrices;

  /// No description provided for @noBarcode.
  ///
  /// In en, this message translates to:
  /// **'No barcode'**
  String get noBarcode;

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'piece'**
  String get unitPiece;

  /// No description provided for @unitGram.
  ///
  /// In en, this message translates to:
  /// **'gram'**
  String get unitGram;

  /// No description provided for @unitMilliliter.
  ///
  /// In en, this message translates to:
  /// **'milliliter'**
  String get unitMilliliter;

  /// No description provided for @stockNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Stock tracking is not available yet.'**
  String get stockNotAvailable;

  /// No description provided for @variantPriceSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label}, {price}'**
  String variantPriceSemantics(String label, String price);

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load data. Please close and reopen the app.'**
  String get loadError;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageFilipino.
  ///
  /// In en, this message translates to:
  /// **'Filipino'**
  String get languageFilipino;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// No description provided for @textSizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get textSizeExtraLarge;

  /// No description provided for @textSizeNote.
  ///
  /// In en, this message translates to:
  /// **'Adds to your phone\'s own font size setting.'**
  String get textSizeNote;

  /// No description provided for @settingsMode.
  ///
  /// In en, this message translates to:
  /// **'Display mode'**
  String get settingsMode;

  /// No description provided for @modeSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get modeSimple;

  /// No description provided for @modeOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner view'**
  String get modeOwner;

  /// No description provided for @modeNote.
  ///
  /// In en, this message translates to:
  /// **'Display preference only. This is not a password or security lock.'**
  String get modeNote;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @offlineOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'This app works offline only. Data is saved on this phone and is not synced. Make a backup above and keep a copy off the phone.'**
  String get offlineOnlyNote;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @renameAction.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameAction;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get deleted;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes have not been saved.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your store'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your store\'s name. You can change it later in Settings. No account or internet is needed.'**
  String get setupBody;

  /// No description provided for @setupSave.
  ///
  /// In en, this message translates to:
  /// **'Start using TindaKo'**
  String get setupSave;

  /// No description provided for @storeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Store name'**
  String get storeNameLabel;

  /// No description provided for @storeNameBlank.
  ///
  /// In en, this message translates to:
  /// **'Please enter the store name.'**
  String get storeNameBlank;

  /// No description provided for @storeNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most {max} characters.'**
  String storeNameTooLong(int max);

  /// No description provided for @renameStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Change store name'**
  String get renameStoreTitle;

  /// No description provided for @settingsStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get settingsStore;

  /// No description provided for @settingsCategories.
  ///
  /// In en, this message translates to:
  /// **'Product categories'**
  String get settingsCategories;

  /// No description provided for @productsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsTitle;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @productsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products yet. Tap \"Add product\" to add your first one.'**
  String get productsEmpty;

  /// No description provided for @moreVariants.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String moreVariants(int count);

  /// No description provided for @newProductTitle.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProductTitle;

  /// No description provided for @editProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProductTitle;

  /// No description provided for @savedProduct.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get savedProduct;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get fieldName;

  /// No description provided for @fieldAliases.
  ///
  /// In en, this message translates to:
  /// **'Other names (separate with commas)'**
  String get fieldAliases;

  /// No description provided for @skuHelp.
  ///
  /// In en, this message translates to:
  /// **'Short code for this product. It must be unique and is never reused.'**
  String get skuHelp;

  /// No description provided for @generateSku.
  ///
  /// In en, this message translates to:
  /// **'Make a SKU'**
  String get generateSku;

  /// No description provided for @legacyCategoryNote.
  ///
  /// In en, this message translates to:
  /// **'Old category: \"{name}\". Please choose a category.'**
  String legacyCategoryNote(String name);

  /// No description provided for @photoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoLabel;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get choosePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @photoPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera or photo access was not allowed. You can allow it in the phone\'s settings.'**
  String get photoPermissionDenied;

  /// No description provided for @photoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera or gallery.'**
  String get photoUnavailable;

  /// No description provided for @photoInvalid.
  ///
  /// In en, this message translates to:
  /// **'That image cannot be used. Please try another photo.'**
  String get photoInvalid;

  /// No description provided for @photoRecovered.
  ///
  /// In en, this message translates to:
  /// **'A photo taken earlier was recovered.'**
  String get photoRecovered;

  /// No description provided for @variantsHeader.
  ///
  /// In en, this message translates to:
  /// **'Sizes and prices'**
  String get variantsHeader;

  /// No description provided for @variantHeading.
  ///
  /// In en, this message translates to:
  /// **'Size {number}'**
  String variantHeading(int number);

  /// No description provided for @removeVariant.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}'**
  String removeVariant(String label);

  /// No description provided for @addVariant.
  ///
  /// In en, this message translates to:
  /// **'Add size'**
  String get addVariant;

  /// No description provided for @fieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Size name (e.g. 250 mL, 1 pack)'**
  String get fieldLabel;

  /// No description provided for @fieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fieldQuantity;

  /// No description provided for @fieldSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get fieldSellingPrice;

  /// No description provided for @fieldBarcodeOptional.
  ///
  /// In en, this message translates to:
  /// **'Barcode (optional)'**
  String get fieldBarcodeOptional;

  /// No description provided for @ownerOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Cost and profit are shown in Owner view only. This is a display setting, not security.'**
  String get ownerOnlyNote;

  /// No description provided for @costSection.
  ///
  /// In en, this message translates to:
  /// **'Purchase cost'**
  String get costSection;

  /// No description provided for @costUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not known'**
  String get costUnknown;

  /// No description provided for @costModeUnit.
  ///
  /// In en, this message translates to:
  /// **'Per piece (tingi)'**
  String get costModeUnit;

  /// No description provided for @costModeBulk.
  ///
  /// In en, this message translates to:
  /// **'Bulk (maramihan)'**
  String get costModeBulk;

  /// No description provided for @fieldUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Purchase cost'**
  String get fieldUnitCost;

  /// No description provided for @fieldBulkCost.
  ///
  /// In en, this message translates to:
  /// **'Bulk purchase cost'**
  String get fieldBulkCost;

  /// No description provided for @fieldBulkQuantity.
  ///
  /// In en, this message translates to:
  /// **'Bulk amount'**
  String get fieldBulkQuantity;

  /// No description provided for @fieldPackagingCost.
  ///
  /// In en, this message translates to:
  /// **'Packaging per portion'**
  String get fieldPackagingCost;

  /// No description provided for @packagingNote.
  ///
  /// In en, this message translates to:
  /// **'Packaging is added to each portion. Estimates do not include spills or waste.'**
  String get packagingNote;

  /// No description provided for @openCalculator.
  ///
  /// In en, this message translates to:
  /// **'Price calculator'**
  String get openCalculator;

  /// No description provided for @fieldProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get fieldProfit;

  /// No description provided for @fieldMargin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get fieldMargin;

  /// No description provided for @fieldMarkup.
  ///
  /// In en, this message translates to:
  /// **'Markup'**
  String get fieldMarkup;

  /// No description provided for @profitSummary.
  ///
  /// In en, this message translates to:
  /// **'Cost {cost} · Profit {profit} · Margin {margin}'**
  String profitSummary(String cost, String profit, String margin);

  /// No description provided for @profitUnknown.
  ///
  /// In en, this message translates to:
  /// **'Profit unknown (no purchase cost entered).'**
  String get profitUnknown;

  /// No description provided for @belowCostWarning.
  ///
  /// In en, this message translates to:
  /// **'The selling price is below cost.'**
  String get belowCostWarning;

  /// No description provided for @confirmBelowCostTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell below cost?'**
  String get confirmBelowCostTitle;

  /// No description provided for @confirmBelowCostBody.
  ///
  /// In en, this message translates to:
  /// **'{label} is priced below what it costs. Save anyway?'**
  String confirmBelowCostBody(String label);

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @deleteProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteProductTitle(String name);

  /// No description provided for @deleteProductBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from the product list and price lookup with all its sizes. Its history is kept.'**
  String get deleteProductBody;

  /// No description provided for @calcTitle.
  ///
  /// In en, this message translates to:
  /// **'Price calculator'**
  String get calcTitle;

  /// No description provided for @calcFor.
  ///
  /// In en, this message translates to:
  /// **'For: {label}'**
  String calcFor(String label);

  /// No description provided for @calcMarkupHelp.
  ///
  /// In en, this message translates to:
  /// **'Markup is profit compared to cost. 20% markup on a ₱19.00 cost gives ₱22.80.'**
  String get calcMarkupHelp;

  /// No description provided for @calcMarginHelp.
  ///
  /// In en, this message translates to:
  /// **'Margin is the share of the selling price that is profit. A 20% margin on a ₱19.00 cost gives ₱23.75.'**
  String get calcMarginHelp;

  /// No description provided for @calcPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Target percent'**
  String get calcPercentLabel;

  /// No description provided for @calcRounding.
  ///
  /// In en, this message translates to:
  /// **'Round the price up to'**
  String get calcRounding;

  /// No description provided for @roundCentavo.
  ///
  /// In en, this message translates to:
  /// **'Centavo'**
  String get roundCentavo;

  /// No description provided for @roundPeso.
  ///
  /// In en, this message translates to:
  /// **'Whole peso'**
  String get roundPeso;

  /// No description provided for @calcPortionCost.
  ///
  /// In en, this message translates to:
  /// **'Cost per portion'**
  String get calcPortionCost;

  /// No description provided for @calcSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested price'**
  String get calcSuggested;

  /// No description provided for @calcAtPrice.
  ///
  /// In en, this message translates to:
  /// **'At {price}'**
  String calcAtPrice(String price);

  /// No description provided for @calcAtCurrent.
  ///
  /// In en, this message translates to:
  /// **'At the current price {price}'**
  String calcAtCurrent(String price);

  /// No description provided for @calcApply.
  ///
  /// In en, this message translates to:
  /// **'Use this price'**
  String get calcApply;

  /// No description provided for @calcNeedInputs.
  ///
  /// In en, this message translates to:
  /// **'Enter the cost and a target percent to see a suggestion.'**
  String get calcNeedInputs;

  /// No description provided for @calcNeedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter this size\'s amount first.'**
  String get calcNeedQuantity;

  /// No description provided for @calcMarginTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Margin must be below 100%.'**
  String get calcMarginTooHigh;

  /// No description provided for @errInVariant.
  ///
  /// In en, this message translates to:
  /// **'Size {number}: {message}'**
  String errInVariant(int number, String message);

  /// No description provided for @errBlankName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the product name.'**
  String get errBlankName;

  /// No description provided for @errTooLong.
  ///
  /// In en, this message translates to:
  /// **'This is too long.'**
  String get errTooLong;

  /// No description provided for @errBlankSku.
  ///
  /// In en, this message translates to:
  /// **'Please enter a SKU, or tap \"Make a SKU\".'**
  String get errBlankSku;

  /// No description provided for @errDuplicateSku.
  ///
  /// In en, this message translates to:
  /// **'This SKU is already used (or was used by a deleted product).'**
  String get errDuplicateSku;

  /// No description provided for @errNoVariants.
  ///
  /// In en, this message translates to:
  /// **'Add at least one size with a price.'**
  String get errNoVariants;

  /// No description provided for @errBlankLabel.
  ///
  /// In en, this message translates to:
  /// **'Please enter a size name.'**
  String get errBlankLabel;

  /// No description provided for @errInvalidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero (whole grams, milliliters or pieces).'**
  String get errInvalidQuantity;

  /// No description provided for @errInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid peso amount, e.g. 23 or 23.50.'**
  String get errInvalidAmount;

  /// No description provided for @errAmountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The amount is too large.'**
  String get errAmountTooLarge;

  /// No description provided for @errInvalidCost.
  ///
  /// In en, this message translates to:
  /// **'Please check the cost amounts.'**
  String get errInvalidCost;

  /// No description provided for @errPortionExceedsBulk.
  ///
  /// In en, this message translates to:
  /// **'This size is bigger than the bulk purchase.'**
  String get errPortionExceedsBulk;

  /// No description provided for @errDuplicateBarcodeInForm.
  ///
  /// In en, this message translates to:
  /// **'Two sizes have the same barcode.'**
  String get errDuplicateBarcodeInForm;

  /// No description provided for @errDuplicateBarcode.
  ///
  /// In en, this message translates to:
  /// **'This barcode is already used (or was used by a deleted item).'**
  String get errDuplicateBarcode;

  /// No description provided for @errInvalidCategory.
  ///
  /// In en, this message translates to:
  /// **'That category no longer exists. Please choose another.'**
  String get errInvalidCategory;

  /// No description provided for @errCategoryNameTaken.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists.'**
  String get errCategoryNameTaken;

  /// No description provided for @errBlankCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a category name.'**
  String get errBlankCategoryName;

  /// No description provided for @errCategoryInUse.
  ///
  /// In en, this message translates to:
  /// **'{count} products still use this category.'**
  String errCategoryInUse(int count);

  /// No description provided for @errStaleVersion.
  ///
  /// In en, this message translates to:
  /// **'This was changed on another screen. Please close it and open it again.'**
  String get errStaleVersion;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get errNotFound;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @newCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategoryTitle;

  /// No description provided for @renameCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get renameCategoryTitle;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryNameLabel;

  /// No description provided for @categoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories yet. Tap \"Add category\" to add one.'**
  String get categoriesEmpty;

  /// No description provided for @categoryProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No products} =1{1 product} other{{count} products}}'**
  String categoryProductCount(int count);

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category \"{name}\"?'**
  String deleteCategoryTitle(String name);

  /// No description provided for @deleteCategoryInUse.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product uses this category. Move it to:} other{{count} products use this category. Move them to:}}'**
  String deleteCategoryInUse(int count);

  /// No description provided for @deleteCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'No products will be deleted.'**
  String get deleteCategoryBody;

  /// No description provided for @moveAndDelete.
  ///
  /// In en, this message translates to:
  /// **'Move and delete'**
  String get moveAndDelete;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsBackup;

  /// No description provided for @backupNote.
  ///
  /// In en, this message translates to:
  /// **'A backup copies your products, photos, settings and pending changes into one file. Save it, then keep a copy off this phone (for example on a computer). Uninstalling the app can erase data kept only on this phone.'**
  String get backupNote;

  /// No description provided for @backupPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'The backup file is not encrypted and contains private store data. Keep it somewhere safe.'**
  String get backupPrivacyNote;

  /// No description provided for @backupCreate.
  ///
  /// In en, this message translates to:
  /// **'Make a backup'**
  String get backupCreate;

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'No backup yet.'**
  String get backupNever;

  /// No description provided for @backupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String backupLast(String date);

  /// No description provided for @backupInProgress.
  ///
  /// In en, this message translates to:
  /// **'Making the backup…'**
  String get backupInProgress;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved: {file}'**
  String backupSaved(String file);

  /// No description provided for @backupCancelled.
  ///
  /// In en, this message translates to:
  /// **'The backup was not saved.'**
  String get backupCancelled;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be made. Your data was not changed.'**
  String get backupFailed;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get restoreAction;

  /// No description provided for @restoreChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the backup file…'**
  String get restoreChecking;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data with this backup?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Backup of {store} from {date} ({count} products).\n\nEverything in TindaKo on this phone will be REPLACED by this backup. Changes made after {date} will be lost. A safety copy of the current data is saved first.'**
  String restoreConfirmBody(String store, String date, int count);

  /// No description provided for @restoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace data'**
  String get restoreConfirm;

  /// No description provided for @restoreInProgress.
  ///
  /// In en, this message translates to:
  /// **'Restoring the backup… Please do not close the app.'**
  String get restoreInProgress;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'The backup was restored.'**
  String get restoreDone;

  /// No description provided for @restoreFailedKept.
  ///
  /// In en, this message translates to:
  /// **'The restore did not finish. Your previous data was kept.'**
  String get restoreFailedKept;

  /// No description provided for @restoreInterruptedRecovered.
  ///
  /// In en, this message translates to:
  /// **'The last restore did not finish. Your previous data was kept.'**
  String get restoreInterruptedRecovered;

  /// No description provided for @backupErrNotArchive.
  ///
  /// In en, this message translates to:
  /// **'This is not a TindaKo backup file, or it is damaged.'**
  String get backupErrNotArchive;

  /// No description provided for @backupErrDamaged.
  ///
  /// In en, this message translates to:
  /// **'The backup file is damaged (its checks do not match).'**
  String get backupErrDamaged;

  /// No description provided for @backupErrUnsafe.
  ///
  /// In en, this message translates to:
  /// **'The file has unexpected content and was rejected.'**
  String get backupErrUnsafe;

  /// No description provided for @backupErrNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a newer TindaKo version. Update the app first.'**
  String get backupErrNewer;

  /// No description provided for @backupErrWrongProfile.
  ///
  /// In en, this message translates to:
  /// **'This backup is from the demo (or the real) store and cannot be restored here.'**
  String get backupErrWrongProfile;

  /// No description provided for @backupErrDifferentStore.
  ///
  /// In en, this message translates to:
  /// **'This backup belongs to a different store. Restoring another store is not supported yet.'**
  String get backupErrDifferentStore;

  /// No description provided for @backupErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The backup file is too large.'**
  String get backupErrTooLarge;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fil'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fil':
      return AppLocalizationsFil();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
