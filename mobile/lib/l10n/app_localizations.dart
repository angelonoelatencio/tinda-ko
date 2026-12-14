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

  /// No description provided for @errInvalidPricing.
  ///
  /// In en, this message translates to:
  /// **'Check the pricing rule for this service or charge.'**
  String get errInvalidPricing;

  /// No description provided for @errInvalidUnit.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid unit for this pricing rule.'**
  String get errInvalidUnit;

  /// No description provided for @errInvalidChargeClass.
  ///
  /// In en, this message translates to:
  /// **'Choose what kind of charge this is.'**
  String get errInvalidChargeClass;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the barcode.'**
  String get scanHint;

  /// No description provided for @scanFound.
  ///
  /// In en, this message translates to:
  /// **'Barcode: {code}'**
  String scanFound(String code);

  /// No description provided for @scanUse.
  ///
  /// In en, this message translates to:
  /// **'Use this code'**
  String get scanUse;

  /// No description provided for @scanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get scanAgain;

  /// No description provided for @scanTypeManually.
  ///
  /// In en, this message translates to:
  /// **'Type the barcode'**
  String get scanTypeManually;

  /// No description provided for @scanTorch.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get scanTorch;

  /// No description provided for @scanPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'TindaKo cannot use the camera. Allow camera access in the phone\'s Settings, or type the barcode.'**
  String get scanPermissionDenied;

  /// No description provided for @scanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available. Type the barcode instead.'**
  String get scanUnavailable;

  /// No description provided for @errInvalidBarcodeText.
  ///
  /// In en, this message translates to:
  /// **'Type the barcode without spaces.'**
  String get errInvalidBarcodeText;

  /// No description provided for @scanReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace barcode?'**
  String get scanReplaceTitle;

  /// No description provided for @scanReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'This size already has barcode {oldCode}. Replace it with {newCode}? Nothing is saved until you tap Save.'**
  String scanReplaceBody(String oldCode, String newCode);

  /// No description provided for @replaceAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceAction;

  /// No description provided for @lookupUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'Barcode not found'**
  String get lookupUnknownTitle;

  /// No description provided for @lookupUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'No item uses {code} yet.'**
  String lookupUnknownBody(String code);

  /// No description provided for @lookupSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get lookupSearch;

  /// No description provided for @lookupNewProduct.
  ///
  /// In en, this message translates to:
  /// **'Add as new product'**
  String get lookupNewProduct;

  /// No description provided for @lookupDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted item'**
  String get lookupDeletedTitle;

  /// No description provided for @lookupDeletedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} was deleted and cannot be sold. Its barcode stays reserved.'**
  String lookupDeletedBody(String name);

  /// No description provided for @kindMerchandise.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get kindMerchandise;

  /// No description provided for @kindService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get kindService;

  /// No description provided for @kindCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get kindCharge;

  /// No description provided for @allKinds.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allKinds;

  /// No description provided for @fieldKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fieldKind;

  /// No description provided for @fieldChargeClass.
  ///
  /// In en, this message translates to:
  /// **'Kind of charge'**
  String get fieldChargeClass;

  /// No description provided for @chargeClassPackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging (Balot/Lalagyan)'**
  String get chargeClassPackaging;

  /// No description provided for @chargeClassOther.
  ///
  /// In en, this message translates to:
  /// **'Other charge'**
  String get chargeClassOther;

  /// No description provided for @packagingChargeNote.
  ///
  /// In en, this message translates to:
  /// **'A packaging charge is money the customer pays. Your own cost of the bag or container goes in the product\'s packaging cost, so it is never counted twice.'**
  String get packagingChargeNote;

  /// No description provided for @servicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Mga Serbisyo'**
  String get servicesTitle;

  /// No description provided for @fieldPricingMode.
  ///
  /// In en, this message translates to:
  /// **'How it is priced'**
  String get fieldPricingMode;

  /// No description provided for @pricingFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed price'**
  String get pricingFixed;

  /// No description provided for @pricingPerQuantity.
  ///
  /// In en, this message translates to:
  /// **'Per unit (e.g. per page)'**
  String get pricingPerQuantity;

  /// No description provided for @pricingPerDuration.
  ///
  /// In en, this message translates to:
  /// **'Per time (e.g. per hour)'**
  String get pricingPerDuration;

  /// No description provided for @pricingManual.
  ///
  /// In en, this message translates to:
  /// **'Amount typed when selling'**
  String get pricingManual;

  /// No description provided for @fieldPricingUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get fieldPricingUnit;

  /// No description provided for @fieldRatePer.
  ///
  /// In en, this message translates to:
  /// **'Price per {unit}'**
  String fieldRatePer(String unit);

  /// No description provided for @fieldSuggestedAmount.
  ///
  /// In en, this message translates to:
  /// **'Usual amount'**
  String get fieldSuggestedAmount;

  /// No description provided for @fieldManualMin.
  ///
  /// In en, this message translates to:
  /// **'Lowest allowed (optional)'**
  String get fieldManualMin;

  /// No description provided for @fieldManualMax.
  ///
  /// In en, this message translates to:
  /// **'Highest allowed (optional)'**
  String get fieldManualMax;

  /// No description provided for @servicePreview.
  ///
  /// In en, this message translates to:
  /// **'Example: {qty} {unit} = {total}'**
  String servicePreview(String qty, String unit, String total);

  /// No description provided for @unitPack.
  ///
  /// In en, this message translates to:
  /// **'pack'**
  String get unitPack;

  /// No description provided for @unitBottle.
  ///
  /// In en, this message translates to:
  /// **'bottle'**
  String get unitBottle;

  /// No description provided for @unitBag.
  ///
  /// In en, this message translates to:
  /// **'bag'**
  String get unitBag;

  /// No description provided for @unitCup.
  ///
  /// In en, this message translates to:
  /// **'cup'**
  String get unitCup;

  /// No description provided for @unitPlate.
  ///
  /// In en, this message translates to:
  /// **'plate'**
  String get unitPlate;

  /// No description provided for @unitPage.
  ///
  /// In en, this message translates to:
  /// **'page'**
  String get unitPage;

  /// No description provided for @unitSession.
  ///
  /// In en, this message translates to:
  /// **'session'**
  String get unitSession;

  /// No description provided for @unitKilogram.
  ///
  /// In en, this message translates to:
  /// **'kilogram'**
  String get unitKilogram;

  /// No description provided for @unitLiter.
  ///
  /// In en, this message translates to:
  /// **'liter'**
  String get unitLiter;

  /// No description provided for @unitMinute.
  ///
  /// In en, this message translates to:
  /// **'minute'**
  String get unitMinute;

  /// No description provided for @unitHour.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get unitHour;

  /// No description provided for @dimCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get dimCount;

  /// No description provided for @dimMass.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get dimMass;

  /// No description provided for @dimVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get dimVolume;

  /// No description provided for @dimTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get dimTime;

  /// No description provided for @settingsUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get settingsUnits;

  /// No description provided for @unitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get unitsTitle;

  /// No description provided for @addUnit.
  ///
  /// In en, this message translates to:
  /// **'Add unit'**
  String get addUnit;

  /// No description provided for @newUnitTitle.
  ///
  /// In en, this message translates to:
  /// **'New unit'**
  String get newUnitTitle;

  /// No description provided for @editUnitTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit unit'**
  String get editUnitTitle;

  /// No description provided for @fieldUnitName.
  ///
  /// In en, this message translates to:
  /// **'Unit name'**
  String get fieldUnitName;

  /// No description provided for @fieldDimension.
  ///
  /// In en, this message translates to:
  /// **'Measures'**
  String get fieldDimension;

  /// No description provided for @fieldFactor.
  ///
  /// In en, this message translates to:
  /// **'Size in base units'**
  String get fieldFactor;

  /// No description provided for @factorHelp.
  ///
  /// In en, this message translates to:
  /// **'Base units: 1 piece, 1 gram, 1 milliliter or 1 minute. Example: a 30-minute session is 30.'**
  String get factorHelp;

  /// No description provided for @unitStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard unit'**
  String get unitStandard;

  /// No description provided for @unitCustom.
  ///
  /// In en, this message translates to:
  /// **'Your unit'**
  String get unitCustom;

  /// No description provided for @unitSize.
  ///
  /// In en, this message translates to:
  /// **'{dimension} · {factor}'**
  String unitSize(String dimension, int factor);

  /// No description provided for @unitUsage.
  ///
  /// In en, this message translates to:
  /// **'Used by {count} price rules'**
  String unitUsage(int count);

  /// No description provided for @deleteUnitTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete unit?'**
  String get deleteUnitTitle;

  /// No description provided for @deleteUnitBody.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This cannot be undone.'**
  String deleteUnitBody(String name);

  /// No description provided for @errUnitLabelTaken.
  ///
  /// In en, this message translates to:
  /// **'Another unit already has this name.'**
  String get errUnitLabelTaken;

  /// No description provided for @errUnitInUse.
  ///
  /// In en, this message translates to:
  /// **'Prices use this unit. You can rename it, but to change its size create a new unit.'**
  String get errUnitInUse;

  /// No description provided for @errUnitStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard units cannot be changed.'**
  String get errUnitStandard;

  /// No description provided for @errUnitFactor.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from 1 to 100,000,000.'**
  String get errUnitFactor;

  /// No description provided for @errUnitBlank.
  ///
  /// In en, this message translates to:
  /// **'Enter a unit name.'**
  String get errUnitBlank;

  /// No description provided for @addonsHeader.
  ///
  /// In en, this message translates to:
  /// **'Dagdag Bayad (add-ons)'**
  String get addonsHeader;

  /// No description provided for @addonsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No add-ons.'**
  String get addonsEmpty;

  /// No description provided for @addAddon.
  ///
  /// In en, this message translates to:
  /// **'Add add-on'**
  String get addAddon;

  /// No description provided for @newAddonTitle.
  ///
  /// In en, this message translates to:
  /// **'New add-on'**
  String get newAddonTitle;

  /// No description provided for @editAddonTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit add-on'**
  String get editAddonTitle;

  /// No description provided for @fieldAddonItem.
  ///
  /// In en, this message translates to:
  /// **'Add-on item'**
  String get fieldAddonItem;

  /// No description provided for @fieldAppliesTo.
  ///
  /// In en, this message translates to:
  /// **'Applies to'**
  String get fieldAppliesTo;

  /// No description provided for @allSizes.
  ///
  /// In en, this message translates to:
  /// **'All sizes'**
  String get allSizes;

  /// No description provided for @addonRequired.
  ///
  /// In en, this message translates to:
  /// **'Always included'**
  String get addonRequired;

  /// No description provided for @addonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get addonOptional;

  /// No description provided for @fieldChargePer.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get fieldChargePer;

  /// No description provided for @chargePerUnit.
  ///
  /// In en, this message translates to:
  /// **'For each item ordered'**
  String get chargePerUnit;

  /// No description provided for @chargePerLine.
  ///
  /// In en, this message translates to:
  /// **'Once per order'**
  String get chargePerLine;

  /// No description provided for @fieldDefaultQty.
  ///
  /// In en, this message translates to:
  /// **'Usual quantity'**
  String get fieldDefaultQty;

  /// No description provided for @fieldMinQty.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get fieldMinQty;

  /// No description provided for @fieldMaxQty.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get fieldMaxQty;

  /// No description provided for @addonActive.
  ///
  /// In en, this message translates to:
  /// **'Offered'**
  String get addonActive;

  /// No description provided for @addonSummary.
  ///
  /// In en, this message translates to:
  /// **'{rule} · {per} · {min}–{max}'**
  String addonSummary(String rule, String per, int min, int max);

  /// No description provided for @deleteAddonTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove add-on?'**
  String get deleteAddonTitle;

  /// No description provided for @deleteAddonBody.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this product\'s add-ons?'**
  String deleteAddonBody(String name);

  /// No description provided for @errAddonSelf.
  ///
  /// In en, this message translates to:
  /// **'An item cannot be its own add-on.'**
  String get errAddonSelf;

  /// No description provided for @errAddonCycle.
  ///
  /// In en, this message translates to:
  /// **'This would make the items add each other in a loop.'**
  String get errAddonCycle;

  /// No description provided for @errAddonDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This add-on is already linked.'**
  String get errAddonDuplicate;

  /// No description provided for @errAddonBounds.
  ///
  /// In en, this message translates to:
  /// **'Check the quantities: minimum ≤ usual ≤ maximum, and an always-included add-on needs a minimum of at least 1.'**
  String get errAddonBounds;

  /// No description provided for @errAddonInactive.
  ///
  /// In en, this message translates to:
  /// **'That item is no longer available.'**
  String get errAddonInactive;

  /// No description provided for @depositHeader.
  ///
  /// In en, this message translates to:
  /// **'Deposito sa Bote'**
  String get depositHeader;

  /// No description provided for @depositNone.
  ///
  /// In en, this message translates to:
  /// **'No bottle deposit.'**
  String get depositNone;

  /// No description provided for @depositSummary.
  ///
  /// In en, this message translates to:
  /// **'{label}: {amount} each, {count} per item'**
  String depositSummary(String label, String amount, int count);

  /// No description provided for @depositFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Bottle deposit'**
  String get depositFormTitle;

  /// No description provided for @setDeposit.
  ///
  /// In en, this message translates to:
  /// **'Set deposit'**
  String get setDeposit;

  /// No description provided for @removeDeposit.
  ///
  /// In en, this message translates to:
  /// **'Remove deposit'**
  String get removeDeposit;

  /// No description provided for @fieldContainerLabel.
  ///
  /// In en, this message translates to:
  /// **'Container (e.g. Bote)'**
  String get fieldContainerLabel;

  /// No description provided for @fieldDepositAmount.
  ///
  /// In en, this message translates to:
  /// **'Deposit per container'**
  String get fieldDepositAmount;

  /// No description provided for @fieldContainersPerUnit.
  ///
  /// In en, this message translates to:
  /// **'Containers per item'**
  String get fieldContainersPerUnit;

  /// No description provided for @depositNote.
  ///
  /// In en, this message translates to:
  /// **'The deposit is returned when the empty comes back. It is not sales income.'**
  String get depositNote;

  /// No description provided for @errDeposit.
  ///
  /// In en, this message translates to:
  /// **'Check the container name, deposit amount and number of containers.'**
  String get errDeposit;

  /// No description provided for @previewAction.
  ///
  /// In en, this message translates to:
  /// **'Price preview'**
  String get previewAction;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Price preview'**
  String get previewTitle;

  /// No description provided for @previewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview only. Nothing is sold or saved.'**
  String get previewNote;

  /// No description provided for @previewSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get previewSize;

  /// No description provided for @previewQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get previewQty;

  /// No description provided for @previewReturned.
  ///
  /// In en, this message translates to:
  /// **'May Dalang Bote (empties returned)'**
  String get previewReturned;

  /// No description provided for @previewDepositLine.
  ///
  /// In en, this message translates to:
  /// **'Deposit: {count} × {amount}'**
  String previewDepositLine(int count, String amount);

  /// No description provided for @previewTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get previewTotal;

  /// No description provided for @previewSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get previewSales;

  /// No description provided for @previewDepositsHeld.
  ///
  /// In en, this message translates to:
  /// **'Deposits held'**
  String get previewDepositsHeld;

  /// No description provided for @previewRequiredMissing.
  ///
  /// In en, this message translates to:
  /// **'An always-included add-on is missing.'**
  String get previewRequiredMissing;

  /// No description provided for @previewInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the quantities.'**
  String get previewInvalid;

  /// No description provided for @moduleFavorites.
  ///
  /// In en, this message translates to:
  /// **'Paborito'**
  String get moduleFavorites;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Paborito (favorites)'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Open an item\'s details and tap the star.'**
  String get favoritesEmpty;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @settingsFinancial.
  ///
  /// In en, this message translates to:
  /// **'Cash In / Cash Out fees'**
  String get settingsFinancial;

  /// No description provided for @financialTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash In / Cash Out fees'**
  String get financialTitle;

  /// No description provided for @financialNote.
  ///
  /// In en, this message translates to:
  /// **'Fee settings only. TindaKo does not connect to GCash or any e-wallet and never asks for PINs or OTPs.'**
  String get financialNote;

  /// No description provided for @financialEmpty.
  ///
  /// In en, this message translates to:
  /// **'No fee settings yet.'**
  String get financialEmpty;

  /// No description provided for @addFinancialService.
  ///
  /// In en, this message translates to:
  /// **'Add fee setting'**
  String get addFinancialService;

  /// No description provided for @newFinancialTitle.
  ///
  /// In en, this message translates to:
  /// **'New fee setting'**
  String get newFinancialTitle;

  /// No description provided for @editFinancialTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit fee setting'**
  String get editFinancialTitle;

  /// No description provided for @cashIn.
  ///
  /// In en, this message translates to:
  /// **'Cash In'**
  String get cashIn;

  /// No description provided for @cashOut.
  ///
  /// In en, this message translates to:
  /// **'Cash Out'**
  String get cashOut;

  /// No description provided for @fieldProvider.
  ///
  /// In en, this message translates to:
  /// **'Wallet or provider name'**
  String get fieldProvider;

  /// No description provided for @fieldDirection.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get fieldDirection;

  /// No description provided for @fieldCollection.
  ///
  /// In en, this message translates to:
  /// **'How the fee is paid'**
  String get fieldCollection;

  /// No description provided for @collectionAdded.
  ///
  /// In en, this message translates to:
  /// **'Customer pays fee on top'**
  String get collectionAdded;

  /// No description provided for @collectionDeducted.
  ///
  /// In en, this message translates to:
  /// **'Fee taken from the cash given out'**
  String get collectionDeducted;

  /// No description provided for @collectionSeparate.
  ///
  /// In en, this message translates to:
  /// **'Fee paid separately'**
  String get collectionSeparate;

  /// No description provided for @fieldActive.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get fieldActive;

  /// No description provided for @feeTiersHeader.
  ///
  /// In en, this message translates to:
  /// **'Bayad sa Serbisyo (fee tiers)'**
  String get feeTiersHeader;

  /// No description provided for @addTier.
  ///
  /// In en, this message translates to:
  /// **'Add tier'**
  String get addTier;

  /// No description provided for @removeTier.
  ///
  /// In en, this message translates to:
  /// **'Remove tier {n}'**
  String removeTier(int n);

  /// No description provided for @tierHeading.
  ///
  /// In en, this message translates to:
  /// **'Tier {n}'**
  String tierHeading(int n);

  /// No description provided for @fieldTierFrom.
  ///
  /// In en, this message translates to:
  /// **'From amount'**
  String get fieldTierFrom;

  /// No description provided for @fieldTierTo.
  ///
  /// In en, this message translates to:
  /// **'Up to amount (blank = no limit)'**
  String get fieldTierTo;

  /// No description provided for @feeFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed fee'**
  String get feeFixed;

  /// No description provided for @feePercent.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get feePercent;

  /// No description provided for @fieldFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get fieldFee;

  /// No description provided for @fieldPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent (%)'**
  String get fieldPercent;

  /// No description provided for @fieldMinFee.
  ///
  /// In en, this message translates to:
  /// **'Minimum fee (optional)'**
  String get fieldMinFee;

  /// No description provided for @fieldMaxFee.
  ///
  /// In en, this message translates to:
  /// **'Maximum fee (optional)'**
  String get fieldMaxFee;

  /// No description provided for @tierSummary.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}: {fee}'**
  String tierSummary(String from, String to, String fee);

  /// No description provided for @noLimit.
  ///
  /// In en, this message translates to:
  /// **'no limit'**
  String get noLimit;

  /// No description provided for @feePreviewHeader.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get feePreviewHeader;

  /// No description provided for @fieldPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fieldPrincipal;

  /// No description provided for @previewFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get previewFee;

  /// No description provided for @previewCashDrawer.
  ///
  /// In en, this message translates to:
  /// **'Cash drawer'**
  String get previewCashDrawer;

  /// No description provided for @previewWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance'**
  String get previewWallet;

  /// No description provided for @previewFeeIncome.
  ///
  /// In en, this message translates to:
  /// **'Fee income'**
  String get previewFeeIncome;

  /// No description provided for @deleteFinancialTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete fee setting?'**
  String get deleteFinancialTitle;

  /// No description provided for @deleteFinancialBody.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This cannot be undone.'**
  String deleteFinancialBody(String name);

  /// No description provided for @errFeeProvider.
  ///
  /// In en, this message translates to:
  /// **'Enter the wallet or provider name.'**
  String get errFeeProvider;

  /// No description provided for @errFeeCollection.
  ///
  /// In en, this message translates to:
  /// **'This way of paying the fee does not fit this service.'**
  String get errFeeCollection;

  /// No description provided for @errFeeNoTiers.
  ///
  /// In en, this message translates to:
  /// **'Add at least one tier.'**
  String get errFeeNoTiers;

  /// No description provided for @errFeeBounds.
  ///
  /// In en, this message translates to:
  /// **'Check the from/up to amounts of each tier.'**
  String get errFeeBounds;

  /// No description provided for @errFeeOverlap.
  ///
  /// In en, this message translates to:
  /// **'Tiers overlap. Each amount must fall in one tier only.'**
  String get errFeeOverlap;

  /// No description provided for @errFeeGap.
  ///
  /// In en, this message translates to:
  /// **'There is a gap between tiers. The next tier must start one centavo after the previous one ends.'**
  String get errFeeGap;

  /// No description provided for @errFeeOpenTier.
  ///
  /// In en, this message translates to:
  /// **'Only the last tier may have no upper limit.'**
  String get errFeeOpenTier;

  /// No description provided for @errFeeValue.
  ///
  /// In en, this message translates to:
  /// **'Check the fee amounts.'**
  String get errFeeValue;

  /// No description provided for @errFeeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No tier covers this amount.'**
  String get errFeeUnavailable;

  /// No description provided for @feeMinShort.
  ///
  /// In en, this message translates to:
  /// **'min {amount}'**
  String feeMinShort(String amount);

  /// No description provided for @feeMaxShort.
  ///
  /// In en, this message translates to:
  /// **'max {amount}'**
  String feeMaxShort(String amount);

  /// No description provided for @deleteDependentsNote.
  ///
  /// In en, this message translates to:
  /// **'This also removes {addons} add-on links, {deposits} bottle deposits and {favorites} favorites that use it.'**
  String deleteDependentsNote(int addons, int deposits, int favorites);

  /// No description provided for @homeScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get homeScanBarcode;

  /// No description provided for @homeScanHint.
  ///
  /// In en, this message translates to:
  /// **'Check a price or add a new item'**
  String get homeScanHint;

  /// No description provided for @scanLookingUp.
  ///
  /// In en, this message translates to:
  /// **'Looking it up…'**
  String get scanLookingUp;

  /// No description provided for @scanLookupError.
  ///
  /// In en, this message translates to:
  /// **'Could not look up this barcode. Please scan again.'**
  String get scanLookupError;

  /// No description provided for @scanResultPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get scanResultPrice;

  /// No description provided for @scanResultSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get scanResultSize;

  /// No description provided for @scanResultBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode {code}'**
  String scanResultBarcode(String code);

  /// No description provided for @scanFullDetails.
  ///
  /// In en, this message translates to:
  /// **'Full details'**
  String get scanFullDetails;

  /// No description provided for @scanDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get scanDone;

  /// No description provided for @scanRegister.
  ///
  /// In en, this message translates to:
  /// **'Register as a new product'**
  String get scanRegister;

  /// No description provided for @scanLinkExisting.
  ///
  /// In en, this message translates to:
  /// **'Link to an existing product'**
  String get scanLinkExisting;

  /// No description provided for @scanAnotherProduct.
  ///
  /// In en, this message translates to:
  /// **'Scan Another Product'**
  String get scanAnotherProduct;

  /// No description provided for @scanRegistered.
  ///
  /// In en, this message translates to:
  /// **'New product saved.'**
  String get scanRegistered;

  /// No description provided for @scanLinked.
  ///
  /// In en, this message translates to:
  /// **'Barcode linked.'**
  String get scanLinked;

  /// No description provided for @scanDeletedNoRegister.
  ///
  /// In en, this message translates to:
  /// **'This barcode stays reserved for the deleted item, so it cannot be registered again.'**
  String get scanDeletedNoRegister;

  /// No description provided for @linkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link barcode'**
  String get linkTitle;

  /// No description provided for @linkHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the size that uses barcode {code}.'**
  String linkHint(String code);

  /// No description provided for @linkEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching products.'**
  String get linkEmpty;

  /// No description provided for @linkNoBarcode.
  ///
  /// In en, this message translates to:
  /// **'No barcode yet'**
  String get linkNoBarcode;

  /// No description provided for @linkCurrentBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode now: {code}'**
  String linkCurrentBarcode(String code);

  /// No description provided for @linkConfirm.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get linkConfirm;

  /// No description provided for @linkConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Use barcode {code} for {item}?'**
  String linkConfirmBody(String code, String item);

  /// No description provided for @settingsScanner.
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get settingsScanner;

  /// No description provided for @scanSoundSetting.
  ///
  /// In en, this message translates to:
  /// **'Beep when scanning'**
  String get scanSoundSetting;

  /// No description provided for @scanVolumeSetting.
  ///
  /// In en, this message translates to:
  /// **'Beep volume'**
  String get scanVolumeSetting;

  /// No description provided for @scanVolumeValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String scanVolumeValue(int percent);

  /// No description provided for @scanVibrationSetting.
  ///
  /// In en, this message translates to:
  /// **'Vibrate when scanning'**
  String get scanVibrationSetting;

  /// No description provided for @scanTestSound.
  ///
  /// In en, this message translates to:
  /// **'Test the beeps'**
  String get scanTestSound;

  /// No description provided for @scanFeedbackNote.
  ///
  /// In en, this message translates to:
  /// **'One beep: the item was found. Two beeps: the barcode is not in the list.'**
  String get scanFeedbackNote;

  /// No description provided for @errHasStock.
  ///
  /// In en, this message translates to:
  /// **'This item still has stock. Count or adjust it to zero first.'**
  String get errHasStock;

  /// No description provided for @errStockLocked.
  ///
  /// In en, this message translates to:
  /// **'This item already has inventory, so its kind, stock setting and base unit can\'t change.'**
  String get errStockLocked;

  /// No description provided for @moduleInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get moduleInventory;

  /// No description provided for @invPieces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} piece} other{{n} pieces}}'**
  String invPieces(int count, String n);

  /// No description provided for @invBasePiece.
  ///
  /// In en, this message translates to:
  /// **'piece'**
  String get invBasePiece;

  /// No description provided for @invStatusUninitialized.
  ///
  /// In en, this message translates to:
  /// **'Not counted yet'**
  String get invStatusUninitialized;

  /// No description provided for @invStatusInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get invStatusInStock;

  /// No description provided for @invStatusLow.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get invStatusLow;

  /// No description provided for @invStatusOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get invStatusOut;

  /// No description provided for @invKindProduct.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get invKindProduct;

  /// No description provided for @invKindFinished.
  ///
  /// In en, this message translates to:
  /// **'Repacked'**
  String get invKindFinished;

  /// No description provided for @invKindSupply.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get invKindSupply;

  /// No description provided for @invKindContainer.
  ///
  /// In en, this message translates to:
  /// **'Empty Bottles'**
  String get invKindContainer;

  /// No description provided for @invDocOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening Stock'**
  String get invDocOpening;

  /// No description provided for @invDocReceipt.
  ///
  /// In en, this message translates to:
  /// **'Stock In'**
  String get invDocReceipt;

  /// No description provided for @invDocAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Stock Adjustment'**
  String get invDocAdjustment;

  /// No description provided for @invDocCount.
  ///
  /// In en, this message translates to:
  /// **'Stock Count'**
  String get invDocCount;

  /// No description provided for @invDocRepack.
  ///
  /// In en, this message translates to:
  /// **'Repack'**
  String get invDocRepack;

  /// No description provided for @invDocExchange.
  ///
  /// In en, this message translates to:
  /// **'Bottle exchange'**
  String get invDocExchange;

  /// No description provided for @invDocCostCorrection.
  ///
  /// In en, this message translates to:
  /// **'Cost correction'**
  String get invDocCostCorrection;

  /// No description provided for @invDocReversal.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get invDocReversal;

  /// No description provided for @invReasonCount.
  ///
  /// In en, this message translates to:
  /// **'Count correction'**
  String get invReasonCount;

  /// No description provided for @invReasonDamage.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get invReasonDamage;

  /// No description provided for @invReasonExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get invReasonExpiry;

  /// No description provided for @invReasonLoss.
  ///
  /// In en, this message translates to:
  /// **'Lost or missing'**
  String get invReasonLoss;

  /// No description provided for @invReasonSupplierReturn.
  ///
  /// In en, this message translates to:
  /// **'Returned to supplier'**
  String get invReasonSupplierReturn;

  /// No description provided for @invReasonFound.
  ///
  /// In en, this message translates to:
  /// **'Found stock'**
  String get invReasonFound;

  /// No description provided for @invReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other (note required)'**
  String get invReasonOther;

  /// No description provided for @invReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get invReasonTitle;

  /// No description provided for @invAdds.
  ///
  /// In en, this message translates to:
  /// **'Adds stock'**
  String get invAdds;

  /// No description provided for @invRemoves.
  ///
  /// In en, this message translates to:
  /// **'Removes stock'**
  String get invRemoves;

  /// No description provided for @invEitherWay.
  ///
  /// In en, this message translates to:
  /// **'Adds or removes'**
  String get invEitherWay;

  /// No description provided for @invErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Nothing was changed.'**
  String get invErrGeneric;

  /// No description provided for @invErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get invErrNotFound;

  /// No description provided for @invErrStale.
  ///
  /// In en, this message translates to:
  /// **'The stock changed while this was open. Close and open it again.'**
  String get invErrStale;

  /// No description provided for @invErrNotTracked.
  ///
  /// In en, this message translates to:
  /// **'This item is not stock-tracked (service, charge or not counted).'**
  String get invErrNotTracked;

  /// No description provided for @invErrAlreadyMapped.
  ///
  /// In en, this message translates to:
  /// **'That size or link is already set up.'**
  String get invErrAlreadyMapped;

  /// No description provided for @invErrDimension.
  ///
  /// In en, this message translates to:
  /// **'These units don\'t match (e.g. grams and mL).'**
  String get invErrDimension;

  /// No description provided for @invErrAlreadyInitialized.
  ///
  /// In en, this message translates to:
  /// **'Opening stock was already recorded. Use Stock Count or Adjustment instead.'**
  String get invErrAlreadyInitialized;

  /// No description provided for @invErrNotInitialized.
  ///
  /// In en, this message translates to:
  /// **'Record the opening stock first.'**
  String get invErrNotInitialized;

  /// No description provided for @invErrInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock. Stock can never go below zero.'**
  String get invErrInsufficient;

  /// No description provided for @invErrQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid whole number.'**
  String get invErrQuantity;

  /// No description provided for @invErrCost.
  ///
  /// In en, this message translates to:
  /// **'Enter the cost, or choose \"I don\'t know the cost\".'**
  String get invErrCost;

  /// No description provided for @invErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That number is too large.'**
  String get invErrTooLarge;

  /// No description provided for @invErrMixedCost.
  ///
  /// In en, this message translates to:
  /// **'Some of this stock has no known cost. Correct the cost first.'**
  String get invErrMixedCost;

  /// No description provided for @invErrNotConserved.
  ///
  /// In en, this message translates to:
  /// **'The amounts don\'t add up. Enter the waste if some was lost.'**
  String get invErrNotConserved;

  /// No description provided for @invErrConflict.
  ///
  /// In en, this message translates to:
  /// **'This was already saved with different details. Close and try again.'**
  String get invErrConflict;

  /// No description provided for @invErrAlreadyReversed.
  ///
  /// In en, this message translates to:
  /// **'This was already undone.'**
  String get invErrAlreadyReversed;

  /// No description provided for @invErrReversalUnsafe.
  ///
  /// In en, this message translates to:
  /// **'Stock moved after this, so it can\'t be undone exactly. Use an adjustment instead.'**
  String get invErrReversalUnsafe;

  /// No description provided for @invErrNotReversible.
  ///
  /// In en, this message translates to:
  /// **'This entry can\'t be undone.'**
  String get invErrNotReversible;

  /// No description provided for @invErrInactive.
  ///
  /// In en, this message translates to:
  /// **'This item is inactive.'**
  String get invErrInactive;

  /// No description provided for @invErrContainer.
  ///
  /// In en, this message translates to:
  /// **'Those bottles don\'t belong to that drink.'**
  String get invErrContainer;

  /// No description provided for @invErrNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Please write a note.'**
  String get invErrNoteRequired;

  /// No description provided for @invErrBatch.
  ///
  /// In en, this message translates to:
  /// **'Too many lines at once (200 maximum).'**
  String get invErrBatch;

  /// No description provided for @invErrBlankLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get invErrBlankLabel;

  /// No description provided for @invErrDuplicateConsumption.
  ///
  /// In en, this message translates to:
  /// **'This would deduct the same stock twice (it\'s already an add-on or the item itself).'**
  String get invErrDuplicateConsumption;

  /// No description provided for @invErrSameItem.
  ///
  /// In en, this message translates to:
  /// **'Each item can appear only once here.'**
  String get invErrSameItem;

  /// No description provided for @invErrReason.
  ///
  /// In en, this message translates to:
  /// **'That reason doesn\'t fit adding or removing.'**
  String get invErrReason;

  /// No description provided for @invErrHasHistory.
  ///
  /// In en, this message translates to:
  /// **'This stock already has history, so its sizes can\'t change.'**
  String get invErrHasHistory;

  /// No description provided for @invErrTextTooLong.
  ///
  /// In en, this message translates to:
  /// **'That text is too long.'**
  String get invErrTextTooLong;

  /// No description provided for @invAveragePer.
  ///
  /// In en, this message translates to:
  /// **'Average cost {amount} per {unit}'**
  String invAveragePer(String amount, String unit);

  /// No description provided for @invCostUnknown.
  ///
  /// In en, this message translates to:
  /// **'Cost unknown'**
  String get invCostUnknown;

  /// No description provided for @invConfirmPost.
  ///
  /// In en, this message translates to:
  /// **'Yes, save'**
  String get invConfirmPost;

  /// No description provided for @invQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get invQuantityLabel;

  /// No description provided for @invCostTitle.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get invCostTitle;

  /// No description provided for @invCostTotal.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get invCostTotal;

  /// No description provided for @invCostPerUnit.
  ///
  /// In en, this message translates to:
  /// **'Cost each'**
  String get invCostPerUnit;

  /// No description provided for @invCostPerUnitOf.
  ///
  /// In en, this message translates to:
  /// **'Cost per {unit}'**
  String invCostPerUnitOf(String unit);

  /// No description provided for @invCostUnknownOption.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know the cost'**
  String get invCostUnknownOption;

  /// No description provided for @invCostUnknownHint.
  ///
  /// In en, this message translates to:
  /// **'The stock value will show as incomplete until you correct it.'**
  String get invCostUnknownHint;

  /// No description provided for @invCostFreeHint.
  ///
  /// In en, this message translates to:
  /// **'Type 0 only if it was free.'**
  String get invCostFreeHint;

  /// No description provided for @invPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'After saving'**
  String get invPreviewTitle;

  /// No description provided for @invPreviewNow.
  ///
  /// In en, this message translates to:
  /// **'Now: {quantity}'**
  String invPreviewNow(String quantity);

  /// No description provided for @invPreviewAfter.
  ///
  /// In en, this message translates to:
  /// **'New stock: {quantity}'**
  String invPreviewAfter(String quantity);

  /// No description provided for @invPreviewAfterMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the quantity and cost to see the new stock.'**
  String get invPreviewAfterMissing;

  /// No description provided for @invPreviewValue.
  ///
  /// In en, this message translates to:
  /// **'Value: {before} → {after}'**
  String invPreviewValue(String before, String after);

  /// No description provided for @invValueIncomplete.
  ///
  /// In en, this message translates to:
  /// **'{amount} (incomplete)'**
  String invValueIncomplete(String amount);

  /// No description provided for @invValueTotal.
  ///
  /// In en, this message translates to:
  /// **'Stock value {amount}'**
  String invValueTotal(String amount);

  /// No description provided for @invUnknownQty.
  ///
  /// In en, this message translates to:
  /// **'{quantity} with unknown cost'**
  String invUnknownQty(String quantity);

  /// No description provided for @invNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get invNoteOptional;

  /// No description provided for @invNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Note (required)'**
  String get invNoteRequired;

  /// No description provided for @invNewItem.
  ///
  /// In en, this message translates to:
  /// **'New stock item'**
  String get invNewItem;

  /// No description provided for @invEditItem.
  ///
  /// In en, this message translates to:
  /// **'Edit stock item'**
  String get invEditItem;

  /// No description provided for @invItemType.
  ///
  /// In en, this message translates to:
  /// **'What will you count?'**
  String get invItemType;

  /// No description provided for @invSupplyHint.
  ///
  /// In en, this message translates to:
  /// **'Paper, cups, plates used for services'**
  String get invSupplyHint;

  /// No description provided for @invContainerHint.
  ///
  /// In en, this message translates to:
  /// **'Returnable bottles, counted separately from drinks'**
  String get invContainerHint;

  /// No description provided for @invNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'No counted products found. Products must be merchandise with a counted stock setting.'**
  String get invNoCandidates;

  /// No description provided for @invChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get invChange;

  /// No description provided for @invPickSizes.
  ///
  /// In en, this message translates to:
  /// **'Choose the sizes'**
  String get invPickSizes;

  /// No description provided for @invSizeHasStock.
  ///
  /// In en, this message translates to:
  /// **'Already has stock set up'**
  String get invSizeHasStock;

  /// No description provided for @invSizeUses.
  ///
  /// In en, this message translates to:
  /// **'Each one uses {quantity}'**
  String invSizeUses(String quantity);

  /// No description provided for @invShared.
  ///
  /// In en, this message translates to:
  /// **'One shared stock for these sizes'**
  String get invShared;

  /// No description provided for @invSharedOn.
  ///
  /// In en, this message translates to:
  /// **'Sold from one bulk stock (e.g. oil by 250 mL and 500 mL from one 5 L).'**
  String get invSharedOn;

  /// No description provided for @invSharedOff.
  ///
  /// In en, this message translates to:
  /// **'Each size is counted on its own.'**
  String get invSharedOff;

  /// No description provided for @invFinished.
  ///
  /// In en, this message translates to:
  /// **'Repacked in the store'**
  String get invFinished;

  /// No description provided for @invFinishedHint.
  ///
  /// In en, this message translates to:
  /// **'Packs made from bulk stock with Repack.'**
  String get invFinishedHint;

  /// No description provided for @invCountPieces.
  ///
  /// In en, this message translates to:
  /// **'Count these in pieces'**
  String get invCountPieces;

  /// No description provided for @invMeasuredIn.
  ///
  /// In en, this message translates to:
  /// **'Counted in'**
  String get invMeasuredIn;

  /// No description provided for @invItemName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get invItemName;

  /// No description provided for @invPoolLabelOptional.
  ///
  /// In en, this message translates to:
  /// **'Extra name (optional, e.g. \"bulk\")'**
  String get invPoolLabelOptional;

  /// No description provided for @invThreshold.
  ///
  /// In en, this message translates to:
  /// **'Low stock level'**
  String get invThreshold;

  /// No description provided for @invThresholdHint.
  ///
  /// In en, this message translates to:
  /// **'Shown as Low Stock at or below this. 0 turns the warning off.'**
  String get invThresholdHint;

  /// No description provided for @invThresholdOff.
  ///
  /// In en, this message translates to:
  /// **'No low-stock warning'**
  String get invThresholdOff;

  /// No description provided for @invThresholdValue.
  ///
  /// In en, this message translates to:
  /// **'Low stock at {quantity}'**
  String invThresholdValue(String quantity);

  /// No description provided for @invActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get invActive;

  /// No description provided for @invInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get invInactive;

  /// No description provided for @invOpeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening Stock'**
  String get invOpeningTitle;

  /// No description provided for @invOpeningHint.
  ///
  /// In en, this message translates to:
  /// **'Count what is on the shelf now. Enter 0 if there is none.'**
  String get invOpeningHint;

  /// No description provided for @invOpeningConfirm.
  ///
  /// In en, this message translates to:
  /// **'Record {quantity} as the opening stock of {item}? This is done only once.'**
  String invOpeningConfirm(String item, String quantity);

  /// No description provided for @invSaveOpening.
  ///
  /// In en, this message translates to:
  /// **'Save opening stock'**
  String get invSaveOpening;

  /// No description provided for @invCountedNow.
  ///
  /// In en, this message translates to:
  /// **'Counted now'**
  String get invCountedNow;

  /// No description provided for @invCountTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock Count'**
  String get invCountTitle;

  /// No description provided for @invCountMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches the records'**
  String get invCountMatches;

  /// No description provided for @invCountDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference: {quantity}'**
  String invCountDifference(String quantity);

  /// No description provided for @invCountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Counted {counted}. Change: {difference}. Save?'**
  String invCountConfirm(String counted, String difference);

  /// No description provided for @invSurplusCostHint.
  ///
  /// In en, this message translates to:
  /// **'There is more than recorded. What did the extra cost?'**
  String get invSurplusCostHint;

  /// No description provided for @invSaveCount.
  ///
  /// In en, this message translates to:
  /// **'Save count'**
  String get invSaveCount;

  /// No description provided for @invAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock Adjustment'**
  String get invAdjustTitle;

  /// No description provided for @invAdjustConfirm.
  ///
  /// In en, this message translates to:
  /// **'{reason}: {quantity} of {item}. Save?'**
  String invAdjustConfirm(String reason, String quantity, String item);

  /// No description provided for @invQuantityToAdd.
  ///
  /// In en, this message translates to:
  /// **'Quantity to add'**
  String get invQuantityToAdd;

  /// No description provided for @invQuantityToRemove.
  ///
  /// In en, this message translates to:
  /// **'Quantity to remove'**
  String get invQuantityToRemove;

  /// No description provided for @invSaveAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Save adjustment'**
  String get invSaveAdjustment;

  /// No description provided for @invStockInTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock In'**
  String get invStockInTitle;

  /// No description provided for @invStockInScan.
  ///
  /// In en, this message translates to:
  /// **'Stock In by Scan'**
  String get invStockInScan;

  /// No description provided for @invAddItem.
  ///
  /// In en, this message translates to:
  /// **'Find item'**
  String get invAddItem;

  /// No description provided for @invNoLines.
  ///
  /// In en, this message translates to:
  /// **'Scan or find the items you received.'**
  String get invNoLines;

  /// No description provided for @invRemoveLine.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get invRemoveLine;

  /// No description provided for @invStartAtZero.
  ///
  /// In en, this message translates to:
  /// **'The shelf was empty before this'**
  String get invStartAtZero;

  /// No description provided for @invStartAtZeroHint.
  ///
  /// In en, this message translates to:
  /// **'No opening stock yet. Tick only if there was none; otherwise count it first.'**
  String get invStartAtZeroHint;

  /// No description provided for @invNeedsOpening.
  ///
  /// In en, this message translates to:
  /// **'Some items have no opening stock. Count them first, or confirm the shelf was empty.'**
  String get invNeedsOpening;

  /// No description provided for @invSupplierReference.
  ///
  /// In en, this message translates to:
  /// **'Supplier / receipt no. (optional)'**
  String get invSupplierReference;

  /// No description provided for @invAddLineFirst.
  ///
  /// In en, this message translates to:
  /// **'Add at least one item.'**
  String get invAddLineFirst;

  /// No description provided for @invLineError.
  ///
  /// In en, this message translates to:
  /// **'{item}: {error}'**
  String invLineError(String item, String error);

  /// No description provided for @invKnownCostTotal.
  ///
  /// In en, this message translates to:
  /// **'Total cost: {amount}'**
  String invKnownCostTotal(String amount);

  /// No description provided for @invSomeCostUnknown.
  ///
  /// In en, this message translates to:
  /// **'Some costs are unknown.'**
  String get invSomeCostUnknown;

  /// No description provided for @invSaveStockIn.
  ///
  /// In en, this message translates to:
  /// **'Save stock in'**
  String get invSaveStockIn;

  /// No description provided for @invDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this list?'**
  String get invDiscardTitle;

  /// No description provided for @invDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The items you entered will not be saved.'**
  String get invDiscardBody;

  /// No description provided for @invDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get invDiscard;

  /// No description provided for @invKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get invKeepEditing;

  /// No description provided for @invScanNoPool.
  ///
  /// In en, this message translates to:
  /// **'This size has no stock set up yet.'**
  String get invScanNoPool;

  /// No description provided for @invScanDeleted.
  ///
  /// In en, this message translates to:
  /// **'This barcode belongs to a deleted item. It can\'t be stocked.'**
  String get invScanDeleted;

  /// No description provided for @invScanUnknownUseScanner.
  ///
  /// In en, this message translates to:
  /// **'Unknown barcode. Use \"Stock In by Scan\" to register it first.'**
  String get invScanUnknownUseScanner;

  /// No description provided for @invScanUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown barcode {code}'**
  String invScanUnknown(String code);

  /// No description provided for @invScanNotTracked.
  ///
  /// In en, this message translates to:
  /// **'This item\'s stock is not counted (service, charge or not tracked). Nothing to add.'**
  String get invScanNotTracked;

  /// No description provided for @invSetUpStock.
  ///
  /// In en, this message translates to:
  /// **'Set up stock'**
  String get invSetUpStock;

  /// No description provided for @invScanConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add {quantity} to {item}?'**
  String invScanConfirm(String quantity, String item);

  /// No description provided for @invScanSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {quantity}'**
  String invScanSaved(String quantity);

  /// No description provided for @invPickItem.
  ///
  /// In en, this message translates to:
  /// **'Choose item'**
  String get invPickItem;

  /// No description provided for @invPickSize.
  ///
  /// In en, this message translates to:
  /// **'Choose product size'**
  String get invPickSize;

  /// No description provided for @invEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stock items yet. Tap \"New stock item\" to start counting.'**
  String get invEmpty;

  /// No description provided for @invEmptySearch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get invEmptySearch;

  /// No description provided for @invItemActions.
  ///
  /// In en, this message translates to:
  /// **'Actions for {item}'**
  String invItemActions(String item);

  /// No description provided for @invHomeAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 low or out} other{{count} low or out}}'**
  String invHomeAttention(int count);

  /// No description provided for @invRepackTitle.
  ///
  /// In en, this message translates to:
  /// **'Repack'**
  String get invRepackTitle;

  /// No description provided for @invRepackSourceQty.
  ///
  /// In en, this message translates to:
  /// **'Amount used from bulk'**
  String get invRepackSourceQty;

  /// No description provided for @invRepackOutputs.
  ///
  /// In en, this message translates to:
  /// **'Packs made'**
  String get invRepackOutputs;

  /// No description provided for @invRepackAddOutput.
  ///
  /// In en, this message translates to:
  /// **'Add pack type'**
  String get invRepackAddOutput;

  /// No description provided for @invRepackMade.
  ///
  /// In en, this message translates to:
  /// **'Number made'**
  String get invRepackMade;

  /// No description provided for @invRepackPerPiece.
  ///
  /// In en, this message translates to:
  /// **'Bulk amount in each piece'**
  String get invRepackPerPiece;

  /// No description provided for @invRepackWasteLabel.
  ///
  /// In en, this message translates to:
  /// **'Waste (spilled or lost)'**
  String get invRepackWasteLabel;

  /// No description provided for @invRepackWasteHint.
  ///
  /// In en, this message translates to:
  /// **'Its cost is removed from stock value, not added to the packs.'**
  String get invRepackWasteHint;

  /// No description provided for @invRepackPackagingNone.
  ///
  /// In en, this message translates to:
  /// **'No tracked packaging'**
  String get invRepackPackagingNone;

  /// No description provided for @invRepackPackagingHint.
  ///
  /// In en, this message translates to:
  /// **'Bottles or bags from Supplies; their cost goes into the packs.'**
  String get invRepackPackagingHint;

  /// No description provided for @invRepackPackagingQty.
  ///
  /// In en, this message translates to:
  /// **'Packaging used'**
  String get invRepackPackagingQty;

  /// No description provided for @invRepackNotConserved.
  ///
  /// In en, this message translates to:
  /// **'Used {used}, but packs and waste add up to {accounted}.'**
  String invRepackNotConserved(String used, String accounted);

  /// No description provided for @invRepackIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Fill in the amounts first.'**
  String get invRepackIncomplete;

  /// No description provided for @invRepackUses.
  ///
  /// In en, this message translates to:
  /// **'Uses {quantity} of {item}'**
  String invRepackUses(String quantity, String item);

  /// No description provided for @invRepackWaste.
  ///
  /// In en, this message translates to:
  /// **'Waste: {quantity}'**
  String invRepackWaste(String quantity);

  /// No description provided for @invRepackWasteValue.
  ///
  /// In en, this message translates to:
  /// **'Value removed as waste: {amount}'**
  String invRepackWasteValue(String amount);

  /// No description provided for @invSaveRepack.
  ///
  /// In en, this message translates to:
  /// **'Save repack'**
  String get invSaveRepack;

  /// No description provided for @invExchangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Bottle exchange with supplier'**
  String get invExchangeTitle;

  /// No description provided for @invExchangePickDrink.
  ///
  /// In en, this message translates to:
  /// **'Choose the drink received.'**
  String get invExchangePickDrink;

  /// No description provided for @invExchangeNoDrinks.
  ///
  /// In en, this message translates to:
  /// **'No drinks use these bottles yet. Link them first.'**
  String get invExchangeNoDrinks;

  /// No description provided for @invExchangeFull.
  ///
  /// In en, this message translates to:
  /// **'Full drinks received'**
  String get invExchangeFull;

  /// No description provided for @invExchangeEmpties.
  ///
  /// In en, this message translates to:
  /// **'Empty bottles given back'**
  String get invExchangeEmpties;

  /// No description provided for @invExchangeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Receive {quantity} of {item} and give back {empties} empties?'**
  String invExchangeConfirm(String quantity, String item, String empties);

  /// No description provided for @invSaveExchange.
  ///
  /// In en, this message translates to:
  /// **'Save exchange'**
  String get invSaveExchange;

  /// No description provided for @invCostCorrectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cost correction'**
  String get invCostCorrectionTitle;

  /// No description provided for @invCostCorrectionHint.
  ///
  /// In en, this message translates to:
  /// **'Changes only the value, not the quantity. The old entries stay in the history.'**
  String get invCostCorrectionHint;

  /// No description provided for @invCostResolveQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity now given a cost (up to {quantity})'**
  String invCostResolveQty(String quantity);

  /// No description provided for @invCostNewTotal.
  ///
  /// In en, this message translates to:
  /// **'Correct total value'**
  String get invCostNewTotal;

  /// No description provided for @invCostCurrentTotal.
  ///
  /// In en, this message translates to:
  /// **'Now {amount}'**
  String invCostCurrentTotal(String amount);

  /// No description provided for @invCostCorrectionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change the stock value from {before} to {after}?'**
  String invCostCorrectionConfirm(String before, String after);

  /// No description provided for @invSaveCorrection.
  ///
  /// In en, this message translates to:
  /// **'Save correction'**
  String get invSaveCorrection;

  /// No description provided for @invLinksAction.
  ///
  /// In en, this message translates to:
  /// **'Linked items'**
  String get invLinksAction;

  /// No description provided for @invContainerLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Drinks in these bottles'**
  String get invContainerLinksTitle;

  /// No description provided for @invContainerLinksHint.
  ///
  /// In en, this message translates to:
  /// **'Full bottles are counted in the drink\'s own stock; these are the empties.'**
  String get invContainerLinksHint;

  /// No description provided for @invSupplyLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Used by'**
  String get invSupplyLinksTitle;

  /// No description provided for @invSupplyLinksHint.
  ///
  /// In en, this message translates to:
  /// **'Shown as a preview now. Sales will deduct supplies when selling is available.'**
  String get invSupplyLinksHint;

  /// No description provided for @invNoLinks.
  ///
  /// In en, this message translates to:
  /// **'Nothing linked yet.'**
  String get invNoLinks;

  /// No description provided for @invAddLink.
  ///
  /// In en, this message translates to:
  /// **'Link a product'**
  String get invAddLink;

  /// No description provided for @invUsesPerUnit.
  ///
  /// In en, this message translates to:
  /// **'Uses {quantity} each'**
  String invUsesPerUnit(String quantity);

  /// No description provided for @invSupplyPerUnitTitle.
  ///
  /// In en, this message translates to:
  /// **'How much does one {item} use?'**
  String invSupplyPerUnitTitle(String item);

  /// No description provided for @invUnlinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove link?'**
  String get invUnlinkTitle;

  /// No description provided for @invUnlinkBody.
  ///
  /// In en, this message translates to:
  /// **'{item} will no longer be linked.'**
  String invUnlinkBody(String item);

  /// No description provided for @invUnlink.
  ///
  /// In en, this message translates to:
  /// **'Remove link'**
  String get invUnlink;

  /// No description provided for @invRecentMovements.
  ///
  /// In en, this message translates to:
  /// **'Latest movements'**
  String get invRecentMovements;

  /// No description provided for @invNoMovements.
  ///
  /// In en, this message translates to:
  /// **'No movements yet.'**
  String get invNoMovements;

  /// No description provided for @invMovementQty.
  ///
  /// In en, this message translates to:
  /// **'{change} → {after}'**
  String invMovementQty(String change, String after);

  /// No description provided for @invMovementValue.
  ///
  /// In en, this message translates to:
  /// **'Value {amount}'**
  String invMovementValue(String amount);

  /// No description provided for @invReversedTag.
  ///
  /// In en, this message translates to:
  /// **'undone'**
  String get invReversedTag;

  /// No description provided for @invHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock Movements'**
  String get invHistoryTitle;

  /// No description provided for @invMovementActions.
  ///
  /// In en, this message translates to:
  /// **'Movement actions'**
  String get invMovementActions;

  /// No description provided for @invReverseTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo this entry?'**
  String get invReverseTitle;

  /// No description provided for @invReverseBody.
  ///
  /// In en, this message translates to:
  /// **'A new entry will undo this {entry} exactly. The original stays in the history.'**
  String invReverseBody(String entry);

  /// No description provided for @invReverse.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get invReverse;

  /// No description provided for @invReversed.
  ///
  /// In en, this message translates to:
  /// **'Undone.'**
  String get invReversed;

  /// No description provided for @invShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get invShowMore;

  /// No description provided for @invValuationTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory Value'**
  String get invValuationTitle;

  /// No description provided for @invValuationIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete: some stock has no known cost or was never counted.'**
  String get invValuationIncomplete;

  /// No description provided for @invValuationPools.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stock item} other{{count} stock items}}'**
  String invValuationPools(int count);

  /// No description provided for @invValuationUnknownPools.
  ///
  /// In en, this message translates to:
  /// **'{count} with unknown cost'**
  String invValuationUnknownPools(int count);

  /// No description provided for @invValuationUncounted.
  ///
  /// In en, this message translates to:
  /// **'{count} not counted yet'**
  String invValuationUncounted(int count);

  /// No description provided for @invValuationNote.
  ///
  /// In en, this message translates to:
  /// **'Purchase cost of stock on hand. Services, fees and customer bottle deposits are not included. This is not profit.'**
  String get invValuationNote;

  /// No description provided for @scanTestFoundSound.
  ///
  /// In en, this message translates to:
  /// **'Test Success Sound'**
  String get scanTestFoundSound;

  /// No description provided for @scanTestUnknownSound.
  ///
  /// In en, this message translates to:
  /// **'Test Not Found Sound'**
  String get scanTestUnknownSound;

  /// No description provided for @errAddonDoubleStock.
  ///
  /// In en, this message translates to:
  /// **'This add-on uses the same stock as a supply already linked to this item, so one sale would deduct it twice. Remove the supply link first.'**
  String get errAddonDoubleStock;

  /// No description provided for @invDocSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get invDocSale;

  /// No description provided for @invDocDepositRefund.
  ///
  /// In en, this message translates to:
  /// **'Bottle deposit refund'**
  String get invDocDepositRefund;

  /// No description provided for @invErrOwnedBySales.
  ///
  /// In en, this message translates to:
  /// **'This came from a sale or a deposit refund. Undo it from Sales (Mga Benta) so the money and deposit are undone too.'**
  String get invErrOwnedBySales;

  /// No description provided for @posScan.
  ///
  /// In en, this message translates to:
  /// **'Scan items'**
  String get posScan;

  /// No description provided for @posSearch.
  ///
  /// In en, this message translates to:
  /// **'Search item'**
  String get posSearch;

  /// No description provided for @posCartEmpty.
  ///
  /// In en, this message translates to:
  /// **'The cart is empty. Scan or search an item.'**
  String get posCartEmpty;

  /// No description provided for @posTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get posTotal;

  /// No description provided for @posCheckout.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get posCheckout;

  /// No description provided for @posClearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear cart'**
  String get posClearCart;

  /// No description provided for @posClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove all items from the cart? Nothing is sold and stock does not change.'**
  String get posClearConfirm;

  /// No description provided for @posItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String posItemCount(int count);

  /// No description provided for @posEditLine.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get posEditLine;

  /// No description provided for @posRemoveLine.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get posRemoveLine;

  /// No description provided for @posMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get posMoreActions;

  /// No description provided for @posIncrease.
  ///
  /// In en, this message translates to:
  /// **'Add one'**
  String get posIncrease;

  /// No description provided for @posDecrease.
  ///
  /// In en, this message translates to:
  /// **'Remove one'**
  String get posDecrease;

  /// No description provided for @posPriceChanged.
  ///
  /// In en, this message translates to:
  /// **'Price changed: was {before}, now {now}'**
  String posPriceChanged(String before, String now);

  /// No description provided for @posAcceptPrices.
  ///
  /// In en, this message translates to:
  /// **'Use new prices'**
  String get posAcceptPrices;

  /// No description provided for @posDepositLine.
  ///
  /// In en, this message translates to:
  /// **'Deposit: {count} × {rate} (refundable)'**
  String posDepositLine(int count, String rate);

  /// No description provided for @posEmptiesLine.
  ///
  /// In en, this message translates to:
  /// **'Empty bottles returned: {count}'**
  String posEmptiesLine(int count);

  /// No description provided for @posAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {name}'**
  String posAdded(String name);

  /// No description provided for @posAddOneMore.
  ///
  /// In en, this message translates to:
  /// **'+1 more'**
  String get posAddOneMore;

  /// No description provided for @posGoToCart.
  ///
  /// In en, this message translates to:
  /// **'Done – go to cart'**
  String get posGoToCart;

  /// No description provided for @posAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get posAddToCart;

  /// No description provided for @posQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get posQuantity;

  /// No description provided for @posEmptiesReturned.
  ///
  /// In en, this message translates to:
  /// **'Empty bottles returned'**
  String get posEmptiesReturned;

  /// No description provided for @posDepositHint.
  ///
  /// In en, this message translates to:
  /// **'Deposit {rate} for each bottle not returned. Refundable later.'**
  String posDepositHint(String rate);

  /// No description provided for @posServiceQuantity.
  ///
  /// In en, this message translates to:
  /// **'How many ({unit})'**
  String posServiceQuantity(String unit);

  /// No description provided for @posMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get posMinutes;

  /// No description provided for @posManualAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (₱)'**
  String get posManualAmount;

  /// No description provided for @posManualRange.
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max}'**
  String posManualRange(String min, String max);

  /// No description provided for @posAddons.
  ///
  /// In en, this message translates to:
  /// **'Add-ons'**
  String get posAddons;

  /// No description provided for @posRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get posRequired;

  /// No description provided for @posLineTotal.
  ///
  /// In en, this message translates to:
  /// **'Line total: {amount}'**
  String posLineTotal(String amount);

  /// No description provided for @posStockLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String posStockLeft(int count);

  /// No description provided for @posNoStockSetup.
  ///
  /// In en, this message translates to:
  /// **'Stock not set up'**
  String get posNoStockSetup;

  /// No description provided for @posScanDeleted.
  ///
  /// In en, this message translates to:
  /// **'This item was deleted. It cannot be sold.'**
  String get posScanDeleted;

  /// No description provided for @posScanUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not registered: {code}. Register it or link it to an item, then add it.'**
  String posScanUnknown(String code);

  /// No description provided for @posChooseFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose the options, then add.'**
  String get posChooseFirst;

  /// No description provided for @posNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching items'**
  String get posNoResults;

  /// No description provided for @payTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payTitle;

  /// No description provided for @payCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get payCash;

  /// No description provided for @payGcash.
  ///
  /// In en, this message translates to:
  /// **'GCash'**
  String get payGcash;

  /// No description provided for @payCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get payCashReceived;

  /// No description provided for @payChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get payChange;

  /// No description provided for @payExact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get payExact;

  /// No description provided for @payGcashConfirm.
  ///
  /// In en, this message translates to:
  /// **'I checked my GCash app: {amount} was received'**
  String payGcashConfirm(String amount);

  /// No description provided for @payGcashNote.
  ///
  /// In en, this message translates to:
  /// **'TindaKo does not connect to GCash. Check the payment on your phone first.'**
  String get payGcashNote;

  /// No description provided for @payReference.
  ///
  /// In en, this message translates to:
  /// **'GCash reference (optional)'**
  String get payReference;

  /// No description provided for @payZeroConfirm.
  ///
  /// In en, this message translates to:
  /// **'The total is ₱0.00. Record it as a free sale'**
  String get payZeroConfirm;

  /// No description provided for @payComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete sale'**
  String get payComplete;

  /// No description provided for @payShort.
  ///
  /// In en, this message translates to:
  /// **'Not enough: {amount} more needed'**
  String payShort(String amount);

  /// No description provided for @payDepositIncluded.
  ///
  /// In en, this message translates to:
  /// **'Includes refundable deposit {amount}'**
  String payDepositIncluded(String amount);

  /// No description provided for @saleDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Sale complete'**
  String get saleDoneTitle;

  /// No description provided for @saleReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt {number}'**
  String saleReceipt(String number);

  /// No description provided for @saleGiveChange.
  ///
  /// In en, this message translates to:
  /// **'Give change: {amount}'**
  String saleGiveChange(String amount);

  /// No description provided for @saleNotOfficial.
  ///
  /// In en, this message translates to:
  /// **'Store summary only – not an official receipt or BIR invoice.'**
  String get saleNotOfficial;

  /// No description provided for @saleNew.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get saleNew;

  /// No description provided for @salesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search receipt no. or item'**
  String get salesSearch;

  /// No description provided for @salesToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get salesToday;

  /// No description provided for @salesAllDates.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get salesAllDates;

  /// No description provided for @salesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get salesAll;

  /// No description provided for @salesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sales yet'**
  String get salesEmpty;

  /// No description provided for @salesViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get salesViewDetails;

  /// No description provided for @salesRefundDeposit.
  ///
  /// In en, this message translates to:
  /// **'Refund deposit'**
  String get salesRefundDeposit;

  /// No description provided for @salesReverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse sale'**
  String get salesReverse;

  /// No description provided for @salesReversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get salesReversed;

  /// No description provided for @salesDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s totals'**
  String get salesDailyTitle;

  /// No description provided for @salesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sale} other{{count} sales}}'**
  String salesCount(int count);

  /// No description provided for @salesGross.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get salesGross;

  /// No description provided for @salesReversals.
  ///
  /// In en, this message translates to:
  /// **'Reversals'**
  String get salesReversals;

  /// No description provided for @salesNet.
  ///
  /// In en, this message translates to:
  /// **'Net sales'**
  String get salesNet;

  /// No description provided for @salesCashNet.
  ///
  /// In en, this message translates to:
  /// **'Cash (net)'**
  String get salesCashNet;

  /// No description provided for @salesGcashNet.
  ///
  /// In en, this message translates to:
  /// **'GCash (net)'**
  String get salesGcashNet;

  /// No description provided for @salesDepositsHeld.
  ///
  /// In en, this message translates to:
  /// **'Deposits held (to refund)'**
  String get salesDepositsHeld;

  /// No description provided for @salesKnownCost.
  ///
  /// In en, this message translates to:
  /// **'Known cost'**
  String get salesKnownCost;

  /// No description provided for @salesCostIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Some costs are unknown'**
  String get salesCostIncomplete;

  /// No description provided for @salesReference.
  ///
  /// In en, this message translates to:
  /// **'Ref: {reference}'**
  String salesReference(String reference);

  /// No description provided for @salesReversalReason.
  ///
  /// In en, this message translates to:
  /// **'Reversed: {reason}'**
  String salesReversalReason(String reason);

  /// No description provided for @salesRefundRow.
  ///
  /// In en, this message translates to:
  /// **'{count} bottle(s) refunded: {amount}'**
  String salesRefundRow(int count, String amount);

  /// No description provided for @salesUndoRefund.
  ///
  /// In en, this message translates to:
  /// **'Undo refund'**
  String get salesUndoRefund;

  /// No description provided for @refundBottles.
  ///
  /// In en, this message translates to:
  /// **'Bottles returned now'**
  String get refundBottles;

  /// No description provided for @refundRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} bottle(s) can still be refunded'**
  String refundRemaining(int count);

  /// No description provided for @refundAmount.
  ///
  /// In en, this message translates to:
  /// **'Give back: {amount}'**
  String refundAmount(String amount);

  /// No description provided for @refundBottlesReceived.
  ///
  /// In en, this message translates to:
  /// **'I have the empty bottles'**
  String get refundBottlesReceived;

  /// No description provided for @refundMoneyGiven.
  ///
  /// In en, this message translates to:
  /// **'I gave the money back'**
  String get refundMoneyGiven;

  /// No description provided for @refundConfirm.
  ///
  /// In en, this message translates to:
  /// **'Record refund'**
  String get refundConfirm;

  /// No description provided for @refundMethod.
  ///
  /// In en, this message translates to:
  /// **'Paid back with'**
  String get refundMethod;

  /// No description provided for @reverseReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reverseReason;

  /// No description provided for @reverseGoods.
  ///
  /// In en, this message translates to:
  /// **'The items (and bottles) are back in the store'**
  String get reverseGoods;

  /// No description provided for @reverseMoney.
  ///
  /// In en, this message translates to:
  /// **'The money was returned'**
  String get reverseMoney;

  /// No description provided for @reverseWarning.
  ///
  /// In en, this message translates to:
  /// **'The whole sale is undone: stock, money and deposits go back.'**
  String get reverseWarning;

  /// No description provided for @homeTodaySales.
  ///
  /// In en, this message translates to:
  /// **'Today: {amount}'**
  String homeTodaySales(String amount);

  /// No description provided for @saleErrEmptyCart.
  ///
  /// In en, this message translates to:
  /// **'The cart is empty.'**
  String get saleErrEmptyCart;

  /// No description provided for @saleErrTooManyLines.
  ///
  /// In en, this message translates to:
  /// **'The cart is full. Finish this sale first.'**
  String get saleErrTooManyLines;

  /// No description provided for @saleErrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{name} can no longer be sold.'**
  String saleErrUnavailable(String name);

  /// No description provided for @saleErrInvalidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Check the quantity.'**
  String get saleErrInvalidQuantity;

  /// No description provided for @saleErrServiceInput.
  ///
  /// In en, this message translates to:
  /// **'Enter how many or the amount for {name}.'**
  String saleErrServiceInput(String name);

  /// No description provided for @saleErrManualRange.
  ///
  /// In en, this message translates to:
  /// **'The amount for {name} is outside the allowed range.'**
  String saleErrManualRange(String name);

  /// No description provided for @saleErrAddon.
  ///
  /// In en, this message translates to:
  /// **'Check the add-ons of {name}.'**
  String saleErrAddon(String name);

  /// No description provided for @saleErrDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} would take the same stock twice. Fix its add-ons or supplies in Products.'**
  String saleErrDuplicate(String name);

  /// No description provided for @saleErrAmbiguousSupply.
  ///
  /// In en, this message translates to:
  /// **'{name} is timed and uses supplies; supply use cannot be computed. Remove its supply link.'**
  String saleErrAmbiguousSupply(String name);

  /// No description provided for @saleErrStockSetup.
  ///
  /// In en, this message translates to:
  /// **'Set up the stock of {name} in Inventory first.'**
  String saleErrStockSetup(String name);

  /// No description provided for @saleErrInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock: {name}.'**
  String saleErrInsufficient(String name);

  /// No description provided for @saleErrDepositSetup.
  ///
  /// In en, this message translates to:
  /// **'{name} has a deposit but no empty-bottle stock. Link it in Inventory.'**
  String saleErrDepositSetup(String name);

  /// No description provided for @saleErrExcessEmpties.
  ///
  /// In en, this message translates to:
  /// **'More empty bottles than items bought.'**
  String get saleErrExcessEmpties;

  /// No description provided for @saleErrQuoteChanged.
  ///
  /// In en, this message translates to:
  /// **'Prices or stock changed. Check the cart again.'**
  String get saleErrQuoteChanged;

  /// No description provided for @saleErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The amount is too large.'**
  String get saleErrTooLarge;

  /// No description provided for @saleErrPaymentShort.
  ///
  /// In en, this message translates to:
  /// **'The cash received is less than the total.'**
  String get saleErrPaymentShort;

  /// No description provided for @saleErrGcash.
  ///
  /// In en, this message translates to:
  /// **'Confirm that the GCash payment was received.'**
  String get saleErrGcash;

  /// No description provided for @saleErrZero.
  ///
  /// In en, this message translates to:
  /// **'Confirm the free sale.'**
  String get saleErrZero;

  /// No description provided for @saleErrConflict.
  ///
  /// In en, this message translates to:
  /// **'This sale was already recorded differently. Start a new sale.'**
  String get saleErrConflict;

  /// No description provided for @saleErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get saleErrNotFound;

  /// No description provided for @saleErrAlreadyReversed.
  ///
  /// In en, this message translates to:
  /// **'Already reversed.'**
  String get saleErrAlreadyReversed;

  /// No description provided for @saleErrReversalUnsafe.
  ///
  /// In en, this message translates to:
  /// **'Stock moved after this sale, so it can no longer be reversed exactly. Use Return Sale instead.'**
  String get saleErrReversalUnsafe;

  /// No description provided for @saleErrHasRefunds.
  ///
  /// In en, this message translates to:
  /// **'Undo the deposit refunds of this sale first.'**
  String get saleErrHasRefunds;

  /// No description provided for @saleErrNothingToRefund.
  ///
  /// In en, this message translates to:
  /// **'No deposit to refund on this item.'**
  String get saleErrNothingToRefund;

  /// No description provided for @saleErrRefundExceeds.
  ///
  /// In en, this message translates to:
  /// **'More bottles than can still be refunded.'**
  String get saleErrRefundExceeds;

  /// No description provided for @saleErrConfirm.
  ///
  /// In en, this message translates to:
  /// **'Tick both confirmations first.'**
  String get saleErrConfirm;

  /// No description provided for @saleErrReason.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason.'**
  String get saleErrReason;

  /// No description provided for @saleErrTooLong.
  ///
  /// In en, this message translates to:
  /// **'The text is too long.'**
  String get saleErrTooLong;

  /// No description provided for @saleErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Nothing was recorded; try again.'**
  String get saleErrGeneric;

  /// No description provided for @salesPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get salesPickDate;

  /// No description provided for @posSearchInstead.
  ///
  /// In en, this message translates to:
  /// **'Search item instead'**
  String get posSearchInstead;

  /// No description provided for @fieldProductCode.
  ///
  /// In en, this message translates to:
  /// **'Product Code'**
  String get fieldProductCode;

  /// No description provided for @invDocSaleReturn.
  ///
  /// In en, this message translates to:
  /// **'Sale return'**
  String get invDocSaleReturn;

  /// No description provided for @saleErrAlreadyReturned.
  ///
  /// In en, this message translates to:
  /// **'This sale was already returned.'**
  String get saleErrAlreadyReturned;

  /// No description provided for @saleErrDisposition.
  ///
  /// In en, this message translates to:
  /// **'Choose if {name} goes back to stock or not.'**
  String saleErrDisposition(String name);

  /// No description provided for @saleErrCannotRestock.
  ///
  /// In en, this message translates to:
  /// **'{name} is a supply that was used up. It cannot go back to stock.'**
  String saleErrCannotRestock(String name);

  /// No description provided for @saleErrReturnUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not enough empty bottles in stock to give back to the customer. Count the empties first, or ask the owner.'**
  String get saleErrReturnUnsupported;

  /// No description provided for @saleErrOpeningExists.
  ///
  /// In en, this message translates to:
  /// **'The opening deposits were already entered. Use a correction instead.'**
  String get saleErrOpeningExists;

  /// No description provided for @saleErrLiabilityNegative.
  ///
  /// In en, this message translates to:
  /// **'That would make the bottles owed less than zero.'**
  String get saleErrLiabilityNegative;

  /// No description provided for @posScanSameHint.
  ///
  /// In en, this message translates to:
  /// **'Same item again? Move the barcode away for a moment, or tap +1 more.'**
  String get posScanSameHint;

  /// No description provided for @invSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up Stock'**
  String get invSetupTitle;

  /// No description provided for @invSetupAction.
  ///
  /// In en, this message translates to:
  /// **'Set Up Stock'**
  String get invSetupAction;

  /// No description provided for @invSetupEmpty.
  ///
  /// In en, this message translates to:
  /// **'All tracked products are ready to sell.'**
  String get invSetupEmpty;

  /// No description provided for @invSetupNoPool.
  ///
  /// In en, this message translates to:
  /// **'No stock yet: choose own or shared stock'**
  String get invSetupNoPool;

  /// No description provided for @invSetupNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Not counted yet: enter the opening stock'**
  String get invSetupNotCounted;

  /// No description provided for @invSetupInactive.
  ///
  /// In en, this message translates to:
  /// **'Stock is turned off'**
  String get invSetupInactive;

  /// No description provided for @invSetupZero.
  ///
  /// In en, this message translates to:
  /// **'Out of stock: stock in when it arrives'**
  String get invSetupZero;

  /// No description provided for @invSetupTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn stock back on'**
  String get invSetupTurnOn;

  /// No description provided for @returnTitle.
  ///
  /// In en, this message translates to:
  /// **'Return Sale'**
  String get returnTitle;

  /// No description provided for @returnReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for Return'**
  String get returnReason;

  /// No description provided for @returnRestock.
  ///
  /// In en, this message translates to:
  /// **'Back to Stock'**
  String get returnRestock;

  /// No description provided for @returnNotRecoverable.
  ///
  /// In en, this message translates to:
  /// **'Cannot Go Back to Stock'**
  String get returnNotRecoverable;

  /// No description provided for @returnMoneyGiven.
  ///
  /// In en, this message translates to:
  /// **'Money Returned to the customer'**
  String get returnMoneyGiven;

  /// No description provided for @returnGoodsHandled.
  ///
  /// In en, this message translates to:
  /// **'Items received back (or confirmed unusable)'**
  String get returnGoodsHandled;

  /// No description provided for @returnDepositsReviewed.
  ///
  /// In en, this message translates to:
  /// **'I checked the bottles and deposits above'**
  String get returnDepositsReviewed;

  /// No description provided for @returnTryReverse.
  ///
  /// In en, this message translates to:
  /// **'Was this sale entered by mistake? Undo it exactly instead.'**
  String get returnTryReverse;

  /// No description provided for @returnMoneyBack.
  ///
  /// In en, this message translates to:
  /// **'Give back {amount} by {method}.'**
  String returnMoneyBack(String amount, String method);

  /// No description provided for @returnEmptiesBack.
  ///
  /// In en, this message translates to:
  /// **'Give back {count} empty {name} the customer left.'**
  String returnEmptiesBack(int count, String name);

  /// No description provided for @returnDepositIncluded.
  ///
  /// In en, this message translates to:
  /// **'The bottle deposit of {amount} is included and cancelled.'**
  String returnDepositIncluded(String amount);

  /// No description provided for @returnBlockedRefunds.
  ///
  /// In en, this message translates to:
  /// **'Undo the bottle refunds of this sale first.'**
  String get returnBlockedRefunds;

  /// No description provided for @returnBlockedEmpties.
  ///
  /// In en, this message translates to:
  /// **'Not enough empty {name} in stock to give back.'**
  String returnBlockedEmpties(String name);

  /// No description provided for @returnDetail.
  ///
  /// In en, this message translates to:
  /// **'Returned: {amount} by {method} · {reason}'**
  String returnDetail(String amount, String method, String reason);

  /// No description provided for @returnCostLine.
  ///
  /// In en, this message translates to:
  /// **'Cost back in stock {recovered} · lost {lost}'**
  String returnCostLine(String recovered, String lost);

  /// No description provided for @salesReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get salesReturned;

  /// No description provided for @salesReturns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get salesReturns;

  /// No description provided for @openingTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening Deposits'**
  String get openingTitle;

  /// No description provided for @openingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No opening bottle deposits yet.'**
  String get openingEmpty;

  /// No description provided for @openingHint.
  ///
  /// In en, this message translates to:
  /// **'Bottle deposits customers paid before TindaKo. Not a sale: no cash or stock moves.'**
  String get openingHint;

  /// No description provided for @openingContainer.
  ///
  /// In en, this message translates to:
  /// **'Empty bottle'**
  String get openingContainer;

  /// No description provided for @openingRate.
  ///
  /// In en, this message translates to:
  /// **'Deposit per bottle'**
  String get openingRate;

  /// No description provided for @openingCount.
  ///
  /// In en, this message translates to:
  /// **'Number of bottles'**
  String get openingCount;

  /// No description provided for @openingReference.
  ///
  /// In en, this message translates to:
  /// **'Note or customer (optional)'**
  String get openingReference;

  /// No description provided for @openingAddRow.
  ///
  /// In en, this message translates to:
  /// **'Add another rate'**
  String get openingAddRow;

  /// No description provided for @openingRemoveRow.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get openingRemoveRow;

  /// No description provided for @openingTotal.
  ///
  /// In en, this message translates to:
  /// **'Total owed: {amount}'**
  String openingTotal(String amount);

  /// No description provided for @openingConfirm.
  ///
  /// In en, this message translates to:
  /// **'The counts are right. This is entered once only.'**
  String get openingConfirm;

  /// No description provided for @openingSave.
  ///
  /// In en, this message translates to:
  /// **'Save Opening Deposits'**
  String get openingSave;

  /// No description provided for @openingErrRows.
  ///
  /// In en, this message translates to:
  /// **'Complete every row: bottle, deposit and count.'**
  String get openingErrRows;

  /// No description provided for @openingNoContainers.
  ///
  /// In en, this message translates to:
  /// **'Add an empty-bottle stock item in Inventory first.'**
  String get openingNoContainers;

  /// No description provided for @openingOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Remaining Deposit: {count} · {amount}'**
  String openingOutstanding(int count, String amount);

  /// No description provided for @openingAdjust.
  ///
  /// In en, this message translates to:
  /// **'Correct the count'**
  String get openingAdjust;

  /// No description provided for @openingLess.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get openingLess;

  /// No description provided for @openingMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get openingMore;

  /// No description provided for @openingRefundCount.
  ///
  /// In en, this message translates to:
  /// **'Bottles brought back'**
  String get openingRefundCount;

  /// No description provided for @openingRefundAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay back {amount}'**
  String openingRefundAmount(String amount);

  /// No description provided for @openingMoneyGiven.
  ///
  /// In en, this message translates to:
  /// **'Money given to the customer'**
  String get openingMoneyGiven;

  /// No description provided for @openingUndoBottles.
  ///
  /// In en, this message translates to:
  /// **'The bottles went back to the customer'**
  String get openingUndoBottles;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Sales'**
  String get reviewTitle;

  /// No description provided for @reviewSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get reviewSales;

  /// No description provided for @reviewReversals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 undone sale} other{{count} undone sales}}'**
  String reviewReversals(int count);

  /// No description provided for @reviewReturns.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 return} other{{count} returns}}'**
  String reviewReturns(int count);

  /// No description provided for @reviewMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get reviewMoney;

  /// No description provided for @reviewOpeningRefunds.
  ///
  /// In en, this message translates to:
  /// **'Opening deposits paid back'**
  String get reviewOpeningRefunds;

  /// No description provided for @reviewCashMovement.
  ///
  /// In en, this message translates to:
  /// **'Net cash movement (not a drawer count)'**
  String get reviewCashMovement;

  /// No description provided for @reviewDeposits.
  ///
  /// In en, this message translates to:
  /// **'Bottle deposits'**
  String get reviewDeposits;

  /// No description provided for @reviewDepositsIn.
  ///
  /// In en, this message translates to:
  /// **'Deposits collected'**
  String get reviewDepositsIn;

  /// No description provided for @reviewOpeningRefundCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 opening refund} other{{count} opening refunds}}'**
  String reviewOpeningRefundCount(int count);

  /// No description provided for @reviewSaleDepositsOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed (sales)'**
  String get reviewSaleDepositsOwed;

  /// No description provided for @reviewOpeningOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed (opening)'**
  String get reviewOpeningOwed;

  /// No description provided for @reviewReturnCost.
  ///
  /// In en, this message translates to:
  /// **'Cost of returns'**
  String get reviewReturnCost;

  /// No description provided for @reviewCostIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Some costs are unknown.'**
  String get reviewCostIncomplete;

  /// No description provided for @reviewChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking records…'**
  String get reviewChecking;

  /// No description provided for @reviewNoIssues.
  ///
  /// In en, this message translates to:
  /// **'No problems found in the records.'**
  String get reviewNoIssues;

  /// No description provided for @reviewIssues.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record needs checking} other{{count} records need checking}}'**
  String reviewIssues(int count);

  /// No description provided for @palistaTitle.
  ///
  /// In en, this message translates to:
  /// **'Palista'**
  String get palistaTitle;

  /// No description provided for @palistaTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{amount} owed · {count} customers'**
  String palistaTileSubtitle(String amount, int count);

  /// No description provided for @custSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name, nickname or phone'**
  String get custSearch;

  /// No description provided for @custFilterOwing.
  ///
  /// In en, this message translates to:
  /// **'With debt'**
  String get custFilterOwing;

  /// No description provided for @custFilterPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid up'**
  String get custFilterPaid;

  /// No description provided for @custFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get custFilterAll;

  /// No description provided for @custFilterArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get custFilterArchived;

  /// No description provided for @custAdd.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get custAdd;

  /// No description provided for @custEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customers here yet'**
  String get custEmpty;

  /// No description provided for @custOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String custOwes(String amount);

  /// No description provided for @custPaidUp.
  ///
  /// In en, this message translates to:
  /// **'Paid up'**
  String get custPaidUp;

  /// No description provided for @custOverdue.
  ///
  /// In en, this message translates to:
  /// **'Past due date'**
  String get custOverdue;

  /// No description provided for @custOverLimit.
  ///
  /// In en, this message translates to:
  /// **'Over credit limit'**
  String get custOverLimit;

  /// No description provided for @custActionView.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get custActionView;

  /// No description provided for @custActionRepay.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get custActionRepay;

  /// No description provided for @custActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get custActionEdit;

  /// No description provided for @custActionArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get custActionArchive;

  /// No description provided for @custActionReactivate.
  ///
  /// In en, this message translates to:
  /// **'Bring back to list'**
  String get custActionReactivate;

  /// No description provided for @custMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get custMoreActions;

  /// No description provided for @custFormTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get custFormTitleNew;

  /// No description provided for @custFormTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get custFormTitleEdit;

  /// No description provided for @custName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get custName;

  /// No description provided for @custAlias.
  ///
  /// In en, this message translates to:
  /// **'Nickname (optional)'**
  String get custAlias;

  /// No description provided for @custPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get custPhone;

  /// No description provided for @custNotes.
  ///
  /// In en, this message translates to:
  /// **'Private notes (optional)'**
  String get custNotes;

  /// No description provided for @custLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit (optional)'**
  String get custLimit;

  /// No description provided for @custLimitHelp.
  ///
  /// In en, this message translates to:
  /// **'Blank = no limit. ₱0 = no new credit.'**
  String get custLimitHelp;

  /// No description provided for @custTerm.
  ///
  /// In en, this message translates to:
  /// **'Usual time to pay'**
  String get custTerm;

  /// No description provided for @custTermNone.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get custTermNone;

  /// No description provided for @custTermDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String custTermDays(int days);

  /// No description provided for @custDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another customer has this name. Add a nickname so you can tell them apart.'**
  String get custDuplicate;

  /// No description provided for @custSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get custSave;

  /// No description provided for @custOwnerNote.
  ///
  /// In en, this message translates to:
  /// **'Owner mode is not a lock: anyone holding the phone can turn it on (a PIN comes later).'**
  String get custOwnerNote;

  /// No description provided for @custArchiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}? The history is kept and you can bring them back.'**
  String custArchiveConfirm(String name);

  /// No description provided for @custBalance.
  ///
  /// In en, this message translates to:
  /// **'Remaining debt'**
  String get custBalance;

  /// No description provided for @custLimitShown.
  ///
  /// In en, this message translates to:
  /// **'Credit limit: {amount}'**
  String custLimitShown(String amount);

  /// No description provided for @custNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No credit limit'**
  String get custNoLimit;

  /// No description provided for @custTermShown.
  ///
  /// In en, this message translates to:
  /// **'Usual time to pay: {days} days'**
  String custTermShown(int days);

  /// No description provided for @custOpenItems.
  ///
  /// In en, this message translates to:
  /// **'Still unpaid'**
  String get custOpenItems;

  /// No description provided for @custHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get custHistory;

  /// No description provided for @custPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get custPeriodAll;

  /// No description provided for @custPeriod30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get custPeriod30;

  /// No description provided for @custBalanceBefore.
  ///
  /// In en, this message translates to:
  /// **'Debt before this: {amount}'**
  String custBalanceBefore(String amount);

  /// No description provided for @custRunning.
  ///
  /// In en, this message translates to:
  /// **'Debt {amount}'**
  String custRunning(String amount);

  /// No description provided for @custDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String custDue(String date);

  /// No description provided for @custOriginalDate.
  ///
  /// In en, this message translates to:
  /// **'From the old notebook, {date}'**
  String custOriginalDate(String date);

  /// No description provided for @custTotalCredit.
  ///
  /// In en, this message translates to:
  /// **'Bought on credit'**
  String get custTotalCredit;

  /// No description provided for @custTotalOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening debt'**
  String get custTotalOpening;

  /// No description provided for @custTotalRepaid.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get custTotalRepaid;

  /// No description provided for @custTotalRefunded.
  ///
  /// In en, this message translates to:
  /// **'Money given back'**
  String get custTotalRefunded;

  /// No description provided for @custTotalCorrections.
  ///
  /// In en, this message translates to:
  /// **'Corrections'**
  String get custTotalCorrections;

  /// No description provided for @custTotalCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by returns'**
  String get custTotalCancelled;

  /// No description provided for @evtSaleCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit sale #{receipt}'**
  String evtSaleCredit(String receipt);

  /// No description provided for @evtOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening debt'**
  String get evtOpening;

  /// No description provided for @evtCorrectionUp.
  ///
  /// In en, this message translates to:
  /// **'Correction (added)'**
  String get evtCorrectionUp;

  /// No description provided for @evtCorrectionDown.
  ///
  /// In en, this message translates to:
  /// **'Correction (reduced)'**
  String get evtCorrectionDown;

  /// No description provided for @evtCorrectionUndo.
  ///
  /// In en, this message translates to:
  /// **'Correction undone'**
  String get evtCorrectionUndo;

  /// No description provided for @evtRepayment.
  ///
  /// In en, this message translates to:
  /// **'Payment ({method})'**
  String evtRepayment(String method);

  /// No description provided for @evtRepaymentUndo.
  ///
  /// In en, this message translates to:
  /// **'Payment undone'**
  String get evtRepaymentUndo;

  /// No description provided for @evtSaleCancel.
  ///
  /// In en, this message translates to:
  /// **'Sale #{receipt} cancelled'**
  String evtSaleCancel(String receipt);

  /// No description provided for @evtUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get evtUndone;

  /// No description provided for @evtUndoRepayment.
  ///
  /// In en, this message translates to:
  /// **'Undo this payment'**
  String get evtUndoRepayment;

  /// No description provided for @evtUndoCorrection.
  ///
  /// In en, this message translates to:
  /// **'Undo this correction'**
  String get evtUndoCorrection;

  /// No description provided for @oblSale.
  ///
  /// In en, this message translates to:
  /// **'Receipt #{receipt}'**
  String oblSale(String receipt);

  /// No description provided for @oblCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get oblCorrection;

  /// No description provided for @oblRemaining.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} left'**
  String oblRemaining(String left, String total);

  /// No description provided for @repayTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get repayTitle;

  /// No description provided for @repayAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount paid on the debt'**
  String get repayAmount;

  /// No description provided for @repayFull.
  ///
  /// In en, this message translates to:
  /// **'Whole debt'**
  String get repayFull;

  /// No description provided for @repayCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get repayCashReceived;

  /// No description provided for @repayChange.
  ///
  /// In en, this message translates to:
  /// **'Change: {amount}'**
  String repayChange(String amount);

  /// No description provided for @repayPreview.
  ///
  /// In en, this message translates to:
  /// **'Paid off (oldest first)'**
  String get repayPreview;

  /// No description provided for @repayAfter.
  ///
  /// In en, this message translates to:
  /// **'Remaining debt after: {amount}'**
  String repayAfter(String amount);

  /// No description provided for @repayConfirm.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get repayConfirm;

  /// No description provided for @repayDone.
  ///
  /// In en, this message translates to:
  /// **'Received {amount} ({method}). Remaining debt {left}.'**
  String repayDone(String amount, String method, String left);

  /// No description provided for @repayNotReceipt.
  ///
  /// In en, this message translates to:
  /// **'Not an official receipt.'**
  String get repayNotReceipt;

  /// No description provided for @repayDoneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get repayDoneButton;

  /// No description provided for @openingHelp.
  ///
  /// In en, this message translates to:
  /// **'Debt from your old notebook. It is not a sale and moves no cash or stock.'**
  String get openingHelp;

  /// No description provided for @openingAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount owed'**
  String get openingAmount;

  /// No description provided for @openingDate.
  ///
  /// In en, this message translates to:
  /// **'Date in the old notebook (optional)'**
  String get openingDate;

  /// No description provided for @openingNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get openingNoDate;

  /// No description provided for @openingPickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get openingPickDate;

  /// No description provided for @openingNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get openingNote;

  /// No description provided for @openingOverLimit.
  ///
  /// In en, this message translates to:
  /// **'This is over the credit limit. New credit stays blocked until the debt is lower.'**
  String get openingOverLimit;

  /// No description provided for @correctTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct the debt'**
  String get correctTitle;

  /// No description provided for @correctUp.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get correctUp;

  /// No description provided for @correctDown.
  ///
  /// In en, this message translates to:
  /// **'Reduce'**
  String get correctDown;

  /// No description provided for @correctAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get correctAmount;

  /// No description provided for @correctReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get correctReason;

  /// No description provided for @correctWarning.
  ///
  /// In en, this message translates to:
  /// **'Not for payments or returned goods: use Receive payment or Return.'**
  String get correctWarning;

  /// No description provided for @correctSave.
  ///
  /// In en, this message translates to:
  /// **'Save correction'**
  String get correctSave;

  /// No description provided for @undoTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoTitle;

  /// No description provided for @undoMoneyBack.
  ///
  /// In en, this message translates to:
  /// **'I gave back {amount} ({method})'**
  String undoMoneyBack(String amount, String method);

  /// No description provided for @undoDebtBack.
  ///
  /// In en, this message translates to:
  /// **'The debt goes back up by {amount}.'**
  String undoDebtBack(String amount);

  /// No description provided for @undoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoConfirm;

  /// No description provided for @creditPay.
  ///
  /// In en, this message translates to:
  /// **'On credit'**
  String get creditPay;

  /// No description provided for @creditCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get creditCustomer;

  /// No description provided for @creditPickCustomer.
  ///
  /// In en, this message translates to:
  /// **'Find customer'**
  String get creditPickCustomer;

  /// No description provided for @creditChangeCustomer.
  ///
  /// In en, this message translates to:
  /// **'Change customer'**
  String get creditChangeCustomer;

  /// No description provided for @creditQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'Add “{name}” as a new customer'**
  String creditQuickAdd(String name);

  /// No description provided for @creditCurrentDebt.
  ///
  /// In en, this message translates to:
  /// **'Current debt: {amount}'**
  String creditCurrentDebt(String amount);

  /// No description provided for @creditPaidNow.
  ///
  /// In en, this message translates to:
  /// **'Paid now (optional)'**
  String get creditPaidNow;

  /// No description provided for @creditDepositNote.
  ///
  /// In en, this message translates to:
  /// **'Bottle deposit {amount} must be paid now.'**
  String creditDepositNote(String amount);

  /// No description provided for @creditNewDebt.
  ///
  /// In en, this message translates to:
  /// **'New debt: {amount}'**
  String creditNewDebt(String amount);

  /// No description provided for @creditResulting.
  ///
  /// In en, this message translates to:
  /// **'Total debt after: {amount}'**
  String creditResulting(String amount);

  /// No description provided for @creditDue.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get creditDue;

  /// No description provided for @creditConfirm.
  ///
  /// In en, this message translates to:
  /// **'Put on {name}\'s credit'**
  String creditConfirm(String name);

  /// No description provided for @creditDone.
  ///
  /// In en, this message translates to:
  /// **'Recorded. {name} now owes {amount}.'**
  String creditDone(String name, String amount);

  /// No description provided for @settleCredit.
  ///
  /// In en, this message translates to:
  /// **'On credit'**
  String get settleCredit;

  /// No description provided for @settlePartly.
  ///
  /// In en, this message translates to:
  /// **'Partly paid'**
  String get settlePartly;

  /// No description provided for @settleSettled.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get settleSettled;

  /// No description provided for @salesFilterCredit.
  ///
  /// In en, this message translates to:
  /// **'On credit'**
  String get salesFilterCredit;

  /// No description provided for @saleDetailCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer: {name}'**
  String saleDetailCustomer(String name);

  /// No description provided for @saleDetailCredit.
  ///
  /// In en, this message translates to:
  /// **'On credit {credit} · {left} left'**
  String saleDetailCredit(String credit, String left);

  /// No description provided for @returnCreditCancel.
  ///
  /// In en, this message translates to:
  /// **'Debt cancelled (not refunded): {amount}'**
  String returnCreditCancel(String amount);

  /// No description provided for @returnCreditRefund.
  ///
  /// In en, this message translates to:
  /// **'Give back {amount} ({method})'**
  String returnCreditRefund(String amount, String method);

  /// No description provided for @returnBlockedNoncash.
  ///
  /// In en, this message translates to:
  /// **'A debt correction is applied to this sale. Undo that correction in Palista first.'**
  String get returnBlockedNoncash;

  /// No description provided for @reviewPalista.
  ///
  /// In en, this message translates to:
  /// **'Palista (customer credit)'**
  String get reviewPalista;

  /// No description provided for @reviewCreditSales.
  ///
  /// In en, this message translates to:
  /// **'Sales on credit (revenue)'**
  String get reviewCreditSales;

  /// No description provided for @reviewNewDebt.
  ///
  /// In en, this message translates to:
  /// **'New debt from sales'**
  String get reviewNewDebt;

  /// No description provided for @reviewCollectionsCash.
  ///
  /// In en, this message translates to:
  /// **'Debt payments, cash'**
  String get reviewCollectionsCash;

  /// No description provided for @reviewCollectionsGcash.
  ///
  /// In en, this message translates to:
  /// **'Debt payments, GCash'**
  String get reviewCollectionsGcash;

  /// No description provided for @reviewRepayRefundCash.
  ///
  /// In en, this message translates to:
  /// **'Payments given back, cash'**
  String get reviewRepayRefundCash;

  /// No description provided for @reviewRepayRefundGcash.
  ///
  /// In en, this message translates to:
  /// **'Payments given back, GCash'**
  String get reviewRepayRefundGcash;

  /// No description provided for @reviewCreditCancelled.
  ///
  /// In en, this message translates to:
  /// **'Debt cancelled by returns'**
  String get reviewCreditCancelled;

  /// No description provided for @reviewOpeningDebt.
  ///
  /// In en, this message translates to:
  /// **'Opening debt (not a sale)'**
  String get reviewOpeningDebt;

  /// No description provided for @reviewCorrections.
  ///
  /// In en, this message translates to:
  /// **'Debt corrections (no cash)'**
  String get reviewCorrections;

  /// No description provided for @reviewReceivables.
  ///
  /// In en, this message translates to:
  /// **'Total owed by customers (end of day)'**
  String get reviewReceivables;

  /// No description provided for @credErrNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Type the customer\'s name.'**
  String get credErrNameRequired;

  /// No description provided for @credErrTooLong.
  ///
  /// In en, this message translates to:
  /// **'That text is too long.'**
  String get credErrTooLong;

  /// No description provided for @credErrAmount.
  ///
  /// In en, this message translates to:
  /// **'Type an amount more than ₱0.'**
  String get credErrAmount;

  /// No description provided for @credErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That amount is too large.'**
  String get credErrTooLarge;

  /// No description provided for @credErrLimit.
  ///
  /// In en, this message translates to:
  /// **'The credit limit is not valid.'**
  String get credErrLimit;

  /// No description provided for @credErrTerm.
  ///
  /// In en, this message translates to:
  /// **'Choose a time to pay between 1 and 365 days.'**
  String get credErrTerm;

  /// No description provided for @credErrDate.
  ///
  /// In en, this message translates to:
  /// **'That date is not valid.'**
  String get credErrDate;

  /// No description provided for @credErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'This customer was not found.'**
  String get credErrNotFound;

  /// No description provided for @credErrArchived.
  ///
  /// In en, this message translates to:
  /// **'This customer is archived. Bring them back to the list first.'**
  String get credErrArchived;

  /// No description provided for @credErrBalanceNotZero.
  ///
  /// In en, this message translates to:
  /// **'Only a customer with no debt can be archived.'**
  String get credErrBalanceNotZero;

  /// No description provided for @credErrOpeningExists.
  ///
  /// In en, this message translates to:
  /// **'This customer\'s opening debt was already recorded. Use Correct the debt instead.'**
  String get credErrOpeningExists;

  /// No description provided for @credErrNothingToCredit.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to put on credit. Use Cash or GCash.'**
  String get credErrNothingToCredit;

  /// No description provided for @credErrDeposit.
  ///
  /// In en, this message translates to:
  /// **'The bottle deposit must be paid now, not on credit.'**
  String get credErrDeposit;

  /// No description provided for @credErrLimitExceeded.
  ///
  /// In en, this message translates to:
  /// **'This goes over the customer\'s credit limit. Lower the amount or collect a payment first.'**
  String get credErrLimitExceeded;

  /// No description provided for @credErrExceedsBalance.
  ///
  /// In en, this message translates to:
  /// **'That is more than the customer owes.'**
  String get credErrExceedsBalance;

  /// No description provided for @credErrPreviewChanged.
  ///
  /// In en, this message translates to:
  /// **'The debt changed. Check the new breakdown and confirm again.'**
  String get credErrPreviewChanged;

  /// No description provided for @credErrPaymentShort.
  ///
  /// In en, this message translates to:
  /// **'Cash received is less than the amount.'**
  String get credErrPaymentShort;

  /// No description provided for @credErrGcash.
  ///
  /// In en, this message translates to:
  /// **'Confirm that the GCash transfer arrived.'**
  String get credErrGcash;

  /// No description provided for @credErrConfirm.
  ///
  /// In en, this message translates to:
  /// **'Please confirm first.'**
  String get credErrConfirm;

  /// No description provided for @credErrReason.
  ///
  /// In en, this message translates to:
  /// **'Type the reason.'**
  String get credErrReason;

  /// No description provided for @credErrObligationCancelled.
  ///
  /// In en, this message translates to:
  /// **'This payment went to a sale that was returned. It cannot be undone.'**
  String get credErrObligationCancelled;

  /// No description provided for @credErrRepaymentRefunded.
  ///
  /// In en, this message translates to:
  /// **'Part of this payment was already given back. It cannot be undone.'**
  String get credErrRepaymentRefunded;

  /// No description provided for @credErrAlreadyUndone.
  ///
  /// In en, this message translates to:
  /// **'This was already undone.'**
  String get credErrAlreadyUndone;

  /// No description provided for @credErrNoncash.
  ///
  /// In en, this message translates to:
  /// **'A debt correction is applied to this sale. Undo that correction in Palista first.'**
  String get credErrNoncash;

  /// No description provided for @credErrConflict.
  ///
  /// In en, this message translates to:
  /// **'This was already saved with different details. Start again.'**
  String get credErrConflict;

  /// No description provided for @debtOpeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening debt'**
  String get debtOpeningTitle;

  /// No description provided for @debtOpeningConfirm.
  ///
  /// In en, this message translates to:
  /// **'I checked this amount against the old notebook'**
  String get debtOpeningConfirm;

  /// No description provided for @debtOpeningSave.
  ///
  /// In en, this message translates to:
  /// **'Record opening debt'**
  String get debtOpeningSave;

  /// No description provided for @custActionOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening debt'**
  String get custActionOpening;

  /// No description provided for @custActionCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct the debt'**
  String get custActionCorrect;

  /// No description provided for @creditNoCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customer found'**
  String get creditNoCustomers;

  /// No description provided for @creditLimitLeft.
  ///
  /// In en, this message translates to:
  /// **'Can still borrow {amount}'**
  String creditLimitLeft(String amount);

  /// No description provided for @creditBlocked.
  ///
  /// In en, this message translates to:
  /// **'No new credit for this customer'**
  String get creditBlocked;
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
