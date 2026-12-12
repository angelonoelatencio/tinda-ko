import '../../../l10n/app_localizations.dart';
import '../../financial/domain/fees.dart';
import '../domain/addons.dart';
import '../domain/catalog_kinds.dart';
import '../domain/deposits.dart';
import '../domain/service_pricing.dart';
import '../domain/units.dart';

String kindLabel(AppLocalizations l10n, SellableKind k) => switch (k) {
  SellableKind.merchandise => l10n.kindMerchandise,
  SellableKind.service => l10n.kindService,
  SellableKind.charge => l10n.kindCharge,
};

String chargeClassLabel(AppLocalizations l10n, ChargeClass c) => switch (c) {
  ChargeClass.packaging => l10n.chargeClassPackaging,
  ChargeClass.other => l10n.chargeClassOther,
};

String pricingModeLabel(AppLocalizations l10n, ServicePricingMode m) =>
    switch (m) {
      ServicePricingMode.fixed => l10n.pricingFixed,
      ServicePricingMode.perQuantity => l10n.pricingPerQuantity,
      ServicePricingMode.perDuration => l10n.pricingPerDuration,
      ServicePricingMode.manual => l10n.pricingManual,
    };

String dimensionLabel(AppLocalizations l10n, UnitDimension d) => switch (d) {
  UnitDimension.count => l10n.dimCount,
  UnitDimension.mass => l10n.dimMass,
  UnitDimension.volume => l10n.dimVolume,
  UnitDimension.time => l10n.dimTime,
};

/// Localized name of a standard unit, or the owner's own label.
String unitName(AppLocalizations l10n, UnitDef u) => switch (u.code) {
  null => u.label!,
  'piece' => l10n.unitPiece,
  'pack' => l10n.unitPack,
  'bottle' => l10n.unitBottle,
  'bag' => l10n.unitBag,
  'cup' => l10n.unitCup,
  'plate' => l10n.unitPlate,
  'page' => l10n.unitPage,
  'session' => l10n.unitSession,
  'gram' => l10n.unitGram,
  'kilogram' => l10n.unitKilogram,
  'milliliter' => l10n.unitMilliliter,
  'liter' => l10n.unitLiter,
  'minute' => l10n.unitMinute,
  'hour' => l10n.unitHour,
  final other => other,
};

String chargePerLabel(AppLocalizations l10n, ChargePer c) => switch (c) {
  ChargePer.unit => l10n.chargePerUnit,
  ChargePer.line => l10n.chargePerLine,
};

String directionLabel(AppLocalizations l10n, FinancialDirection d) =>
    switch (d) {
      FinancialDirection.cashIn => l10n.cashIn,
      FinancialDirection.cashOut => l10n.cashOut,
    };

String collectionLabel(AppLocalizations l10n, FeeCollection c) => switch (c) {
  FeeCollection.added => l10n.collectionAdded,
  FeeCollection.deducted => l10n.collectionDeducted,
  FeeCollection.separate => l10n.collectionSeparate,
};

String unitErrorText(AppLocalizations l10n, UnitException e) =>
    switch (e.code) {
      UnitError.blankLabel => l10n.errUnitBlank,
      UnitError.labelTooLong => l10n.errTooLong,
      UnitError.labelTaken => l10n.errUnitLabelTaken,
      UnitError.invalidFactor ||
      UnitError.unsupportedPrecision ||
      UnitError.quantityTooLarge ||
      UnitError.crossDimension => l10n.errUnitFactor,
      UnitError.standardReadOnly => l10n.errUnitStandard,
      UnitError.inUse => l10n.errUnitInUse,
      UnitError.notFound => l10n.errNotFound,
      UnitError.staleVersion => l10n.errStaleVersion,
    };

String addonErrorText(AppLocalizations l10n, AddonException e) =>
    switch (e.code) {
      AddonError.selfReference => l10n.errAddonSelf,
      AddonError.cycle => l10n.errAddonCycle,
      AddonError.duplicate => l10n.errAddonDuplicate,
      AddonError.duplicateConsumption => l10n.errAddonDoubleStock,
      AddonError.invalidBounds ||
      AddonError.requiredNeedsMinimum ||
      AddonError.quantityOutOfRange => l10n.errAddonBounds,
      AddonError.crossStore ||
      AddonError.inactiveTarget => l10n.errAddonInactive,
      AddonError.notFound => l10n.errNotFound,
      AddonError.staleVersion => l10n.errStaleVersion,
    };

String depositErrorText(AppLocalizations l10n, DepositException e) =>
    switch (e.code) {
      DepositError.notFound => l10n.errNotFound,
      DepositError.staleVersion => l10n.errStaleVersion,
      _ => l10n.errDeposit,
    };

String feeErrorText(AppLocalizations l10n, FeeException e) => switch (e.code) {
  FeeError.blankProvider => l10n.errFeeProvider,
  FeeError.invalidCollection => l10n.errFeeCollection,
  FeeError.noTiers => l10n.errFeeNoTiers,
  FeeError.invalidBounds => l10n.errFeeBounds,
  FeeError.overlap => l10n.errFeeOverlap,
  FeeError.gap => l10n.errFeeGap,
  FeeError.openTierNotLast => l10n.errFeeOpenTier,
  FeeError.invalidFee ||
  FeeError.invalidMinMax ||
  FeeError.invalidPrincipal ||
  FeeError.feeExceedsPrincipal => l10n.errFeeValue,
  FeeError.unavailable => l10n.errFeeUnavailable,
  FeeError.notFound => l10n.errNotFound,
  FeeError.staleVersion => l10n.errStaleVersion,
};
