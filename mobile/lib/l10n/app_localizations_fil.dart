// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Filipino Pilipino (`fil`).
class AppLocalizationsFil extends AppLocalizations {
  AppLocalizationsFil([String locale = 'fil']) : super(locale);

  @override
  String get appTitle => 'TindaKo';

  @override
  String get greeting => 'Magandang araw!';

  @override
  String get offlineStatus => 'Offline mode — naka-save sa phone';

  @override
  String get demoBanner => 'DEMO MODE — halimbawang paninda at presyo lang';

  @override
  String get moduleSell => 'Magbenta';

  @override
  String get modulePrices => 'Presyo';

  @override
  String get moduleCredit => 'Palista';

  @override
  String get moduleProducts => 'Paninda';

  @override
  String get moduleAddStock => 'Dagdag Stock';

  @override
  String get moduleSales => 'Mga Benta';

  @override
  String get notYetAvailableShort => 'Hindi pa available';

  @override
  String get settingsTitle => 'Mga Setting';

  @override
  String get comingSoonTitle => 'Hindi pa available';

  @override
  String comingSoonBody(String module) {
    return 'Ang $module ay hindi pa magagamit. Idadagdag ito sa susunod na update.';
  }

  @override
  String get goBack => 'Bumalik';

  @override
  String get searchLabel => 'Maghanap ng paninda';

  @override
  String get searchHint => 'Pangalan, SKU o barcode';

  @override
  String get clearSearch => 'Burahin ang hinahanap';

  @override
  String noResults(String query) {
    return 'Walang nahanap para sa \"$query\". Suriin ang spelling o subukan ang ibang pangalan.';
  }

  @override
  String get emptyCatalog => 'Wala pang paninda.';

  @override
  String productActions(String name) {
    return 'Iba pang aksyon para sa $name';
  }

  @override
  String get viewDetails => 'Tingnan ang detalye';

  @override
  String get detailsTitle => 'Detalye ng paninda';

  @override
  String get close => 'Isara';

  @override
  String get fieldAlias => 'Ibang tawag';

  @override
  String get fieldSku => 'SKU';

  @override
  String get fieldCategory => 'Kategorya';

  @override
  String get fieldBaseUnit => 'Yunit';

  @override
  String get fieldBarcode => 'Barcode';

  @override
  String get fieldPrices => 'Mga presyo';

  @override
  String get noBarcode => 'Walang barcode';

  @override
  String get unitPiece => 'piraso';

  @override
  String get unitGram => 'gramo';

  @override
  String get unitMilliliter => 'mililitro';

  @override
  String get stockNotAvailable => 'Wala pang bilang ng stock sa ngayon.';

  @override
  String variantPriceSemantics(String label, String price) {
    return '$label, $price';
  }

  @override
  String get loadError =>
      'Hindi ma-load ang data. Pakisara at buksan muli ang app.';

  @override
  String get settingsLanguage => 'Wika';

  @override
  String get languageFilipino => 'Filipino';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsTextSize => 'Laki ng sulat';

  @override
  String get textSizeNormal => 'Karaniwan';

  @override
  String get textSizeLarge => 'Malaki';

  @override
  String get textSizeExtraLarge => 'Mas malaki';

  @override
  String get textSizeNote => 'Dagdag ito sa laki ng font na naka-set sa phone.';

  @override
  String get settingsMode => 'Ayos ng screen';

  @override
  String get modeSimple => 'Simple';

  @override
  String get modeOwner => 'Pang-may-ari';

  @override
  String get modeNote => 'Pang-display lang ito. Hindi ito password o lock.';

  @override
  String get settingsAbout => 'Tungkol sa app';

  @override
  String appVersion(String version) {
    return 'Bersyon $version';
  }

  @override
  String get offlineOnlyNote =>
      'Offline lang gumagana ang app. Naka-save ang data sa phone na ito at wala pang backup o sync.';
}
