/// Exact pricing arithmetic for TindaKo.
///
/// Money is integer centavos. Intermediate costs are exact rationals
/// (BigInt numerator/denominator) so a suggestion is rounded exactly once.
/// No floating point is used for any persisted or suggested price.
library;

/// Largest centavo amount accepted anywhere (₱10,000,000.00). Keeps every
/// result far inside SQLite's 64-bit integer range.
const maxCentavos = 1000000000;

/// Largest base quantity accepted (e.g. 1,000,000 mL = 1,000 L).
const maxBaseQuantity = 100000000;

/// 100% in basis points.
const fullBps = 10000;

class PricingException implements Exception {
  const PricingException(this.code);
  final PricingError code;

  @override
  String toString() => 'PricingException(${code.name})';
}

enum PricingError {
  negativeAmount,
  amountTooLarge,
  zeroQuantity,
  quantityTooLarge,
  portionExceedsBulk,
  negativePercent,
  marginTooHigh,
  percentTooLarge,
}

/// A non-negative exact fraction.
class Rational implements Comparable<Rational> {
  Rational(BigInt numerator, BigInt denominator)
    : assert(denominator > BigInt.zero),
      _n = numerator,
      _d = denominator;

  factory Rational.ofInt(int value) => Rational(BigInt.from(value), BigInt.one);

  final BigInt _n;
  final BigInt _d;

  BigInt get numerator => _n;
  BigInt get denominator => _d;

  Rational operator +(Rational o) => Rational(_n * o._d + o._n * _d, _d * o._d);
  Rational operator -(Rational o) => Rational(_n * o._d - o._n * _d, _d * o._d);
  Rational operator *(Rational o) => Rational(_n * o._n, _d * o._d);

  bool get isZero => _n == BigInt.zero;
  bool get isNegative => _n < BigInt.zero;

  /// Smallest integer ≥ this.
  BigInt ceil() {
    final q = _n ~/ _d; // truncates toward zero
    final hasRemainder = _n.remainder(_d) != BigInt.zero;
    return hasRemainder && _n > BigInt.zero ? q + BigInt.one : q;
  }

  /// Nearest integer; exact halves round away from zero.
  BigInt roundHalfAwayFromZero() {
    final absN = _n.abs();
    final r = (absN * BigInt.two + _d) ~/ (_d * BigInt.two);
    return _n.isNegative ? -r : r;
  }

  @override
  int compareTo(Rational o) => (_n * o._d).compareTo(o._n * _d);

  @override
  bool operator ==(Object other) => other is Rational && compareTo(other) == 0;

  @override
  int get hashCode => (_n * BigInt.from(1000003) ~/ _d).hashCode;

  @override
  String toString() => '$_n/$_d';
}

void _checkAmount(int centavos) {
  if (centavos < 0) throw const PricingException(PricingError.negativeAmount);
  if (centavos > maxCentavos) {
    throw const PricingException(PricingError.amountTooLarge);
  }
}

void _checkQuantity(int q) {
  if (q <= 0) throw const PricingException(PricingError.zeroQuantity);
  if (q > maxBaseQuantity) {
    throw const PricingException(PricingError.quantityTooLarge);
  }
}

int _toInt(BigInt v) {
  if (v > BigInt.from(maxCentavos)) {
    throw const PricingException(PricingError.amountTooLarge);
  }
  return v.toInt();
}

/// Cost of one portion.
abstract final class PortionCost {
  /// Per-piece cost plus per-portion packaging.
  static Rational unit({
    required int unitCostCentavos,
    int packagingCentavos = 0,
  }) {
    _checkAmount(unitCostCentavos);
    _checkAmount(packagingCentavos);
    return Rational.ofInt(unitCostCentavos + packagingCentavos);
  }

  /// Exact portion cost = C × q / Q + P, where C is the bulk cost, Q the
  /// bulk quantity, q the portion quantity (same base unit) and P the
  /// per-portion packaging cost.
  static Rational fromBulk({
    required int bulkCostCentavos,
    required int bulkQuantity,
    required int portionQuantity,
    int packagingCentavos = 0,
  }) {
    _checkAmount(bulkCostCentavos);
    _checkAmount(packagingCentavos);
    _checkQuantity(bulkQuantity);
    _checkQuantity(portionQuantity);
    if (portionQuantity > bulkQuantity) {
      throw const PricingException(PricingError.portionExceedsBulk);
    }
    return Rational(
          BigInt.from(bulkCostCentavos) * BigInt.from(portionQuantity),
          BigInt.from(bulkQuantity),
        ) +
        Rational.ofInt(packagingCentavos);
  }
}

/// Optional rounding of a suggested price. Always rounds UP, so a
/// suggestion never drops below the computed target.
enum PriceRounding {
  /// Next whole centavo (default).
  centavo(1),

  /// Next whole peso.
  peso(100),

  /// Next ₱5.
  fivePesos(500);

  const PriceRounding(this.stepCentavos);
  final int stepCentavos;

  int apply(int centavos) {
    final rem = centavos % stepCentavos;
    final rounded = rem == 0 ? centavos : centavos + stepCentavos - rem;
    if (rounded > maxCentavos) {
      throw const PricingException(PricingError.amountTooLarge);
    }
    return rounded;
  }
}

void _checkBps(int bps) {
  if (bps < 0) throw const PricingException(PricingError.negativePercent);
  if (bps > 100 * fullBps) {
    throw const PricingException(PricingError.percentTooLarge);
  }
}

/// Price suggestions. Markup is profit relative to cost; margin is profit
/// relative to the selling price. They are different numbers.
abstract final class PriceSuggestion {
  /// ceil(cost × (10000 + markupBps) / 10000), then [rounding].
  static int fromMarkup(
    Rational exactCost,
    int markupBps, {
    PriceRounding rounding = PriceRounding.centavo,
  }) {
    _checkBps(markupBps);
    final target =
        exactCost *
        Rational(BigInt.from(fullBps + markupBps), BigInt.from(fullBps));
    return rounding.apply(_toInt(target.ceil()));
  }

  /// ceil(cost × 10000 / (10000 − marginBps)), then [rounding].
  /// A margin of 100% or more is impossible and rejected.
  static int fromMargin(
    Rational exactCost,
    int marginBps, {
    PriceRounding rounding = PriceRounding.centavo,
  }) {
    _checkBps(marginBps);
    if (marginBps >= fullBps) {
      throw const PricingException(PricingError.marginTooHigh);
    }
    final target =
        exactCost *
        Rational(BigInt.from(fullBps), BigInt.from(fullBps - marginBps));
    return rounding.apply(_toInt(target.ceil()));
  }
}

/// Estimated profit figures for a selling price. Any field is null when it
/// is undefined (unknown cost, zero price or zero cost).
class ProfitEstimate {
  const ProfitEstimate._({
    required this.costCentavos,
    required this.profitCentavos,
    required this.marginBasisPoints,
    required this.markupBasisPoints,
    required this.belowCost,
  });

  /// [exactCost] null = cost unknown.
  factory ProfitEstimate.of({
    required int sellingPriceCentavos,
    required Rational? exactCost,
  }) {
    _checkAmount(sellingPriceCentavos);
    if (exactCost == null) {
      return const ProfitEstimate._(
        costCentavos: null,
        profitCentavos: null,
        marginBasisPoints: null,
        markupBasisPoints: null,
        belowCost: false,
      );
    }
    final price = Rational.ofInt(sellingPriceCentavos);
    final profit = price - exactCost;
    // Percentages in hundredths of a percent, rounded half away from zero.
    final margin = sellingPriceCentavos == 0
        ? null
        : (profit *
                  Rational(
                    BigInt.from(fullBps),
                    BigInt.from(sellingPriceCentavos),
                  ))
              .roundHalfAwayFromZero()
              .toInt();
    final markup = exactCost.isZero
        ? null
        : (profit *
                  Rational(
                    exactCost.denominator * BigInt.from(fullBps),
                    exactCost.numerator,
                  ))
              .roundHalfAwayFromZero()
              .toInt();
    return ProfitEstimate._(
      costCentavos: exactCost.roundHalfAwayFromZero().toInt(),
      profitCentavos: profit.roundHalfAwayFromZero().toInt(),
      marginBasisPoints: margin,
      markupBasisPoints: markup,
      belowCost: profit.isNegative,
    );
  }

  /// Portion cost rounded half-up to the centavo, for display only.
  final int? costCentavos;
  final int? profitCentavos;

  /// e.g. 1739 = 17.39%.
  final int? marginBasisPoints;
  final int? markupBasisPoints;
  final bool belowCost;

  bool get costKnown => costCentavos != null;
}

/// Formats basis points as a percent string, e.g. 1739 → "17.39%".
String formatBasisPoints(int bps) {
  final sign = bps < 0 ? '-' : '';
  final abs = bps.abs();
  final whole = abs ~/ 100;
  final frac = (abs % 100).toString().padLeft(2, '0');
  return '$sign$whole.$frac%';
}

/// Parses a percent typed by a user ("20", "17.5", "17.39") into basis
/// points without floating point. Returns null when invalid.
int? parsePercentToBps(String raw) {
  final m = RegExp(r'^\s*(\d{1,6})(?:[.,](\d{1,2}))?\s*%?\s*$').firstMatch(raw);
  if (m == null) return null;
  final whole = int.parse(m.group(1)!);
  final frac = (m.group(2) ?? '').padRight(2, '0');
  return whole * 100 + int.parse(frac);
}
