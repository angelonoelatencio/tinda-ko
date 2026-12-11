import '../../products/domain/pricing.dart';
import 'units.dart';

/// How a service or charge is priced. The rate is the variant's selling
/// price (centavos) per one unit, per session, or the default manual amount.
enum ServicePricingMode {
  /// One price per session/use (patimpla: ₱5 per cup ordered as one).
  fixed('fixed'),

  /// Rate × quantity in a count unit (printing ₱3/page).
  perQuantity('per_quantity'),

  /// Rate per time unit × duration in minutes (charging ₱10/hour).
  perDuration('per_duration'),

  /// The attendant types the amount, within owner-set bounds.
  manual('manual');

  const ServicePricingMode(this.code);
  final String code;

  static ServicePricingMode fromCode(String code) =>
      values.firstWhere((m) => m.code == code);

  bool get needsUnit => this == perQuantity || this == perDuration;
  UnitDimension? get unitDimension => switch (this) {
    perQuantity => UnitDimension.count,
    perDuration => UnitDimension.time,
    _ => null,
  };
}

enum ServicePricingError {
  missingUnit,
  wrongUnitDimension,
  invalidQuantity,
  amountOutOfRange,
  invalidBounds,
  amountTooLarge,
}

class ServicePricingException implements Exception {
  const ServicePricingException(this.code);
  final ServicePricingError code;

  @override
  String toString() => 'ServicePricingException(${code.name})';
}

/// Persisted pricing configuration of one service/charge variant.
class ServicePricingConfig {
  const ServicePricingConfig({
    required this.mode,
    this.unitId,
    this.manualMinCentavos,
    this.manualMaxCentavos,
  });

  final ServicePricingMode mode;
  final String? unitId;
  final int? manualMinCentavos;
  final int? manualMaxCentavos;

  /// Validates the configuration itself (not an amount).
  void validate({UnitDef? unit}) {
    if (mode.needsUnit) {
      if (unitId == null || unit == null) {
        throw const ServicePricingException(ServicePricingError.missingUnit);
      }
      if (unit.dimension != mode.unitDimension) {
        throw const ServicePricingException(
          ServicePricingError.wrongUnitDimension,
        );
      }
    }
    final lo = manualMinCentavos;
    final hi = manualMaxCentavos;
    if ((lo != null && (lo < 0 || lo > maxCentavos)) ||
        (hi != null && (hi < 0 || hi > maxCentavos)) ||
        (lo != null && hi != null && lo > hi)) {
      throw const ServicePricingException(ServicePricingError.invalidBounds);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is ServicePricingConfig &&
      other.mode == mode &&
      other.unitId == unitId &&
      other.manualMinCentavos == manualMinCentavos &&
      other.manualMaxCentavos == manualMaxCentavos;

  @override
  int get hashCode =>
      Object.hash(mode, unitId, manualMinCentavos, manualMaxCentavos);
}

/// A computed service amount, shown before anything is applied.
class ServiceQuote {
  const ServiceQuote({
    required this.rateCentavos,
    required this.quantity,
    required this.totalCentavos,
    required this.exact,
  });

  final int rateCentavos;

  /// Quantity in the pricing unit's base units (pieces, minutes), or 1.
  final int quantity;
  final int totalCentavos;

  /// True when no rounding happened.
  final bool exact;

  /// Computes the total.
  ///
  /// - fixed: rate × [quantity] sessions.
  /// - perQuantity: rate × [quantity] (in [unit] base units) ÷ unit factor.
  /// - perDuration: rate × [quantity] minutes ÷ minutes per [unit].
  /// - manual: [manualAmountCentavos], checked against the bounds.
  ///
  /// Fractions of a centavo round half up (₱10/hour × 1 minute = ₱0.17).
  static ServiceQuote compute({
    required ServicePricingConfig config,
    required int rateCentavos,
    int quantity = 1,
    UnitDef? unit,
    int? manualAmountCentavos,
  }) {
    if (rateCentavos < 0 || rateCentavos > maxCentavos) {
      throw const ServicePricingException(ServicePricingError.amountTooLarge);
    }
    if (config.mode == ServicePricingMode.manual) {
      final a = manualAmountCentavos;
      final lo = config.manualMinCentavos ?? 0;
      final hi = config.manualMaxCentavos ?? maxCentavos;
      if (a == null || a < lo || a > hi) {
        throw const ServicePricingException(
          ServicePricingError.amountOutOfRange,
        );
      }
      return ServiceQuote(
        rateCentavos: a,
        quantity: 1,
        totalCentavos: a,
        exact: true,
      );
    }
    if (quantity <= 0 || quantity > maxBaseQuantity) {
      throw const ServicePricingException(ServicePricingError.invalidQuantity);
    }
    config.validate(unit: unit);
    final divisor = config.mode.needsUnit ? unit!.factor : 1;
    final exactTotal = Rational(
      BigInt.from(rateCentavos) * BigInt.from(quantity),
      BigInt.from(divisor),
    );
    final total = exactTotal.roundHalfAwayFromZero();
    if (total > BigInt.from(maxCentavos)) {
      throw const ServicePricingException(ServicePricingError.amountTooLarge);
    }
    return ServiceQuote(
      rateCentavos: rateCentavos,
      quantity: quantity,
      totalCentavos: total.toInt(),
      exact: exactTotal == Rational(total, BigInt.one),
    );
  }
}
