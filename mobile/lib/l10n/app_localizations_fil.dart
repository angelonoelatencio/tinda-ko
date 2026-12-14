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
      'Offline lang gumagana ang app. Naka-save ang datos sa teleponong ito at walang sync. Gumawa ng backup sa itaas at magtabi ng kopya sa labas ng telepono.';

  @override
  String get save => 'I-save';

  @override
  String get cancel => 'Kanselahin';

  @override
  String get editAction => 'I-edit';

  @override
  String get deleteAction => 'Burahin';

  @override
  String get renameAction => 'Palitan ang pangalan';

  @override
  String get deleted => 'Nabura na.';

  @override
  String get discardTitle => 'Itapon ang mga binago?';

  @override
  String get discardBody => 'Hindi pa naka-save ang mga binago mo.';

  @override
  String get discard => 'Itapon';

  @override
  String get keepEditing => 'Ituloy ang pag-edit';

  @override
  String get setupTitle => 'I-set up ang tindahan';

  @override
  String get setupBody =>
      'Ilagay ang pangalan ng tindahan. Mapapalitan ito mamaya sa Mga Setting. Walang account o internet na kailangan.';

  @override
  String get setupSave => 'Simulan ang TindaKo';

  @override
  String get storeNameLabel => 'Pangalan ng tindahan';

  @override
  String get storeNameBlank => 'Pakilagay ang pangalan ng tindahan.';

  @override
  String storeNameTooLong(int max) {
    return 'Hanggang $max na titik lang.';
  }

  @override
  String get renameStoreTitle => 'Palitan ang pangalan ng tindahan';

  @override
  String get settingsStore => 'Tindahan';

  @override
  String get settingsCategories => 'Mga kategorya ng paninda';

  @override
  String get productsTitle => 'Paninda';

  @override
  String get addProduct => 'Dagdag Paninda';

  @override
  String get allCategories => 'Lahat';

  @override
  String get uncategorized => 'Walang kategorya';

  @override
  String get productsEmpty =>
      'Wala pang paninda. Pindutin ang \"Dagdag Paninda\" para magdagdag.';

  @override
  String moreVariants(int count) {
    return '+$count pa';
  }

  @override
  String get newProductTitle => 'Bagong paninda';

  @override
  String get editProductTitle => 'I-edit ang paninda';

  @override
  String get savedProduct => 'Na-save na.';

  @override
  String get fieldName => 'Pangalan ng paninda';

  @override
  String get fieldAliases => 'Ibang tawag (paghiwalayin ng kuwit)';

  @override
  String legacyCategoryNote(String name) {
    return 'Lumang kategorya: \"$name\". Pumili ng Kategorya.';
  }

  @override
  String get photoLabel => 'Larawan';

  @override
  String get takePhoto => 'Kumuha ng larawan';

  @override
  String get choosePhoto => 'Pumili sa gallery';

  @override
  String get removePhoto => 'Alisin ang larawan';

  @override
  String get photoPermissionDenied =>
      'Hindi pinayagan ang camera o larawan. Maaari itong payagan sa settings ng telepono.';

  @override
  String get photoUnavailable => 'Hindi mabuksan ang camera o gallery.';

  @override
  String get photoInvalid =>
      'Hindi magamit ang larawang iyon. Subukan ang ibang larawan.';

  @override
  String get photoRecovered => 'Naibalik ang larawang kinuha kanina.';

  @override
  String get variantsHeader => 'Mga sukat at presyo';

  @override
  String variantHeading(int number) {
    return 'Sukat $number';
  }

  @override
  String removeVariant(String label) {
    return 'Alisin ang $label';
  }

  @override
  String get addVariant => 'Magdagdag ng sukat';

  @override
  String get fieldLabel => 'Pangalan ng sukat (hal. 250 mL, 1 pakete)';

  @override
  String get fieldQuantity => 'Dami';

  @override
  String get fieldSellingPrice => 'Presyo ng Benta';

  @override
  String get fieldBarcodeOptional => 'Barcode (opsyonal)';

  @override
  String get ownerOnlyNote =>
      'Sa Owner view lang makikita ang puhunan at tubo. Display setting lang ito, hindi seguridad.';

  @override
  String get costSection => 'Presyo ng Puhunan';

  @override
  String get costUnknown => 'Hindi alam';

  @override
  String get costModeUnit => 'Bawat piraso (Tingi)';

  @override
  String get costModeBulk => 'Maramihan';

  @override
  String get fieldUnitCost => 'Presyo ng Puhunan';

  @override
  String get fieldBulkCost => 'Halaga ng maramihang bili';

  @override
  String get fieldBulkQuantity => 'Dami ng maramihang bili';

  @override
  String get fieldPackagingCost => 'Lalagyan bawat tingi';

  @override
  String get packagingNote =>
      'Idinadagdag ang lalagyan sa bawat tingi. Hindi kasama sa tantiya ang natapon o nasayang.';

  @override
  String get openCalculator => 'Calculator ng presyo';

  @override
  String get fieldProfit => 'Tubo';

  @override
  String get fieldMargin => 'Margin';

  @override
  String get fieldMarkup => 'Patong (markup)';

  @override
  String profitSummary(String cost, String profit, String margin) {
    return 'Puhunan $cost · Tubo $profit · Margin $margin';
  }

  @override
  String get profitUnknown =>
      'Hindi alam ang tubo (walang nakalagay na puhunan).';

  @override
  String get belowCostWarning =>
      'Mas mababa ang Presyo ng Benta kaysa sa puhunan.';

  @override
  String get confirmBelowCostTitle => 'Ibenta nang lugi?';

  @override
  String confirmBelowCostBody(String label) {
    return 'Mas mababa sa puhunan ang presyo ng $label. I-save pa rin?';
  }

  @override
  String get saveAnyway => 'I-save pa rin';

  @override
  String deleteProductTitle(String name) {
    return 'Burahin ang $name?';
  }

  @override
  String get deleteProductBody =>
      'Aalisin ito sa listahan ng paninda at presyo, kasama ang lahat ng sukat. Mananatili ang kasaysayan nito.';

  @override
  String get calcTitle => 'Calculator ng presyo';

  @override
  String calcFor(String label) {
    return 'Para sa: $label';
  }

  @override
  String get calcMarkupHelp =>
      'Ang patong (markup) ay tubo kumpara sa puhunan. 20% na patong sa puhunang ₱19.00 = ₱22.80.';

  @override
  String get calcMarginHelp =>
      'Ang margin ay bahagi ng Presyo ng Benta na tubo. 20% na margin sa puhunang ₱19.00 = ₱23.75.';

  @override
  String get calcPercentLabel => 'Target na porsiyento';

  @override
  String get calcRounding => 'I-round pataas ang presyo sa';

  @override
  String get roundCentavo => 'Sentimo';

  @override
  String get roundPeso => 'Buong piso';

  @override
  String get calcPortionCost => 'Puhunan bawat tingi';

  @override
  String get calcSuggested => 'Mungkahing presyo';

  @override
  String calcAtPrice(String price) {
    return 'Sa $price';
  }

  @override
  String calcAtCurrent(String price) {
    return 'Sa kasalukuyang presyo na $price';
  }

  @override
  String get calcApply => 'Gamitin ang presyong ito';

  @override
  String get calcNeedInputs =>
      'Ilagay ang puhunan at target na porsiyento para makita ang mungkahi.';

  @override
  String get calcNeedQuantity => 'Ilagay muna ang dami ng sukat na ito.';

  @override
  String get calcMarginTooHigh => 'Dapat mas mababa sa 100% ang margin.';

  @override
  String errInVariant(int number, String message) {
    return 'Sukat $number: $message';
  }

  @override
  String get errBlankName => 'Pakilagay ang pangalan ng paninda.';

  @override
  String get errTooLong => 'Masyadong mahaba ito.';

  @override
  String get errBlankSku =>
      'Pakilagay ang SKU, o pindutin ang \"Gumawa ng SKU\".';

  @override
  String get errDuplicateSku =>
      'Gamit na ang SKU na ito (o ng nabura nang paninda).';

  @override
  String get errNoVariants => 'Magdagdag ng kahit isang sukat na may presyo.';

  @override
  String get errBlankLabel => 'Pakilagay ang pangalan ng sukat.';

  @override
  String get errInvalidQuantity =>
      'Maglagay ng dami na higit sa zero (buong gramo, mililitro o piraso).';

  @override
  String get errInvalidAmount =>
      'Maglagay ng tamang halaga sa piso, hal. 23 o 23.50.';

  @override
  String get errAmountTooLarge => 'Masyadong malaki ang halaga.';

  @override
  String get errInvalidCost => 'Pakisuri ang mga halaga ng puhunan.';

  @override
  String get errPortionExceedsBulk =>
      'Mas malaki ang sukat na ito kaysa sa maramihang bili.';

  @override
  String get errDuplicateBarcodeInForm =>
      'Magkapareho ang barcode ng dalawang sukat.';

  @override
  String get errDuplicateBarcode =>
      'Gamit na ang barcode na ito (o ng nabura nang item).';

  @override
  String get errInvalidCategory =>
      'Wala na ang kategoryang iyon. Pumili ng iba.';

  @override
  String get errCategoryNameTaken => 'May kategorya nang ganito ang pangalan.';

  @override
  String get errBlankCategoryName => 'Pakilagay ang pangalan ng kategorya.';

  @override
  String errCategoryInUse(int count) {
    return 'May $count paninda pa sa kategoryang ito.';
  }

  @override
  String get errStaleVersion =>
      'Nabago ito sa ibang screen. Pakisara at buksan muli.';

  @override
  String get errNotFound => 'Wala na ang item na ito.';

  @override
  String get categoriesTitle => 'Mga Kategorya';

  @override
  String get addCategory => 'Dagdag Kategorya';

  @override
  String get newCategoryTitle => 'Bagong Kategorya';

  @override
  String get renameCategoryTitle => 'Palitan ang pangalan ng Kategorya';

  @override
  String get categoryNameLabel => 'Pangalan ng Kategorya';

  @override
  String get categoriesEmpty =>
      'Wala pang kategorya. Pindutin ang \"Dagdag Kategorya\" para magdagdag.';

  @override
  String categoryProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paninda',
      one: '1 paninda',
      zero: 'Walang paninda',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryTitle(String name) {
    return 'Burahin ang kategoryang \"$name\"?';
  }

  @override
  String deleteCategoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'May $count paninda sa kategoryang ito. Ilipat sila sa:',
      one: 'May 1 paninda sa kategoryang ito. Ilipat ito sa:',
    );
    return '$_temp0';
  }

  @override
  String get deleteCategoryBody => 'Walang paninda na mabubura.';

  @override
  String get moveAndDelete => 'Ilipat at burahin';

  @override
  String get settingsBackup => 'Backup';

  @override
  String get backupNote =>
      'Kinokopya ng backup ang mga paninda, larawan, setting at mga nakabinbing pagbabago sa iisang file. I-save ito, at magtabi ng kopya sa labas ng teleponong ito (hal. sa computer). Kapag in-uninstall ang app, maaaring mabura ang datos na nasa teleponong ito lang.';

  @override
  String get backupPrivacyNote =>
      'Hindi naka-encrypt ang backup file at may pribadong datos ng tindahan. Itago ito nang maayos.';

  @override
  String get backupCreate => 'Gumawa ng backup';

  @override
  String get backupNever => 'Wala pang backup.';

  @override
  String backupLast(String date) {
    return 'Huling backup: $date';
  }

  @override
  String get backupInProgress => 'Ginagawa ang backup…';

  @override
  String backupSaved(String file) {
    return 'Na-save ang backup: $file';
  }

  @override
  String get backupCancelled => 'Hindi na-save ang backup.';

  @override
  String get backupFailed =>
      'Hindi nagawa ang backup. Hindi nagbago ang datos mo.';

  @override
  String get restoreAction => 'Ibalik mula sa backup';

  @override
  String get restoreChecking => 'Sinusuri ang backup file…';

  @override
  String get restoreConfirmTitle =>
      'Palitan ang lahat ng datos ng backup na ito?';

  @override
  String restoreConfirmBody(String store, String date, int count) {
    return 'Backup ng $store noong $date ($count paninda).\n\nPAPALITAN ng backup na ito ang lahat ng nasa TindaKo sa teleponong ito. Mawawala ang mga binago pagkatapos ng $date. May safety copy muna ng kasalukuyang datos.';
  }

  @override
  String get restoreConfirm => 'Palitan ang datos';

  @override
  String get restoreInProgress => 'Ibinabalik ang backup… Huwag isara ang app.';

  @override
  String get restoreDone => 'Naibalik na ang backup.';

  @override
  String get restoreFailedKept =>
      'Hindi natuloy ang pag-restore. Naiwan ang dating datos.';

  @override
  String get restoreInterruptedRecovered =>
      'Hindi natapos ang huling pag-restore. Naiwan ang dating datos.';

  @override
  String get backupErrNotArchive =>
      'Hindi ito TindaKo backup file, o sira ito.';

  @override
  String get backupErrDamaged =>
      'Sira ang backup file (hindi tugma ang pagsusuri).';

  @override
  String get backupErrUnsafe =>
      'May hindi inaasahang laman ang file kaya tinanggihan.';

  @override
  String get backupErrNewer =>
      'Galing sa mas bagong bersyon ng TindaKo ang backup na ito. I-update muna ang app.';

  @override
  String get backupErrWrongProfile =>
      'Galing ang backup na ito sa demo (o sa totoong) tindahan at hindi maibabalik dito.';

  @override
  String get backupErrDifferentStore =>
      'Para sa ibang tindahan ang backup na ito. Hindi pa suportado ang paglipat ng ibang tindahan.';

  @override
  String get backupErrTooLarge => 'Masyadong malaki ang backup file.';

  @override
  String get errInvalidPricing =>
      'Suriin ang paraan ng pagpepresyo ng serbisyo o bayad na ito.';

  @override
  String get errInvalidUnit => 'Pumili ng tamang unit para sa presyong ito.';

  @override
  String get errInvalidChargeClass =>
      'Piliin kung anong uri ng dagdag bayad ito.';

  @override
  String get scanTitle => 'I-scan ang Barcode';

  @override
  String get scanHint => 'Itapat ang camera sa barcode.';

  @override
  String scanFound(String code) {
    return 'Barcode: $code';
  }

  @override
  String get scanUse => 'Gamitin ito';

  @override
  String get scanAgain => 'I-scan ulit';

  @override
  String get scanTypeManually => 'I-type ang barcode';

  @override
  String get scanTorch => 'Ilaw';

  @override
  String get scanPermissionDenied =>
      'Hindi magamit ng TindaKo ang camera. Payagan ang camera sa Settings ng telepono, o i-type ang barcode.';

  @override
  String get scanUnavailable =>
      'Hindi magamit ang camera. I-type na lang ang barcode.';

  @override
  String get errInvalidBarcodeText => 'I-type ang barcode nang walang espasyo.';

  @override
  String get scanReplaceTitle => 'Palitan ang barcode?';

  @override
  String scanReplaceBody(String oldCode, String newCode) {
    return 'May barcode na ito: $oldCode. Palitan ng $newCode? Hindi pa ito mase-save hangga\'t hindi mo pinipindot ang I-save.';
  }

  @override
  String get replaceAction => 'Palitan';

  @override
  String get lookupUnknownTitle => 'Walang ganitong barcode';

  @override
  String lookupUnknownBody(String code) {
    return 'Wala pang paninda na may barcode na $code.';
  }

  @override
  String get lookupSearch => 'Hanapin sa pangalan';

  @override
  String get lookupNewProduct => 'Idagdag bilang bagong paninda';

  @override
  String get lookupDeletedTitle => 'Binurang paninda';

  @override
  String lookupDeletedBody(String name) {
    return 'Binura na ang $name at hindi na maaaring ibenta. Nakareserba pa rin ang barcode nito.';
  }

  @override
  String get kindMerchandise => 'Paninda';

  @override
  String get kindService => 'Serbisyo';

  @override
  String get kindCharge => 'Dagdag Bayad';

  @override
  String get allKinds => 'Lahat ng uri';

  @override
  String get fieldKind => 'Uri';

  @override
  String get fieldChargeClass => 'Uri ng dagdag bayad';

  @override
  String get chargeClassPackaging => 'Balot/Lalagyan';

  @override
  String get chargeClassOther => 'Ibang bayad';

  @override
  String get packagingChargeNote =>
      'Ang bayad sa balot ay binabayaran ng customer. Ang sarili mong gastos sa supot o lalagyan ay nasa gastos sa balot ng paninda, kaya hindi ito nadodoble.';

  @override
  String get servicesTitle => 'Mga Serbisyo';

  @override
  String get fieldPricingMode => 'Paano sinisingil';

  @override
  String get pricingFixed => 'Takdang presyo';

  @override
  String get pricingPerQuantity => 'Bawat unit (hal. bawat pahina)';

  @override
  String get pricingPerDuration => 'Bawat oras o minuto';

  @override
  String get pricingManual => 'Itina-type ang halaga sa pagbenta';

  @override
  String get fieldPricingUnit => 'Unit';

  @override
  String fieldRatePer(String unit) {
    return 'Presyo bawat $unit';
  }

  @override
  String get fieldSuggestedAmount => 'Karaniwang halaga';

  @override
  String get fieldManualMin => 'Pinakamababa (opsyonal)';

  @override
  String get fieldManualMax => 'Pinakamataas (opsyonal)';

  @override
  String servicePreview(String qty, String unit, String total) {
    return 'Halimbawa: $qty $unit = $total';
  }

  @override
  String get unitPack => 'pakete';

  @override
  String get unitBottle => 'bote';

  @override
  String get unitBag => 'supot';

  @override
  String get unitCup => 'tasa';

  @override
  String get unitPlate => 'plato';

  @override
  String get unitPage => 'pahina';

  @override
  String get unitSession => 'beses';

  @override
  String get unitKilogram => 'kilo';

  @override
  String get unitLiter => 'litro';

  @override
  String get unitMinute => 'minuto';

  @override
  String get unitHour => 'oras';

  @override
  String get dimCount => 'Bilang';

  @override
  String get dimMass => 'Timbang';

  @override
  String get dimVolume => 'Dami ng likido';

  @override
  String get dimTime => 'Oras';

  @override
  String get settingsUnits => 'Mga Unit';

  @override
  String get unitsTitle => 'Mga Unit';

  @override
  String get addUnit => 'Magdagdag ng unit';

  @override
  String get newUnitTitle => 'Bagong unit';

  @override
  String get editUnitTitle => 'Baguhin ang unit';

  @override
  String get fieldUnitName => 'Pangalan ng unit';

  @override
  String get fieldDimension => 'Sinusukat';

  @override
  String get fieldFactor => 'Laki sa batayang unit';

  @override
  String get factorHelp =>
      'Batayang unit: 1 piraso, 1 gramo, 1 mililitro o 1 minuto. Halimbawa: 30 minutong session ay 30.';

  @override
  String get unitStandard => 'Karaniwang unit';

  @override
  String get unitCustom => 'Sariling unit';

  @override
  String unitSize(String dimension, int factor) {
    return '$dimension · $factor';
  }

  @override
  String unitUsage(int count) {
    return 'Ginagamit ng $count presyo';
  }

  @override
  String get deleteUnitTitle => 'Burahin ang unit?';

  @override
  String deleteUnitBody(String name) {
    return 'Burahin ang $name? Hindi na ito maibabalik.';
  }

  @override
  String get errUnitLabelTaken => 'May ibang unit na may ganitong pangalan.';

  @override
  String get errUnitInUse =>
      'May presyong gumagamit ng unit na ito. Maaari itong palitan ng pangalan, pero gumawa ng bagong unit para baguhin ang laki.';

  @override
  String get errUnitStandard => 'Hindi mababago ang karaniwang unit.';

  @override
  String get errUnitFactor =>
      'Maglagay ng buong numero mula 1 hanggang 100,000,000.';

  @override
  String get errUnitBlank => 'Ilagay ang pangalan ng unit.';

  @override
  String get addonsHeader => 'Dagdag Bayad';

  @override
  String get addonsEmpty => 'Walang dagdag.';

  @override
  String get addAddon => 'Magdagdag ng dagdag';

  @override
  String get newAddonTitle => 'Bagong dagdag';

  @override
  String get editAddonTitle => 'Baguhin ang dagdag';

  @override
  String get fieldAddonItem => 'Idadagdag';

  @override
  String get fieldAppliesTo => 'Para sa';

  @override
  String get allSizes => 'Lahat ng laki';

  @override
  String get addonRequired => 'Laging kasama';

  @override
  String get addonOptional => 'Opsyonal';

  @override
  String get fieldChargePer => 'Paano sinisingil';

  @override
  String get chargePerUnit => 'Bawat pirasong order';

  @override
  String get chargePerLine => 'Isang beses bawat order';

  @override
  String get fieldDefaultQty => 'Karaniwang dami';

  @override
  String get fieldMinQty => 'Pinakamababa';

  @override
  String get fieldMaxQty => 'Pinakamarami';

  @override
  String get addonActive => 'Inaalok';

  @override
  String addonSummary(String rule, String per, int min, int max) {
    return '$rule · $per · $min–$max';
  }

  @override
  String get deleteAddonTitle => 'Alisin ang dagdag?';

  @override
  String deleteAddonBody(String name) {
    return 'Alisin ang $name sa mga dagdag ng paninda na ito?';
  }

  @override
  String get errAddonSelf =>
      'Hindi puwedeng idagdag ang paninda sa sarili nito.';

  @override
  String get errAddonCycle => 'Magiging paikot-ikot ang mga dagdag.';

  @override
  String get errAddonDuplicate => 'Nakadagdag na ito.';

  @override
  String get errAddonBounds =>
      'Suriin ang dami: pinakamababa ≤ karaniwan ≤ pinakamarami, at ang laging kasama ay dapat hindi bababa sa 1.';

  @override
  String get errAddonInactive => 'Wala na ang paninda na iyon.';

  @override
  String get depositHeader => 'Deposito sa Bote';

  @override
  String get depositNone => 'Walang deposito sa bote.';

  @override
  String depositSummary(String label, String amount, int count) {
    return '$label: $amount bawat isa, $count bawat paninda';
  }

  @override
  String get depositFormTitle => 'Deposito sa Bote';

  @override
  String get setDeposit => 'Itakda ang deposito';

  @override
  String get removeDeposit => 'Alisin ang deposito';

  @override
  String get fieldContainerLabel => 'Lalagyan (hal. Bote)';

  @override
  String get fieldDepositAmount => 'Deposito bawat lalagyan';

  @override
  String get fieldContainersPerUnit => 'Lalagyan bawat paninda';

  @override
  String get depositNote =>
      'Ibinabalik ang deposito kapag ibinalik ang bote. Hindi ito kita sa benta.';

  @override
  String get errDeposit =>
      'Suriin ang pangalan ng lalagyan, halaga ng deposito at bilang ng lalagyan.';

  @override
  String get previewAction => 'Silipin ang presyo';

  @override
  String get previewTitle => 'Silip sa presyo';

  @override
  String get previewNote => 'Silip lamang. Walang naibebenta o nase-save.';

  @override
  String get previewSize => 'Laki';

  @override
  String get previewQty => 'Dami';

  @override
  String get previewReturned => 'May Dalang Bote';

  @override
  String previewDepositLine(int count, String amount) {
    return 'Deposito: $count × $amount';
  }

  @override
  String get previewTotal => 'Kabuuan';

  @override
  String get previewSales => 'Benta';

  @override
  String get previewDepositsHeld => 'Hawak na deposito';

  @override
  String get previewRequiredMissing => 'Kulang ang laging kasamang dagdag.';

  @override
  String get previewInvalid => 'Suriin ang dami.';

  @override
  String get moduleFavorites => 'Paborito';

  @override
  String get favoritesTitle => 'Paborito';

  @override
  String get favoritesEmpty =>
      'Wala pang paborito. Buksan ang detalye ng paninda at pindutin ang bituin.';

  @override
  String get addFavorite => 'Idagdag sa Paborito';

  @override
  String get removeFavorite => 'Alisin sa Paborito';

  @override
  String get moveUp => 'Itaas';

  @override
  String get moveDown => 'Ibaba';

  @override
  String get settingsFinancial => 'Bayad sa Cash In / Cash Out';

  @override
  String get financialTitle => 'Bayad sa Cash In / Cash Out';

  @override
  String get financialNote =>
      'Mga singil lamang. Hindi kumokonekta ang TindaKo sa GCash o anumang e-wallet at hindi humihingi ng PIN o OTP.';

  @override
  String get financialEmpty => 'Wala pang nakatakdang singil.';

  @override
  String get addFinancialService => 'Magdagdag ng singil';

  @override
  String get newFinancialTitle => 'Bagong singil';

  @override
  String get editFinancialTitle => 'Baguhin ang singil';

  @override
  String get cashIn => 'Cash In';

  @override
  String get cashOut => 'Cash Out';

  @override
  String get fieldProvider => 'Pangalan ng wallet';

  @override
  String get fieldDirection => 'Serbisyo';

  @override
  String get fieldCollection => 'Paano binabayaran ang singil';

  @override
  String get collectionAdded => 'Dagdag ang singil sa bayad';

  @override
  String get collectionDeducted => 'Ibinabawas ang singil sa ibibigay na pera';

  @override
  String get collectionSeparate => 'Hiwalay na binabayaran ang singil';

  @override
  String get fieldActive => 'Ginagamit';

  @override
  String get feeTiersHeader => 'Bayad sa Serbisyo';

  @override
  String get addTier => 'Magdagdag ng antas';

  @override
  String removeTier(int n) {
    return 'Alisin ang antas $n';
  }

  @override
  String tierHeading(int n) {
    return 'Antas $n';
  }

  @override
  String get fieldTierFrom => 'Mula sa halaga';

  @override
  String get fieldTierTo => 'Hanggang (blangko = walang hangganan)';

  @override
  String get feeFixed => 'Takdang singil';

  @override
  String get feePercent => 'Porsiyento';

  @override
  String get fieldFee => 'Singil';

  @override
  String get fieldPercent => 'Porsiyento (%)';

  @override
  String get fieldMinFee => 'Pinakamababang singil (opsyonal)';

  @override
  String get fieldMaxFee => 'Pinakamataas na singil (opsyonal)';

  @override
  String tierSummary(String from, String to, String fee) {
    return '$from – $to: $fee';
  }

  @override
  String get noLimit => 'walang hangganan';

  @override
  String get feePreviewHeader => 'Halimbawa';

  @override
  String get fieldPrincipal => 'Halaga';

  @override
  String get previewFee => 'Singil';

  @override
  String get previewCashDrawer => 'Kaha';

  @override
  String get previewWallet => 'Balanse sa wallet';

  @override
  String get previewFeeIncome => 'Kita sa singil';

  @override
  String get deleteFinancialTitle => 'Burahin ang singil?';

  @override
  String deleteFinancialBody(String name) {
    return 'Burahin ang $name? Hindi na ito maibabalik.';
  }

  @override
  String get errFeeProvider => 'Ilagay ang pangalan ng wallet.';

  @override
  String get errFeeCollection =>
      'Hindi angkop ang paraang ito ng pagbayad sa serbisyong ito.';

  @override
  String get errFeeNoTiers => 'Magdagdag ng kahit isang antas.';

  @override
  String get errFeeBounds => 'Suriin ang mula/hanggang ng bawat antas.';

  @override
  String get errFeeOverlap => 'Nagsasapawan ang mga antas.';

  @override
  String get errFeeGap => 'May puwang sa pagitan ng mga antas.';

  @override
  String get errFeeOpenTier =>
      'Ang huling antas lang ang puwedeng walang hangganan.';

  @override
  String get errFeeValue => 'Suriin ang mga singil.';

  @override
  String get errFeeUnavailable => 'Walang antas para sa halagang ito.';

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
    return 'Aalisin din ang $addons dagdag, $deposits deposito sa bote at $favorites paborito na gumagamit nito.';
  }

  @override
  String get homeScanBarcode => 'I-scan ang Barcode';

  @override
  String get homeScanHint => 'Alamin ang presyo o magdagdag ng paninda';

  @override
  String get scanLookingUp => 'Hinahanap…';

  @override
  String get scanLookupError =>
      'Hindi nahanap ang barcode ngayon. Paki-scan ulit.';

  @override
  String get scanResultPrice => 'Presyo';

  @override
  String get scanResultSize => 'Laki';

  @override
  String scanResultBarcode(String code) {
    return 'Barcode $code';
  }

  @override
  String get scanFullDetails => 'Buong detalye';

  @override
  String get scanDone => 'Tapos na';

  @override
  String get scanRegister => 'Irehistro bilang bagong paninda';

  @override
  String get scanLinkExisting => 'Iugnay sa dati nang paninda';

  @override
  String get scanAnotherProduct => 'I-scan ang Susunod na Paninda';

  @override
  String get scanRegistered => 'Na-save ang bagong paninda.';

  @override
  String get scanLinked => 'Naiugnay na ang barcode.';

  @override
  String get scanDeletedNoRegister =>
      'Nakareserba pa ang barcode na ito sa binurang paninda, kaya hindi na ito mairerehistro ulit.';

  @override
  String get linkTitle => 'Iugnay ang barcode';

  @override
  String linkHint(String code) {
    return 'Piliin ang laki na may barcode na $code.';
  }

  @override
  String get linkEmpty => 'Walang katugmang paninda.';

  @override
  String get linkNoBarcode => 'Wala pang barcode';

  @override
  String linkCurrentBarcode(String code) {
    return 'Barcode ngayon: $code';
  }

  @override
  String get linkConfirm => 'Iugnay';

  @override
  String linkConfirmBody(String code, String item) {
    return 'Gamitin ang barcode na $code para sa $item?';
  }

  @override
  String get settingsScanner => 'Scanner';

  @override
  String get scanSoundSetting => 'Mag-beep kapag nag-scan';

  @override
  String get scanVolumeSetting => 'Lakas ng beep';

  @override
  String scanVolumeValue(int percent) {
    return '$percent%';
  }

  @override
  String get scanVibrationSetting => 'Mag-vibrate kapag nag-scan';

  @override
  String get scanTestSound => 'Subukan ang beep';

  @override
  String get scanFeedbackNote =>
      'Isang beep: may nahanap na paninda. Dalawang beep: wala pa ang barcode sa listahan.';

  @override
  String get errHasStock =>
      'May stock pa ang paninda na ito. Bilangin o iwasto muna ito hanggang zero.';

  @override
  String get errStockLocked =>
      'May imbentaryo na ang paninda na ito, kaya hindi na mapapalitan ang uri, setting ng stock at base unit nito.';

  @override
  String get moduleInventory => 'Imbentaryo';

  @override
  String invPieces(int count, String n) {
    return '$n piraso';
  }

  @override
  String get invBasePiece => 'piraso';

  @override
  String get invStatusUninitialized => 'Hindi pa nabibilang';

  @override
  String get invStatusInStock => 'May stock';

  @override
  String get invStatusLow => 'Mababang Stock';

  @override
  String get invStatusOut => 'Ubos na';

  @override
  String get invKindProduct => 'Paninda';

  @override
  String get invKindFinished => 'Nirepack';

  @override
  String get invKindSupply => 'Gamit sa serbisyo';

  @override
  String get invKindContainer => 'Mga Bakanteng Bote';

  @override
  String get invDocOpening => 'Panimulang Stock';

  @override
  String get invDocReceipt => 'Dagdag Stock';

  @override
  String get invDocAdjustment => 'Pagwawasto ng Stock';

  @override
  String get invDocCount => 'Bilang ng Stock';

  @override
  String get invDocRepack => 'Paghahati at Pagbabalot';

  @override
  String get invDocExchange => 'Palit-bote';

  @override
  String get invDocCostCorrection => 'Pagwawasto ng Halaga';

  @override
  String get invDocReversal => 'Pagbawi';

  @override
  String get invReasonCount => 'Pagwawasto ayon sa bilang';

  @override
  String get invReasonDamage => 'Sira';

  @override
  String get invReasonExpiry => 'Lampas sa Petsa';

  @override
  String get invReasonLoss => 'Nawala';

  @override
  String get invReasonSupplierReturn => 'Ibinalik sa supplier';

  @override
  String get invReasonFound => 'Nakitang stock';

  @override
  String get invReasonOther => 'Iba pa (kailangan ng tala)';

  @override
  String get invReasonTitle => 'Dahilan';

  @override
  String get invAdds => 'Nagdadagdag ng stock';

  @override
  String get invRemoves => 'Nagbabawas ng stock';

  @override
  String get invEitherWay => 'Dagdag o bawas';

  @override
  String get invErrGeneric => 'Hindi nai-save. Walang nabago.';

  @override
  String get invErrNotFound => 'Wala na ang item na ito.';

  @override
  String get invErrStale =>
      'Nagbago ang stock habang bukas ito. Isara at buksan ulit.';

  @override
  String get invErrNotTracked =>
      'Hindi binibilang ang stock nito (serbisyo, singil o hindi binibilang).';

  @override
  String get invErrAlreadyMapped => 'Naka-set na ang sukat o ugnayang iyon.';

  @override
  String get invErrDimension => 'Hindi tugma ang mga yunit (hal. gramo at mL).';

  @override
  String get invErrAlreadyInitialized =>
      'May panimulang stock na. Gamitin ang Bilang ng Stock o Pagwawasto.';

  @override
  String get invErrNotInitialized => 'Itala muna ang panimulang stock.';

  @override
  String get invErrInsufficient =>
      'Kulang ang stock. Hindi puwedeng bumaba sa zero.';

  @override
  String get invErrQuantity => 'Maglagay ng tamang buong bilang.';

  @override
  String get invErrCost =>
      'Ilagay ang halaga, o piliin ang \"Hindi ko alam ang halaga\".';

  @override
  String get invErrTooLarge => 'Masyadong malaki ang bilang.';

  @override
  String get invErrMixedCost =>
      'May bahagi ng stock na walang alam na halaga. Itama muna ang halaga.';

  @override
  String get invErrNotConserved =>
      'Hindi tugma ang dami. Ilagay ang nasayang kung mayroon.';

  @override
  String get invErrConflict =>
      'Na-save na ito na iba ang detalye. Isara at subukan ulit.';

  @override
  String get invErrAlreadyReversed => 'Nabawi na ito.';

  @override
  String get invErrReversalUnsafe =>
      'May galaw na ng stock pagkatapos nito, kaya hindi na eksaktong mababawi. Gumamit ng pagwawasto.';

  @override
  String get invErrNotReversible => 'Hindi mababawi ang tala na ito.';

  @override
  String get invErrInactive => 'Hindi aktibo ang item na ito.';

  @override
  String get invErrContainer =>
      'Hindi para sa inuming iyon ang mga boteng iyon.';

  @override
  String get invErrNoteRequired => 'Maglagay ng tala.';

  @override
  String get invErrBatch => 'Sobrang dami ng linya (hanggang 200 lang).';

  @override
  String get invErrBlankLabel => 'Maglagay ng pangalan.';

  @override
  String get invErrDuplicateConsumption =>
      'Dalawang beses mababawas ang parehong stock (add-on na ito o ang item mismo).';

  @override
  String get invErrSameItem =>
      'Isang beses lang puwedeng ilagay ang bawat item dito.';

  @override
  String get invErrReason => 'Hindi tugma ang dahilan sa pagdagdag o pagbawas.';

  @override
  String get invErrHasHistory =>
      'May kasaysayan na ang stock na ito, kaya hindi na mapapalitan ang mga sukat.';

  @override
  String get invErrTextTooLong => 'Masyadong mahaba ang teksto.';

  @override
  String invAveragePer(String amount, String unit) {
    return 'Karaniwang puhunan $amount bawat $unit';
  }

  @override
  String get invCostUnknown => 'Hindi alam ang halaga';

  @override
  String get invConfirmPost => 'Oo, i-save';

  @override
  String get invQuantityLabel => 'Dami';

  @override
  String get invCostTitle => 'Puhunan';

  @override
  String get invCostTotal => 'Kabuuang halaga';

  @override
  String get invCostPerUnit => 'Halaga bawat isa';

  @override
  String invCostPerUnitOf(String unit) {
    return 'Halaga bawat $unit';
  }

  @override
  String get invCostUnknownOption => 'Hindi ko alam ang halaga';

  @override
  String get invCostUnknownHint =>
      'Ipapakitang kulang ang halaga ng imbentaryo hanggang maitama.';

  @override
  String get invCostFreeHint => 'I-type ang 0 kung libre lang talaga.';

  @override
  String get invPreviewTitle => 'Pagkatapos i-save';

  @override
  String invPreviewNow(String quantity) {
    return 'Ngayon: $quantity';
  }

  @override
  String invPreviewAfter(String quantity) {
    return 'Bagong stock: $quantity';
  }

  @override
  String get invPreviewAfterMissing =>
      'Ilagay ang dami at halaga para makita ang bagong stock.';

  @override
  String invPreviewValue(String before, String after) {
    return 'Halaga: $before → $after';
  }

  @override
  String invValueIncomplete(String amount) {
    return '$amount (kulang)';
  }

  @override
  String invValueTotal(String amount) {
    return 'Halaga ng stock $amount';
  }

  @override
  String invUnknownQty(String quantity) {
    return '$quantity na walang alam na halaga';
  }

  @override
  String get invNoteOptional => 'Tala (opsyonal)';

  @override
  String get invNoteRequired => 'Tala (kailangan)';

  @override
  String get invNewItem => 'Bagong stock';

  @override
  String get invEditItem => 'I-edit ang stock';

  @override
  String get invItemType => 'Ano ang bibilangin?';

  @override
  String get invSupplyHint => 'Papel, baso, plato na gamit sa serbisyo';

  @override
  String get invContainerHint =>
      'Ibinabalik na bote, hiwalay ang bilang sa inumin';

  @override
  String get invNoCandidates =>
      'Walang nakitang paninda na binibilang ang stock.';

  @override
  String get invChange => 'Palitan';

  @override
  String get invPickSizes => 'Piliin ang mga sukat';

  @override
  String get invSizeHasStock => 'May naka-set nang stock';

  @override
  String invSizeUses(String quantity) {
    return 'Bawat isa ay $quantity';
  }

  @override
  String get invShared => 'Iisang stock para sa mga sukat na ito';

  @override
  String get invSharedOn =>
      'Kinukuha sa iisang bulk na stock (hal. mantika 250 mL at 500 mL mula sa 5 L).';

  @override
  String get invSharedOff => 'Hiwalay ang bilang ng bawat sukat.';

  @override
  String get invFinished => 'Nirepack sa tindahan';

  @override
  String get invFinishedHint =>
      'Mga pakete na gawa mula sa bulk gamit ang Paghahati at Pagbabalot.';

  @override
  String get invCountPieces => 'Bilangin bilang piraso';

  @override
  String get invMeasuredIn => 'Binibilang sa';

  @override
  String get invItemName => 'Pangalan';

  @override
  String get invPoolLabelOptional =>
      'Dagdag na pangalan (opsyonal, hal. \"bulk\")';

  @override
  String get invThreshold => 'Antas ng mababang stock';

  @override
  String get invThresholdHint =>
      'Ipapakitang Mababang Stock kapag ganito o mas mababa. 0 para patayin ang babala.';

  @override
  String get invThresholdOff => 'Walang babala sa mababang stock';

  @override
  String invThresholdValue(String quantity) {
    return 'Mababa kapag $quantity';
  }

  @override
  String get invActive => 'Aktibo';

  @override
  String get invInactive => 'Hindi aktibo';

  @override
  String get invOpeningTitle => 'Panimulang Stock';

  @override
  String get invOpeningHint =>
      'Bilangin ang nasa istante ngayon. Ilagay ang 0 kung wala.';

  @override
  String invOpeningConfirm(String item, String quantity) {
    return 'Itala ang $quantity bilang panimulang stock ng $item? Isang beses lang ito.';
  }

  @override
  String get invSaveOpening => 'I-save ang panimulang stock';

  @override
  String get invCountedNow => 'Bilang ngayon';

  @override
  String get invCountTitle => 'Bilang ng Stock';

  @override
  String get invCountMatches => 'Tugma sa tala';

  @override
  String invCountDifference(String quantity) {
    return 'Diperensya: $quantity';
  }

  @override
  String invCountConfirm(String counted, String difference) {
    return 'Nabilang: $counted. Pagbabago: $difference. I-save?';
  }

  @override
  String get invSurplusCostHint =>
      'Mas marami kaysa sa tala. Magkano ang puhunan ng sobra?';

  @override
  String get invSaveCount => 'I-save ang bilang';

  @override
  String get invAdjustTitle => 'Pagwawasto ng Stock';

  @override
  String invAdjustConfirm(String reason, String quantity, String item) {
    return '$reason: $quantity ng $item. I-save?';
  }

  @override
  String get invQuantityToAdd => 'Dami na idadagdag';

  @override
  String get invQuantityToRemove => 'Dami na ibabawas';

  @override
  String get invSaveAdjustment => 'I-save ang pagwawasto';

  @override
  String get invStockInTitle => 'Dagdag Stock';

  @override
  String get invStockInScan => 'Dagdag Stock sa Pag-scan';

  @override
  String get invAddItem => 'Hanapin ang item';

  @override
  String get invNoLines => 'I-scan o hanapin ang mga dumating na paninda.';

  @override
  String get invRemoveLine => 'Alisin ang linya';

  @override
  String get invStartAtZero => 'Walang laman ang istante bago nito';

  @override
  String get invStartAtZeroHint =>
      'Wala pang panimulang stock. Lagyan ng tsek kung wala talaga; kung mayroon, bilangin muna.';

  @override
  String get invNeedsOpening =>
      'May item na wala pang panimulang stock. Bilangin muna, o kumpirmahing walang laman ang istante.';

  @override
  String get invSupplierReference => 'Supplier / numero ng resibo (opsyonal)';

  @override
  String get invAddLineFirst => 'Magdagdag ng kahit isang item.';

  @override
  String invLineError(String item, String error) {
    return '$item: $error';
  }

  @override
  String invKnownCostTotal(String amount) {
    return 'Kabuuang puhunan: $amount';
  }

  @override
  String get invSomeCostUnknown => 'May mga halagang hindi alam.';

  @override
  String get invSaveStockIn => 'I-save ang dagdag stock';

  @override
  String get invDiscardTitle => 'Itapon ang listahang ito?';

  @override
  String get invDiscardBody => 'Hindi mase-save ang mga inilagay mo.';

  @override
  String get invDiscard => 'Itapon';

  @override
  String get invKeepEditing => 'Ituloy';

  @override
  String get invScanNoPool => 'Wala pang naka-set na stock ang sukat na ito.';

  @override
  String get invScanDeleted =>
      'Para sa binurang paninda ang barcode na ito. Hindi ito madadagdagan ng stock.';

  @override
  String get invScanUnknownUseScanner =>
      'Hindi kilala ang barcode. Gamitin ang \"Dagdag Stock sa Pag-scan\" para i-register muna.';

  @override
  String invScanUnknown(String code) {
    return 'Hindi kilalang barcode $code';
  }

  @override
  String get invScanNotTracked =>
      'Hindi binibilang ang stock nito (serbisyo, singil o hindi binibilang). Walang idadagdag.';

  @override
  String get invSetUpStock => 'I-set ang stock';

  @override
  String invScanConfirm(String quantity, String item) {
    return 'Idagdag ang $quantity sa $item?';
  }

  @override
  String invScanSaved(String quantity) {
    return 'Nai-save: $quantity';
  }

  @override
  String get invPickItem => 'Pumili ng item';

  @override
  String get invPickSize => 'Pumili ng sukat ng paninda';

  @override
  String get invEmpty =>
      'Wala pang stock. Pindutin ang \"Bagong stock\" para magsimula.';

  @override
  String get invEmptySearch => 'Walang tugma.';

  @override
  String invItemActions(String item) {
    return 'Mga aksyon para sa $item';
  }

  @override
  String invHomeAttention(int count) {
    return '$count mababa o ubos';
  }

  @override
  String get invRepackTitle => 'Paghahati at Pagbabalot';

  @override
  String get invRepackSourceQty => 'Dami na kukunin sa bulk';

  @override
  String get invRepackOutputs => 'Mga nagawang pakete';

  @override
  String get invRepackAddOutput => 'Magdagdag ng uri ng pakete';

  @override
  String get invRepackMade => 'Dami ng nagawa';

  @override
  String get invRepackPerPiece => 'Dami ng bulk sa bawat piraso';

  @override
  String get invRepackWasteLabel => 'Nasayang (natapon o nawala)';

  @override
  String get invRepackWasteHint =>
      'Inaalis ang halaga nito sa imbentaryo, hindi idinadagdag sa pakete.';

  @override
  String get invRepackPackagingNone => 'Walang binibilang na pambalot';

  @override
  String get invRepackPackagingHint =>
      'Bote o supot mula sa Gamit; kasama ang halaga nila sa pakete.';

  @override
  String get invRepackPackagingQty => 'Nagamit na pambalot';

  @override
  String invRepackNotConserved(String used, String accounted) {
    return 'Ginamit ang $used, pero ang pakete at nasayang ay $accounted.';
  }

  @override
  String get invRepackIncomplete => 'Punan muna ang mga dami.';

  @override
  String invRepackUses(String quantity, String item) {
    return 'Gagamitin ang $quantity ng $item';
  }

  @override
  String invRepackWaste(String quantity) {
    return 'Nasayang: $quantity';
  }

  @override
  String invRepackWasteValue(String amount) {
    return 'Halagang inalis bilang nasayang: $amount';
  }

  @override
  String get invSaveRepack => 'I-save ang paghahati';

  @override
  String get invExchangeTitle => 'Palit-bote sa supplier';

  @override
  String get invExchangePickDrink => 'Piliin ang dumating na inumin.';

  @override
  String get invExchangeNoDrinks =>
      'Wala pang inuming gumagamit ng boteng ito. I-ugnay muna.';

  @override
  String get invExchangeFull => 'Dumating na puno';

  @override
  String get invExchangeEmpties => 'Ibinalik na bakanteng bote';

  @override
  String invExchangeConfirm(String quantity, String item, String empties) {
    return 'Tanggapin ang $quantity ng $item at ibalik ang $empties na bakante?';
  }

  @override
  String get invSaveExchange => 'I-save ang palit-bote';

  @override
  String get invCostCorrectionTitle => 'Pagwawasto ng Halaga';

  @override
  String get invCostCorrectionHint =>
      'Halaga lang ang binabago, hindi ang dami. Mananatili sa kasaysayan ang mga lumang tala.';

  @override
  String invCostResolveQty(String quantity) {
    return 'Dami na bibigyan ng halaga (hanggang $quantity)';
  }

  @override
  String get invCostNewTotal => 'Tamang kabuuang halaga';

  @override
  String invCostCurrentTotal(String amount) {
    return 'Ngayon $amount';
  }

  @override
  String invCostCorrectionConfirm(String before, String after) {
    return 'Palitan ang halaga ng stock mula $before papuntang $after?';
  }

  @override
  String get invSaveCorrection => 'I-save ang pagwawasto';

  @override
  String get invLinksAction => 'Mga kaugnay na paninda';

  @override
  String get invContainerLinksTitle => 'Mga inumin sa boteng ito';

  @override
  String get invContainerLinksHint =>
      'Ang punong bote ay bilang sa stock ng inumin; ito ang mga bakante.';

  @override
  String get invSupplyLinksTitle => 'Ginagamit ng';

  @override
  String get invSupplyLinksHint =>
      'Preview lang muna. Mababawas ang gamit kapag may Magbenta na.';

  @override
  String get invNoLinks => 'Wala pang kaugnay.';

  @override
  String get invAddLink => 'Iugnay sa paninda';

  @override
  String invUsesPerUnit(String quantity) {
    return 'Gumagamit ng $quantity bawat isa';
  }

  @override
  String invSupplyPerUnitTitle(String item) {
    return 'Gaano karami ang nagagamit ng isang $item?';
  }

  @override
  String get invUnlinkTitle => 'Alisin ang ugnayan?';

  @override
  String invUnlinkBody(String item) {
    return 'Hindi na kaugnay ang $item.';
  }

  @override
  String get invUnlink => 'Alisin ang ugnayan';

  @override
  String get invRecentMovements => 'Pinakahuling galaw';

  @override
  String get invNoMovements => 'Wala pang galaw.';

  @override
  String invMovementQty(String change, String after) {
    return '$change → $after';
  }

  @override
  String invMovementValue(String amount) {
    return 'Halaga $amount';
  }

  @override
  String get invReversedTag => 'nabawi';

  @override
  String get invHistoryTitle => 'Galaw ng Stock';

  @override
  String get invMovementActions => 'Mga aksyon sa galaw';

  @override
  String get invReverseTitle => 'Bawiin ang talang ito?';

  @override
  String invReverseBody(String entry) {
    return 'May bagong tala na eksaktong babawi sa $entry na ito. Mananatili sa kasaysayan ang orihinal.';
  }

  @override
  String get invReverse => 'Bawiin';

  @override
  String get invReversed => 'Nabawi na.';

  @override
  String get invShowMore => 'Ipakita pa';

  @override
  String get invValuationTitle => 'Halaga ng Imbentaryo';

  @override
  String get invValuationIncomplete =>
      'Kulang: may stock na walang alam na halaga o hindi pa nabibilang.';

  @override
  String invValuationPools(int count) {
    return '$count stock';
  }

  @override
  String invValuationUnknownPools(int count) {
    return '$count na may hindi alam na halaga';
  }

  @override
  String invValuationUncounted(int count) {
    return '$count na hindi pa nabibilang';
  }

  @override
  String get invValuationNote =>
      'Puhunan ng stock na nasa tindahan. Hindi kasama ang serbisyo, singil at deposito ng bote. Hindi ito tubo.';

  @override
  String get scanTestFoundSound => 'Subukan ang Tunog ng Nakita';

  @override
  String get scanTestUnknownSound => 'Subukan ang Tunog ng Hindi Kilala';

  @override
  String get errAddonDoubleStock =>
      'Pareho ang stock ng add-on na ito at ng gamit na naka-ugnay na sa item, kaya dalawang beses itong mababawas sa isang benta. Alisin muna ang ugnayan ng gamit.';

  @override
  String get invDocSale => 'Benta';

  @override
  String get invDocDepositRefund => 'Isinauling deposito ng bote';

  @override
  String get invErrOwnedBySales =>
      'Galing ito sa benta o sa pagsauli ng deposito. Bawiin ito sa Mga Benta para kasama ang pera at deposito.';

  @override
  String get posScan => 'I-scan ang paninda';

  @override
  String get posSearch => 'Hanapin ang paninda';

  @override
  String get posCartEmpty =>
      'Walang laman ang cart. Mag-scan o maghanap ng paninda.';

  @override
  String get posTotal => 'Kabuuan';

  @override
  String get posCheckout => 'Bayaran';

  @override
  String get posClearCart => 'Burahin ang cart';

  @override
  String get posClearConfirm =>
      'Alisin lahat sa cart? Walang maibebenta at hindi magbabago ang stock.';

  @override
  String posItemCount(int count) {
    return '$count piraso';
  }

  @override
  String get posEditLine => 'Baguhin';

  @override
  String get posRemoveLine => 'Alisin';

  @override
  String get posMoreActions => 'Iba pang aksyon';

  @override
  String get posIncrease => 'Dagdagan ng isa';

  @override
  String get posDecrease => 'Bawasan ng isa';

  @override
  String posPriceChanged(String before, String now) {
    return 'Nagbago ang presyo: dati $before, ngayon $now';
  }

  @override
  String get posAcceptPrices => 'Gamitin ang bagong presyo';

  @override
  String posDepositLine(int count, String rate) {
    return 'Deposito: $count × $rate (maibabalik)';
  }

  @override
  String posEmptiesLine(int count) {
    return 'Ibinalik na bote: $count';
  }

  @override
  String posAdded(String name) {
    return 'Naidagdag: $name';
  }

  @override
  String get posAddOneMore => '+1 pa';

  @override
  String get posGoToCart => 'Tapos – tingnan ang cart';

  @override
  String get posAddToCart => 'Idagdag sa cart';

  @override
  String get posQuantity => 'Ilan';

  @override
  String get posEmptiesReturned => 'Ilang bote ang ibinalik?';

  @override
  String posDepositHint(String rate) {
    return 'Deposito $rate bawat boteng hindi naibalik. Maibabalik pa.';
  }

  @override
  String posServiceQuantity(String unit) {
    return 'Ilan ($unit)';
  }

  @override
  String get posMinutes => 'Ilang minuto';

  @override
  String get posManualAmount => 'Halaga (₱)';

  @override
  String posManualRange(String min, String max) {
    return 'Mula $min hanggang $max';
  }

  @override
  String get posAddons => 'Mga dagdag';

  @override
  String get posRequired => 'Kailangan';

  @override
  String posLineTotal(String amount) {
    return 'Kabuuan ng linya: $amount';
  }

  @override
  String posStockLeft(int count) {
    return '$count na lang';
  }

  @override
  String get posNoStockSetup => 'Wala pang stock';

  @override
  String get posScanDeleted =>
      'Binura na ang paninda na ito. Hindi ito maibebenta.';

  @override
  String posScanUnknown(String code) {
    return 'Hindi pa naka-rehistro: $code. I-rehistro o i-link sa paninda, saka idagdag.';
  }

  @override
  String get posChooseFirst => 'Pumili muna, saka idagdag.';

  @override
  String get posNoResults => 'Walang tugmang paninda';

  @override
  String get payTitle => 'Bayad';

  @override
  String get payCash => 'Cash';

  @override
  String get payGcash => 'GCash';

  @override
  String get payCashReceived => 'Tinanggap na pera';

  @override
  String get payChange => 'Sukli';

  @override
  String get payExact => 'Eksakto';

  @override
  String payGcashConfirm(String amount) {
    return 'Tiningnan ko sa GCash app: natanggap ang $amount';
  }

  @override
  String get payGcashNote =>
      'Hindi kumokonekta ang TindaKo sa GCash. Tingnan muna ang bayad sa inyong telepono.';

  @override
  String get payReference => 'GCash reference (hindi kailangan)';

  @override
  String get payZeroConfirm => '₱0.00 ang kabuuan. Itala bilang libreng benta';

  @override
  String get payComplete => 'Tapusin ang benta';

  @override
  String payShort(String amount) {
    return 'Kulang pa ng $amount';
  }

  @override
  String payDepositIncluded(String amount) {
    return 'Kasama ang deposito $amount (maibabalik)';
  }

  @override
  String get saleDoneTitle => 'Tapos ang benta';

  @override
  String saleReceipt(String number) {
    return 'Resibo $number';
  }

  @override
  String saleGiveChange(String amount) {
    return 'Ibigay ang sukli: $amount';
  }

  @override
  String get saleNotOfficial =>
      'Buod lamang ng tindahan – hindi opisyal na resibo o BIR invoice.';

  @override
  String get saleNew => 'Bagong benta';

  @override
  String get salesSearch => 'Hanapin ang resibo o paninda';

  @override
  String get salesToday => 'Ngayon';

  @override
  String get salesAllDates => 'Lahat ng araw';

  @override
  String get salesAll => 'Lahat';

  @override
  String get salesEmpty => 'Wala pang benta';

  @override
  String get salesViewDetails => 'Tingnan ang detalye';

  @override
  String get salesRefundDeposit => 'Isauli ang deposito';

  @override
  String get salesReverse => 'Bawiin ang benta';

  @override
  String get salesReversed => 'Binawi';

  @override
  String get salesDailyTitle => 'Kabuuan ngayong araw';

  @override
  String salesCount(int count) {
    return '$count benta';
  }

  @override
  String get salesGross => 'Benta';

  @override
  String get salesReversals => 'Binawi';

  @override
  String get salesNet => 'Netong benta';

  @override
  String get salesCashNet => 'Cash (neto)';

  @override
  String get salesGcashNet => 'GCash (neto)';

  @override
  String get salesDepositsHeld => 'Hawak na deposito (maibabalik)';

  @override
  String get salesKnownCost => 'Alam na puhunan';

  @override
  String get salesCostIncomplete => 'May hindi alam na puhunan';

  @override
  String salesReference(String reference) {
    return 'Ref: $reference';
  }

  @override
  String salesReversalReason(String reason) {
    return 'Binawi: $reason';
  }

  @override
  String salesRefundRow(int count, String amount) {
    return '$count bote ang naisauli: $amount';
  }

  @override
  String get salesUndoRefund => 'Bawiin ang pagsauli';

  @override
  String get refundBottles => 'Ilang bote ang ibinalik ngayon';

  @override
  String refundRemaining(int count) {
    return '$count bote pa ang maisasauli';
  }

  @override
  String refundAmount(String amount) {
    return 'Ibalik: $amount';
  }

  @override
  String get refundBottlesReceived => 'Nasa akin na ang mga bote';

  @override
  String get refundMoneyGiven => 'Naibalik ko na ang pera';

  @override
  String get refundConfirm => 'Itala ang pagsauli';

  @override
  String get refundMethod => 'Ibinalik gamit ang';

  @override
  String get reverseReason => 'Dahilan';

  @override
  String get reverseGoods => 'Naibalik na ang paninda (at bote)';

  @override
  String get reverseMoney => 'Naibalik na ang pera';

  @override
  String get reverseWarning =>
      'Babawiin ang buong benta: babalik ang stock, pera at deposito.';

  @override
  String homeTodaySales(String amount) {
    return 'Ngayon: $amount';
  }

  @override
  String get saleErrEmptyCart => 'Walang laman ang cart.';

  @override
  String get saleErrTooManyLines =>
      'Puno na ang cart. Tapusin muna ang bentang ito.';

  @override
  String saleErrUnavailable(String name) {
    return 'Hindi na maibebenta ang $name.';
  }

  @override
  String get saleErrInvalidQuantity => 'Tingnan ang dami.';

  @override
  String saleErrServiceInput(String name) {
    return 'Ilagay kung ilan o magkano ang $name.';
  }

  @override
  String saleErrManualRange(String name) {
    return 'Wala sa pinapayagang halaga ang $name.';
  }

  @override
  String saleErrAddon(String name) {
    return 'Tingnan ang mga dagdag ng $name.';
  }

  @override
  String saleErrDuplicate(String name) {
    return 'Dalawang beses kukunin ang stock ng $name. Ayusin ang dagdag o supply nito sa Paninda.';
  }

  @override
  String saleErrAmbiguousSupply(String name) {
    return 'May oras at supply ang $name; hindi makukuwenta ang supply. Alisin ang supply link nito.';
  }

  @override
  String saleErrStockSetup(String name) {
    return 'I-set up muna ang stock ng $name sa Imbentaryo.';
  }

  @override
  String saleErrInsufficient(String name) {
    return 'Kulang ang stock: $name.';
  }

  @override
  String saleErrDepositSetup(String name) {
    return 'May deposito ang $name pero walang stock ng bote. I-link ito sa Imbentaryo.';
  }

  @override
  String get saleErrExcessEmpties => 'Mas marami ang bote kaysa binili.';

  @override
  String get saleErrQuoteChanged =>
      'Nagbago ang presyo o stock. Tingnan muli ang cart.';

  @override
  String get saleErrTooLarge => 'Masyadong malaki ang halaga.';

  @override
  String get saleErrPaymentShort => 'Kulang ang tinanggap na pera.';

  @override
  String get saleErrGcash => 'Kumpirmahin na natanggap ang bayad sa GCash.';

  @override
  String get saleErrZero => 'Kumpirmahin ang libreng benta.';

  @override
  String get saleErrConflict =>
      'Naitala na ang bentang ito. Magsimula ng bagong benta.';

  @override
  String get saleErrNotFound => 'Hindi makita.';

  @override
  String get saleErrAlreadyReversed => 'Nabawi na.';

  @override
  String get saleErrReversalUnsafe =>
      'Gumalaw ang stock matapos ang benta, kaya hindi na ito mababawi nang eksakto. Gamitin ang Ibalik ang Binili.';

  @override
  String get saleErrHasRefunds =>
      'Bawiin muna ang mga pagsauli ng deposito sa bentang ito.';

  @override
  String get saleErrNothingToRefund => 'Walang depositong maisasauli rito.';

  @override
  String get saleErrRefundExceeds => 'Mas marami kaysa maisasauling bote.';

  @override
  String get saleErrConfirm => 'Lagyan muna ng tsek ang dalawang kumpirmasyon.';

  @override
  String get saleErrReason => 'Ilagay ang dahilan.';

  @override
  String get saleErrTooLong => 'Masyadong mahaba ang teksto.';

  @override
  String get saleErrGeneric => 'Hindi na-save. Walang naitala; subukan muli.';

  @override
  String get salesPickDate => 'Pumili ng petsa';

  @override
  String get posSearchInstead => 'Hanapin na lang ang paninda';

  @override
  String get fieldProductCode => 'Code ng Paninda';

  @override
  String get invDocSaleReturn => 'Ibinalik na benta';

  @override
  String get saleErrAlreadyReturned => 'Naibalik na ang bentang ito.';

  @override
  String saleErrDisposition(String name) {
    return 'Piliin kung maibabalik sa stock ang $name o hindi.';
  }

  @override
  String saleErrCannotRestock(String name) {
    return 'Ang $name ay gamit na naubos na. Hindi na ito maibabalik sa stock.';
  }

  @override
  String get saleErrReturnUnsupported =>
      'Kulang ang bakanteng bote sa stock na ibabalik sa customer. Bilangin muna ang bote, o itanong sa may-ari.';

  @override
  String get saleErrOpeningExists =>
      'Nailagay na ang panimulang deposito. Gumamit na lang ng pagtatama.';

  @override
  String get saleErrLiabilityNegative =>
      'Magiging kulang sa zero ang boteng may utang na deposito.';

  @override
  String get posScanSameHint =>
      'Kaparehong paninda ulit? Ilayo muna sandali ang barcode, o pindutin ang +1 pa.';

  @override
  String get invSetupTitle => 'I-set ang Stock';

  @override
  String get invSetupAction => 'I-set ang Stock';

  @override
  String get invSetupEmpty =>
      'Handa nang ibenta ang lahat ng binibilang na paninda.';

  @override
  String get invSetupNoPool =>
      'Wala pang stock: piliin kung sariling stock o pinaghahatian';

  @override
  String get invSetupNotCounted =>
      'Hindi pa nabibilang: ilagay ang panimulang stock';

  @override
  String get invSetupInactive => 'Naka-off ang stock';

  @override
  String get invSetupZero => 'Ubos na: mag-stock in pagdating';

  @override
  String get invSetupTurnOn => 'I-on muli ang stock';

  @override
  String get returnTitle => 'Ibalik ang Binili';

  @override
  String get returnReason => 'Dahilan ng Pagbabalik';

  @override
  String get returnRestock => 'Maibabalik sa Stock';

  @override
  String get returnNotRecoverable => 'Hindi na Maibabalik sa Stock';

  @override
  String get returnMoneyGiven => 'Naibalik ang Pera sa customer';

  @override
  String get returnGoodsHandled =>
      'Natanggap na ang paninda (o tiyak na hindi na magagamit)';

  @override
  String get returnDepositsReviewed =>
      'Nasuri ko ang mga bote at deposito sa itaas';

  @override
  String get returnTryReverse =>
      'Nagkamali ba ng pasok ang bentang ito? Bawiin na lang ito nang eksakto.';

  @override
  String returnMoneyBack(String amount, String method) {
    return 'Ibalik ang $amount sa $method.';
  }

  @override
  String returnEmptiesBack(int count, String name) {
    return 'Ibalik ang $count na basyong $name na iniwan ng customer.';
  }

  @override
  String returnDepositIncluded(String amount) {
    return 'Kasama at kanselado na ang deposito ng bote na $amount.';
  }

  @override
  String get returnBlockedRefunds =>
      'Bawiin muna ang mga naibalik na deposito ng bentang ito.';

  @override
  String returnBlockedEmpties(String name) {
    return 'Kulang ang basyong $name sa stock para ibalik.';
  }

  @override
  String returnDetail(String amount, String method, String reason) {
    return 'Ibinalik: $amount sa $method · $reason';
  }

  @override
  String returnCostLine(String recovered, String lost) {
    return 'Puhunang naibalik sa stock $recovered · nawala $lost';
  }

  @override
  String get salesReturned => 'Ibinalik';

  @override
  String get salesReturns => 'Mga ibinalik';

  @override
  String get openingTitle => 'Panimulang Deposito';

  @override
  String get openingEmpty => 'Wala pang panimulang deposito ng bote.';

  @override
  String get openingHint =>
      'Mga depositong ibinayad ng customer bago ang TindaKo. Hindi benta: walang pera o stock na gagalaw.';

  @override
  String get openingContainer => 'Basyo';

  @override
  String get openingRate => 'Deposito bawat bote';

  @override
  String get openingCount => 'Bilang ng bote';

  @override
  String get openingReference => 'Tala o customer (opsyonal)';

  @override
  String get openingAddRow => 'Magdagdag ng ibang halaga';

  @override
  String get openingRemoveRow => 'Alisin';

  @override
  String openingTotal(String amount) {
    return 'Kabuuang utang: $amount';
  }

  @override
  String get openingConfirm =>
      'Tama ang bilang. Isang beses lang ito ilalagay.';

  @override
  String get openingSave => 'I-save ang Panimulang Deposito';

  @override
  String get openingErrRows =>
      'Kumpletuhin ang bawat hanay: basyo, deposito at bilang.';

  @override
  String get openingNoContainers => 'Magdagdag muna ng basyo sa Imbentaryo.';

  @override
  String openingOutstanding(int count, String amount) {
    return 'Natitirang Deposito: $count · $amount';
  }

  @override
  String get openingAdjust => 'Itama ang bilang';

  @override
  String get openingLess => 'Bawasan';

  @override
  String get openingMore => 'Dagdagan';

  @override
  String get openingRefundCount => 'Boteng ibinalik';

  @override
  String openingRefundAmount(String amount) {
    return 'Ibalik ang $amount';
  }

  @override
  String get openingMoneyGiven => 'Naibigay na ang pera sa customer';

  @override
  String get openingUndoBottles => 'Naibalik ang mga bote sa customer';

  @override
  String get reviewTitle => 'Suriin ang mga Benta';

  @override
  String get reviewSales => 'Benta';

  @override
  String reviewReversals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count binawing benta',
      one: '1 binawing benta',
    );
    return '$_temp0';
  }

  @override
  String reviewReturns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ibinalik',
      one: '1 ibinalik',
    );
    return '$_temp0';
  }

  @override
  String get reviewMoney => 'Pera';

  @override
  String get reviewOpeningRefunds => 'Ibinalik na panimulang deposito';

  @override
  String get reviewCashMovement =>
      'Netong galaw ng cash (hindi bilang ng kahon)';

  @override
  String get reviewDeposits => 'Deposito ng bote';

  @override
  String get reviewDepositsIn => 'Nakolektang deposito';

  @override
  String reviewOpeningRefundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ibinalik na panimula',
      one: '1 ibinalik na panimula',
    );
    return '$_temp0';
  }

  @override
  String get reviewSaleDepositsOwed => 'Utang pa (mula sa benta)';

  @override
  String get reviewOpeningOwed => 'Utang pa (panimula)';

  @override
  String get reviewReturnCost => 'Puhunan ng mga ibinalik';

  @override
  String get reviewCostIncomplete => 'May puhunang hindi alam.';

  @override
  String get reviewChecking => 'Sinusuri ang mga tala…';

  @override
  String get reviewNoIssues => 'Walang nakitang problema sa mga tala.';

  @override
  String reviewIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tala ang kailangang suriin',
      one: '1 tala ang kailangang suriin',
    );
    return '$_temp0';
  }

  @override
  String get palistaTitle => 'Palista';

  @override
  String palistaTileSubtitle(String amount, int count) {
    return '$amount utang · $count suki';
  }

  @override
  String get custSearch => 'Hanapin ang pangalan, palayaw o telepono';

  @override
  String get custFilterOwing => 'May Utang';

  @override
  String get custFilterPaid => 'Bayad Na';

  @override
  String get custFilterAll => 'Lahat';

  @override
  String get custFilterArchived => 'Naka-archive';

  @override
  String get custAdd => 'Bagong Suki';

  @override
  String get custEmpty => 'Wala pang suki rito';

  @override
  String custOwes(String amount) {
    return 'May utang na $amount';
  }

  @override
  String get custPaidUp => 'Bayad na';

  @override
  String get custOverdue => 'Lampas na sa takdang petsa';

  @override
  String get custOverLimit => 'Lampas sa limitasyon';

  @override
  String get custActionView => 'Tingnan';

  @override
  String get custActionRepay => 'Magbayad ng Utang';

  @override
  String get custActionEdit => 'I-edit';

  @override
  String get custActionArchive => 'I-archive';

  @override
  String get custActionReactivate => 'Ibalik sa listahan';

  @override
  String get custMoreActions => 'Iba pang gagawin';

  @override
  String get custFormTitleNew => 'Bagong Suki';

  @override
  String get custFormTitleEdit => 'I-edit ang Suki';

  @override
  String get custName => 'Pangalan';

  @override
  String get custAlias => 'Palayaw (opsyonal)';

  @override
  String get custPhone => 'Telepono (opsyonal)';

  @override
  String get custNotes => 'Pribadong tala (opsyonal)';

  @override
  String get custLimit => 'Limitasyon sa Utang (opsyonal)';

  @override
  String get custLimitHelp =>
      'Blangko = walang limitasyon. ₱0 = bawal na ang bagong utang.';

  @override
  String get custTerm => 'Karaniwang palugit';

  @override
  String get custTermNone => 'Walang takdang petsa';

  @override
  String custTermDays(int days) {
    return '$days araw';
  }

  @override
  String get custDuplicate =>
      'May suki nang ganitong pangalan. Lagyan ng palayaw para hindi mapagkamalan.';

  @override
  String get custSave => 'I-save';

  @override
  String get custOwnerNote =>
      'Hindi kandado ang owner mode: kahit sino na may hawak ng telepono ay puwedeng magbukas nito (darating ang PIN).';

  @override
  String custArchiveConfirm(String name) {
    return 'I-archive si $name? Mananatili ang kasaysayan at puwede siyang ibalik.';
  }

  @override
  String get custBalance => 'Natitirang Utang';

  @override
  String custLimitShown(String amount) {
    return 'Limitasyon sa Utang: $amount';
  }

  @override
  String get custNoLimit => 'Walang limitasyon sa utang';

  @override
  String custTermShown(int days) {
    return 'Karaniwang palugit: $days araw';
  }

  @override
  String get custOpenItems => 'Hindi pa bayad';

  @override
  String get custHistory => 'Kasaysayan';

  @override
  String get custPeriodAll => 'Lahat';

  @override
  String get custPeriod30 => 'Huling 30 araw';

  @override
  String custBalanceBefore(String amount) {
    return 'Utang bago nito: $amount';
  }

  @override
  String custRunning(String amount) {
    return 'Utang $amount';
  }

  @override
  String custDue(String date) {
    return 'Takdang Petsa: $date';
  }

  @override
  String custOriginalDate(String date) {
    return 'Mula sa lumang palista, $date';
  }

  @override
  String get custTotalCredit => 'Binili nang utang';

  @override
  String get custTotalOpening => 'Panimulang Utang';

  @override
  String get custTotalRepaid => 'Mga bayad';

  @override
  String get custTotalRefunded => 'Ibinalik na pera';

  @override
  String get custTotalCorrections => 'Mga pagtatama';

  @override
  String get custTotalCancelled => 'Kinansela dahil sa pagbalik';

  @override
  String evtSaleCredit(String receipt) {
    return 'Utang sa resibo #$receipt';
  }

  @override
  String get evtOpening => 'Panimulang Utang';

  @override
  String get evtCorrectionUp => 'Pagtatama (dagdag)';

  @override
  String get evtCorrectionDown => 'Pagtatama (bawas)';

  @override
  String get evtCorrectionUndo => 'Binawi ang pagtatama';

  @override
  String evtRepayment(String method) {
    return 'Bayad ($method)';
  }

  @override
  String get evtRepaymentUndo => 'Binawi ang bayad';

  @override
  String evtSaleCancel(String receipt) {
    return 'Kinansela ang resibo #$receipt';
  }

  @override
  String get evtUndone => 'Binawi na';

  @override
  String get evtUndoRepayment => 'Bawiin ang bayad na ito';

  @override
  String get evtUndoCorrection => 'Bawiin ang pagtatamang ito';

  @override
  String oblSale(String receipt) {
    return 'Resibo #$receipt';
  }

  @override
  String get oblCorrection => 'Pagtatama';

  @override
  String oblRemaining(String left, String total) {
    return '$left sa $total ang natitira';
  }

  @override
  String get repayTitle => 'Magbayad ng Utang';

  @override
  String get repayAmount => 'Halagang ibabayad sa utang';

  @override
  String get repayFull => 'Buong utang';

  @override
  String get repayCashReceived => 'Perang tinanggap';

  @override
  String repayChange(String amount) {
    return 'Sukli: $amount';
  }

  @override
  String get repayPreview => 'Babayaran (pinakaluma muna)';

  @override
  String repayAfter(String amount) {
    return 'Matitirang utang: $amount';
  }

  @override
  String get repayConfirm => 'Tanggapin ang Bayad';

  @override
  String repayDone(String amount, String method, String left) {
    return 'Natanggap ang $amount ($method). Natitirang utang $left.';
  }

  @override
  String get repayNotReceipt => 'Hindi ito opisyal na resibo.';

  @override
  String get repayDoneButton => 'Tapos na';

  @override
  String get openingHelp =>
      'Utang mula sa lumang palista. Hindi ito benta at walang galaw ng pera o paninda.';

  @override
  String get openingAmount => 'Halaga ng utang';

  @override
  String get openingDate => 'Petsa sa lumang palista (opsyonal)';

  @override
  String get openingNoDate => 'Walang petsa';

  @override
  String get openingPickDate => 'Pumili ng petsa';

  @override
  String get openingNote => 'Tala (opsyonal)';

  @override
  String get openingOverLimit =>
      'Lampas ito sa limitasyon. Bawal muna ang bagong utang hangga\'t hindi bumababa.';

  @override
  String get correctTitle => 'Itama ang Utang';

  @override
  String get correctUp => 'Dagdagan';

  @override
  String get correctDown => 'Bawasan';

  @override
  String get correctAmount => 'Halaga';

  @override
  String get correctReason => 'Dahilan (kailangan)';

  @override
  String get correctWarning =>
      'Hindi ito para sa bayad o ibinalik na paninda: gamitin ang Magbayad ng Utang o Ibalik ang Binili.';

  @override
  String get correctSave => 'I-save ang Pagtatama';

  @override
  String get undoTitle => 'Bawiin';

  @override
  String undoMoneyBack(String amount, String method) {
    return 'Naibalik ko ang $amount ($method)';
  }

  @override
  String undoDebtBack(String amount) {
    return 'Babalik ang utang nang $amount.';
  }

  @override
  String get undoConfirm => 'Bawiin';

  @override
  String get creditPay => 'Utang';

  @override
  String get creditCustomer => 'Suki';

  @override
  String get creditPickCustomer => 'Hanapin ang suki';

  @override
  String get creditChangeCustomer => 'Palitan ang suki';

  @override
  String creditQuickAdd(String name) {
    return 'Idagdag si “$name” bilang bagong suki';
  }

  @override
  String creditCurrentDebt(String amount) {
    return 'Kasalukuyang utang: $amount';
  }

  @override
  String get creditPaidNow => 'Bayad ngayon (opsyonal)';

  @override
  String creditDepositNote(String amount) {
    return 'Ang deposito sa bote na $amount ay kailangang bayaran ngayon.';
  }

  @override
  String creditNewDebt(String amount) {
    return 'Bagong utang: $amount';
  }

  @override
  String creditResulting(String amount) {
    return 'Kabuuang utang pagkatapos: $amount';
  }

  @override
  String get creditDue => 'Takdang Petsa';

  @override
  String creditConfirm(String name) {
    return 'Ilista ang Benta kay $name';
  }

  @override
  String creditDone(String name, String amount) {
    return 'Nailista. Utang ni $name ngayon: $amount.';
  }

  @override
  String get settleCredit => 'Utang';

  @override
  String get settlePartly => 'Bahagyang Bayad';

  @override
  String get settleSettled => 'Bayad Na';

  @override
  String get salesFilterCredit => 'Utang';

  @override
  String saleDetailCustomer(String name) {
    return 'Suki: $name';
  }

  @override
  String saleDetailCredit(String credit, String left) {
    return 'Utang $credit · $left pa ang natitira';
  }

  @override
  String returnCreditCancel(String amount) {
    return 'Kakanselahing utang (walang ibabalik): $amount';
  }

  @override
  String returnCreditRefund(String amount, String method) {
    return 'Ibalik ang $amount ($method)';
  }

  @override
  String get returnBlockedNoncash =>
      'May pagtatama sa utang na nakalapat sa bentang ito. Bawiin muna ang pagtatamang iyon sa Palista.';

  @override
  String get reviewPalista => 'Palista (utang ng suki)';

  @override
  String get reviewCreditSales => 'Benta nang utang (kita)';

  @override
  String get reviewNewDebt => 'Bagong utang mula sa benta';

  @override
  String get reviewCollectionsCash => 'Bayad sa utang, cash';

  @override
  String get reviewCollectionsGcash => 'Bayad sa utang, GCash';

  @override
  String get reviewRepayRefundCash => 'Ibinalik na bayad, cash';

  @override
  String get reviewRepayRefundGcash => 'Ibinalik na bayad, GCash';

  @override
  String get reviewCreditCancelled => 'Utang na kinansela dahil sa pagbalik';

  @override
  String get reviewOpeningDebt => 'Panimulang utang (hindi benta)';

  @override
  String get reviewCorrections => 'Pagtatama sa utang (walang pera)';

  @override
  String get reviewReceivables =>
      'Kabuuang utang ng mga suki (katapusan ng araw)';

  @override
  String get credErrNameRequired => 'Ilagay ang pangalan ng suki.';

  @override
  String get credErrTooLong => 'Masyadong mahaba ang sulat.';

  @override
  String get credErrAmount => 'Maglagay ng halagang higit sa ₱0.';

  @override
  String get credErrTooLarge => 'Masyadong malaki ang halaga.';

  @override
  String get credErrLimit => 'Hindi tama ang limitasyon sa utang.';

  @override
  String get credErrTerm => 'Pumili ng palugit mula 1 hanggang 365 araw.';

  @override
  String get credErrDate => 'Hindi tama ang petsa.';

  @override
  String get credErrNotFound => 'Hindi nahanap ang suki.';

  @override
  String get credErrArchived =>
      'Naka-archive ang suki. Ibalik muna siya sa listahan.';

  @override
  String get credErrBalanceNotZero =>
      'Ang suki lang na walang utang ang puwedeng i-archive.';

  @override
  String get credErrOpeningExists =>
      'Naitala na ang panimulang utang ng suki. Gamitin ang Itama ang Utang.';

  @override
  String get credErrNothingToCredit =>
      'Walang matitirang utang. Gamitin ang Cash o GCash.';

  @override
  String get credErrDeposit =>
      'Ang deposito sa bote ay kailangang bayaran ngayon, hindi iuutang.';

  @override
  String get credErrLimitExceeded =>
      'Lalampas ito sa limitasyon ng suki. Bawasan ang halaga o magpabayad muna.';

  @override
  String get credErrExceedsBalance => 'Higit ito sa utang ng suki.';

  @override
  String get credErrPreviewChanged =>
      'Nagbago ang utang. Tingnan ang bagong hatian at kumpirmahin ulit.';

  @override
  String get credErrPaymentShort => 'Kulang ang perang tinanggap.';

  @override
  String get credErrGcash => 'Kumpirmahin na dumating ang padala sa GCash.';

  @override
  String get credErrConfirm => 'Kumpirmahin muna.';

  @override
  String get credErrReason => 'Ilagay ang dahilan.';

  @override
  String get credErrObligationCancelled =>
      'Napunta ang bayad na ito sa bentang ibinalik. Hindi na ito mababawi.';

  @override
  String get credErrRepaymentRefunded =>
      'Naibalik na ang bahagi ng bayad na ito. Hindi na ito mababawi.';

  @override
  String get credErrAlreadyUndone => 'Nabawi na ito.';

  @override
  String get credErrNoncash =>
      'May pagtatama sa utang na nakalapat sa bentang ito. Bawiin muna ang pagtatamang iyon sa Palista.';

  @override
  String get credErrConflict =>
      'Naitala na ito na iba ang detalye. Ulitin mula sa simula.';

  @override
  String get debtOpeningTitle => 'Panimulang Utang';

  @override
  String get debtOpeningConfirm =>
      'Tiningnan ko ang halagang ito sa lumang palista';

  @override
  String get debtOpeningSave => 'Itala ang Panimulang Utang';

  @override
  String get custActionOpening => 'Panimulang Utang';

  @override
  String get custActionCorrect => 'Itama ang Utang';

  @override
  String get creditNoCustomers => 'Walang nahanap na suki';

  @override
  String creditLimitLeft(String amount) {
    return 'Puwede pang umutang ng $amount';
  }

  @override
  String get creditBlocked => 'Bawal na ang bagong utang sa suki na ito';
}
