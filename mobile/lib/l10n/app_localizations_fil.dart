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
  String get skuHelp =>
      'Maikling code ng paninda. Dapat walang kapareho at hindi na muling gagamitin.';

  @override
  String get generateSku => 'Gumawa ng SKU';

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
}
