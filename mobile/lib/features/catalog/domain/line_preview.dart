import '../../products/domain/pricing.dart';
import 'addons.dart';
import 'catalog_kinds.dart';
import 'deposits.dart';

/// One previewed amount with its accounting meaning.
class PreviewLine {
  const PreviewLine({
    required this.label,
    required this.quantity,
    required this.unitPriceCentavos,
    required this.amountCentavos,
    required this.category,
  });

  final String label;
  final int quantity;
  final int unitPriceCentavos;
  final int amountCentavos;
  final AccountingCategory category;
}

/// A selected add-on for [LinePreview.build].
class AddonChoice {
  const AddonChoice({
    required this.rule,
    required this.label,
    required this.kind,
    required this.priceCentavos,
    required this.quantity,
    this.chargeClass,
    this.exactCost,
  });

  final AddonRule rule;
  final String label;
  final SellableKind kind;
  final ChargeClass? chargeClass;
  final int priceCentavos;
  final int quantity;

  /// Exact cost of one add-on unit, if known.
  final Rational? exactCost;
}

/// Preview of one future cart line: the item, its add-ons and any bottle
/// deposit. Nothing is recorded; Day 4 POS will reuse this arithmetic.
class LinePreview {
  const LinePreview._(this.lines, {required this.estimatedCost});

  final List<PreviewLine> lines;

  /// Known cost of goods for the line (excludes deposits), or null.
  final Rational? estimatedCost;

  int get totalCentavos => lines.fold(0, (s, l) => s + l.amountCentavos);

  /// Sales/income only: excludes refundable deposits.
  int get revenueCentavos => lines
      .where((l) => l.category.isRevenue)
      .fold(0, (s, l) => s + l.amountCentavos);

  int get depositCentavos => lines
      .where((l) => l.category == AccountingCategory.depositLiability)
      .fold(0, (s, l) => s + l.amountCentavos);

  /// Builds the preview. Every [rules] entry that is required must be
  /// chosen; chosen quantities must respect each rule's bounds.
  ///
  /// Packaging is counted once: when the parent's cost already includes a
  /// packaging cost, the cost of a linked `packaging` charge is not added
  /// again to [estimatedCost] (its customer charge is still revenue).
  factory LinePreview.build({
    required String label,
    required SellableKind kind,
    required int priceCentavos,
    required int quantity,
    List<AddonRule> rules = const [],
    List<AddonChoice> addons = const [],
    Rational? parentExactCost,
    int parentPackagingCostCentavos = 0,
    DepositRule? deposit,
    String depositLabel = '',
    int returnedContainers = 0,
  }) {
    if (quantity <= 0 || quantity > 100000) {
      throw const AddonException(AddonError.quantityOutOfRange);
    }
    final chosen = {for (final a in addons) a.rule.addonVariantId: a};
    for (final r in rules.where((r) => r.required)) {
      final a = chosen[r.addonVariantId];
      if (a == null || a.quantity < r.minQuantity) {
        throw const AddonException(AddonError.quantityOutOfRange);
      }
    }
    final lines = <PreviewLine>[
      PreviewLine(
        label: label,
        quantity: quantity,
        unitPriceCentavos: priceCentavos,
        amountCentavos: _mul(priceCentavos, quantity),
        category: AccountingCategory.revenueFor(kind),
      ),
    ];
    Rational? cost = parentExactCost == null
        ? null
        : parentExactCost * Rational.ofInt(quantity);
    for (final a in addons) {
      a.rule.checkSelection(a.quantity);
      if (a.quantity == 0) continue;
      final units = a.rule.chargePer == ChargePer.unit
          ? a.quantity * quantity
          : a.quantity;
      lines.add(
        PreviewLine(
          label: a.label,
          quantity: units,
          unitPriceCentavos: a.priceCentavos,
          amountCentavos: _mul(a.priceCentavos, units),
          category: AccountingCategory.revenueFor(a.kind),
        ),
      );
      final countedAlready =
          a.chargeClass == ChargeClass.packaging &&
          parentPackagingCostCentavos > 0;
      if (cost != null && !countedAlready) {
        cost = a.exactCost == null
            ? null
            : cost + a.exactCost! * Rational.ofInt(units);
      }
    }
    if (deposit != null && deposit.active) {
      final d = DepositPreview.compute(
        rule: deposit,
        unitsSold: quantity,
        returnedEligible: returnedContainers,
      );
      if (d.amountCentavos > 0) {
        lines.add(
          PreviewLine(
            label: depositLabel,
            quantity: d.chargedContainers,
            unitPriceCentavos: deposit.depositCentavos,
            amountCentavos: d.amountCentavos,
            category: AccountingCategory.depositLiability,
          ),
        );
      }
    }
    return LinePreview._(lines, estimatedCost: cost);
  }

  static int _mul(int price, int qty) {
    final v = BigInt.from(price) * BigInt.from(qty);
    if (v > BigInt.from(maxCentavos)) {
      throw const PricingException(PricingError.amountTooLarge);
    }
    return v.toInt();
  }
}
