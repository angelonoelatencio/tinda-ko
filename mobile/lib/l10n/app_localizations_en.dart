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
      'This app works offline only. Data is saved on this phone and is not backed up or synced yet.';
}
