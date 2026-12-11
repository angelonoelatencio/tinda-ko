import '../../products/domain/pricing.dart' show maxBaseQuantity;

/// Physical dimension of a unit. Each has one integer base unit.
enum UnitDimension {
  count('count'), // piece
  mass('mass'), // gram
  volume('volume'), // milliliter
  time('time'); // minute

  const UnitDimension(this.code);
  final String code;

  static UnitDimension fromCode(String code) =>
      values.firstWhere((d) => d.code == code);
}

enum UnitError {
  blankLabel,
  labelTooLong,
  labelTaken,
  invalidFactor,
  crossDimension,
  unsupportedPrecision,
  quantityTooLarge,
  standardReadOnly,
  inUse,
  notFound,
  staleVersion,
}

class UnitException implements Exception {
  const UnitException(this.code);
  final UnitError code;

  @override
  String toString() => 'UnitException(${code.name})';
}

/// A store unit: standard ([code] set) or owner-defined ([label] set).
class UnitDef {
  const UnitDef({
    required this.id,
    required this.dimension,
    required this.factor,
    this.code,
    this.label,
    this.version = 1,
  }) : assert((code == null) != (label == null));

  final String id;
  final String? code;
  final String? label;
  final UnitDimension dimension;

  /// Base units in one of this unit.
  final int factor;
  final int version;

  bool get isStandard => code != null;

  static const maxLabelLength = 40;
}

/// Exact unit arithmetic on integers. Never floating point.
abstract final class UnitMath {
  /// [quantity] of [unit] in base units (e.g. 2 hour → 120 minutes).
  static int toBase(int quantity, UnitDef unit) {
    if (quantity < 0) throw const UnitException(UnitError.invalidFactor);
    final base = BigInt.from(quantity) * BigInt.from(unit.factor);
    if (base > BigInt.from(maxBaseQuantity)) {
      throw const UnitException(UnitError.quantityTooLarge);
    }
    return base.toInt();
  }

  /// Converts [quantity] [from] → [to]. Throws on a different dimension or
  /// when the result is not a whole number of [to] (e.g. 90 min → hours).
  static int convert(int quantity, UnitDef from, UnitDef to) {
    if (from.dimension != to.dimension) {
      throw const UnitException(UnitError.crossDimension);
    }
    final base = toBase(quantity, from);
    if (base % to.factor != 0) {
      throw const UnitException(UnitError.unsupportedPrecision);
    }
    return base ~/ to.factor;
  }

  static void checkFactor(int factor) {
    if (factor <= 0 || factor > maxBaseQuantity) {
      throw const UnitException(UnitError.invalidFactor);
    }
  }
}
