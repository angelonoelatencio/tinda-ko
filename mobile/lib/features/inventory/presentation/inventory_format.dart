import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import '../domain/stock_math.dart';

final _n = NumberFormat.decimalPattern('en_PH');

/// "24 piraso", "5,000 mL (5 L)", "750 g".
String formatQuantity(AppLocalizations l10n, int q, StockDimension d) {
  switch (d) {
    case StockDimension.count:
      return l10n.invPieces(q, _n.format(q));
    case StockDimension.mass:
      final big = q != 0 && q % 1000 == 0
          ? ' (${_n.format(q ~/ 1000)} kg)'
          : '';
      return '${_n.format(q)} g$big';
    case StockDimension.volume:
      final big = q != 0 && q % 1000 == 0 ? ' (${_n.format(q ~/ 1000)} L)' : '';
      return '${_n.format(q)} mL$big';
  }
}

/// "+5 piraso" / "−3 piraso".
String formatSigned(AppLocalizations l10n, int q, StockDimension d) =>
    '${q > 0
        ? '+'
        : q < 0
        ? '−'
        : ''}${formatQuantity(l10n, q.abs(), d)}';

String statusLabel(AppLocalizations l10n, StockStatus s) => switch (s) {
  StockStatus.uninitialized => l10n.invStatusUninitialized,
  StockStatus.inStock => l10n.invStatusInStock,
  StockStatus.low => l10n.invStatusLow,
  StockStatus.out => l10n.invStatusOut,
};

IconData statusIcon(StockStatus s) => switch (s) {
  StockStatus.uninitialized => Icons.help_outline,
  StockStatus.inStock => Icons.check_circle_outline,
  StockStatus.low => Icons.warning_amber,
  StockStatus.out => Icons.remove_circle_outline,
};

String kindLabel(AppLocalizations l10n, InventoryItemKind k) => switch (k) {
  InventoryItemKind.product => l10n.invKindProduct,
  InventoryItemKind.finished => l10n.invKindFinished,
  InventoryItemKind.supply => l10n.invKindSupply,
  InventoryItemKind.container => l10n.invKindContainer,
};

String docTypeLabel(AppLocalizations l10n, InventoryDocType t) => switch (t) {
  InventoryDocType.opening => l10n.invDocOpening,
  InventoryDocType.receipt => l10n.invDocReceipt,
  InventoryDocType.adjustment => l10n.invDocAdjustment,
  InventoryDocType.count => l10n.invDocCount,
  InventoryDocType.repack => l10n.invDocRepack,
  InventoryDocType.containerExchange => l10n.invDocExchange,
  InventoryDocType.costCorrection => l10n.invDocCostCorrection,
  InventoryDocType.sale => l10n.invDocSale,
  InventoryDocType.depositRefund => l10n.invDocDepositRefund,
  InventoryDocType.saleReturn => l10n.invDocSaleReturn,
  InventoryDocType.reversal => l10n.invDocReversal,
};

String reasonLabel(AppLocalizations l10n, AdjustmentReason r) => switch (r) {
  AdjustmentReason.count => l10n.invReasonCount,
  AdjustmentReason.damage => l10n.invReasonDamage,
  AdjustmentReason.expiry => l10n.invReasonExpiry,
  AdjustmentReason.loss => l10n.invReasonLoss,
  AdjustmentReason.supplierReturn => l10n.invReasonSupplierReturn,
  AdjustmentReason.found => l10n.invReasonFound,
  AdjustmentReason.other => l10n.invReasonOther,
};

String inventoryErrorText(AppLocalizations l10n, Object e) {
  if (e is! InventoryException) return l10n.invErrGeneric;
  return switch (e.code) {
    InventoryError.notFound => l10n.invErrNotFound,
    InventoryError.staleVersion => l10n.invErrStale,
    InventoryError.notTracked => l10n.invErrNotTracked,
    InventoryError.alreadyMapped => l10n.invErrAlreadyMapped,
    InventoryError.dimensionMismatch => l10n.invErrDimension,
    InventoryError.alreadyInitialized => l10n.invErrAlreadyInitialized,
    InventoryError.notInitialized => l10n.invErrNotInitialized,
    InventoryError.insufficientStock => l10n.invErrInsufficient,
    InventoryError.invalidQuantity => l10n.invErrQuantity,
    InventoryError.invalidCost => l10n.invErrCost,
    InventoryError.tooLarge => l10n.invErrTooLarge,
    InventoryError.mixedCost => l10n.invErrMixedCost,
    InventoryError.notConserved => l10n.invErrNotConserved,
    InventoryError.operationConflict => l10n.invErrConflict,
    InventoryError.alreadyReversed => l10n.invErrAlreadyReversed,
    InventoryError.reversalUnsafe => l10n.invErrReversalUnsafe,
    InventoryError.notReversible => l10n.invErrNotReversible,
    InventoryError.ownedBySales => l10n.invErrOwnedBySales,
    InventoryError.inactive => l10n.invErrInactive,
    InventoryError.incompatibleContainer => l10n.invErrContainer,
    InventoryError.noteRequired => l10n.invErrNoteRequired,
    InventoryError.batchTooLarge => l10n.invErrBatch,
    InventoryError.hasStock => l10n.errHasStock,
    InventoryError.blankLabel => l10n.invErrBlankLabel,
    InventoryError.duplicateConsumption => l10n.invErrDuplicateConsumption,
    InventoryError.sameItem => l10n.invErrSameItem,
    InventoryError.invalidReason => l10n.invErrReason,
    InventoryError.hasHistory => l10n.invErrHasHistory,
    InventoryError.textTooLong => l10n.invErrTextTooLong,
    InventoryError.invalidDate => l10n.invErrQuantity,
  };
}

/// A unit the user may count in: a size of the pool (e.g. "1 bote" = 1,
/// "Pack" = 10, "250 mL" = 250) or the base unit itself.
class QuantityUnit {
  const QuantityUnit(this.label, this.factor, {this.variantId});
  final String label;
  final int factor;
  final String? variantId;

  @override
  bool operator ==(Object other) =>
      other is QuantityUnit && other.label == label && other.factor == factor;

  @override
  int get hashCode => Object.hash(label, factor);
}

/// Units offered for [item]: its sizes first, then the base unit.
List<QuantityUnit> unitsFor(AppLocalizations l10n, InventoryItem item) {
  final base = QuantityUnit(switch (item.dimension) {
    StockDimension.count => l10n.invBasePiece,
    StockDimension.mass => 'g',
    StockDimension.volume => 'mL',
  }, 1);
  final sizes = [
    for (final v in item.variants)
      QuantityUnit(v.label, v.perUnit, variantId: v.variantId),
  ];
  return [...sizes, if (!sizes.any((s) => s.factor == 1)) base];
}

/// Average cost line, e.g. "₱22.00 bawat 1 bote", or "Hindi alam".
String averageCostText(AppLocalizations l10n, InventoryItem item) {
  final unit = unitsFor(l10n, item).first;
  final avg = item.balance.averageCostOf(unit.factor);
  if (avg == null) return l10n.invCostUnknown;
  return l10n.invAveragePer(Centavos.formatPeso(avg), unit.label);
}

/// "250 mL: 20 · 500 mL: 10" — whole sale units available per size.
String availabilityText(InventoryItem item) => [
  for (final v in item.variants)
    '${v.label}: ${_n.format(availableUnits(item.balance.quantity, v.perUnit))}',
].join(' · ');

/// Name of the base unit: piraso, g or mL.
String baseUnitName(AppLocalizations l10n, StockDimension d) => switch (d) {
  StockDimension.count => l10n.invBasePiece,
  StockDimension.mass => 'g',
  StockDimension.volume => 'mL',
};
