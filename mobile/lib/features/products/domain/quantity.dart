import 'product_models.dart';

/// Units a user may type a quantity in. Each converts exactly to the
/// product's integer base unit (kg → g, L → mL).
enum QuantityUnit {
  piece(BaseUnit.piece, 1, 'pc'),
  gram(BaseUnit.gram, 1, 'g'),
  kilogram(BaseUnit.gram, 1000, 'kg'),
  milliliter(BaseUnit.milliliter, 1, 'mL'),
  liter(BaseUnit.milliliter, 1000, 'L');

  const QuantityUnit(this.base, this.factor, this.symbol);

  final BaseUnit base;
  final int factor;
  final String symbol;

  static List<QuantityUnit> forBase(BaseUnit base) =>
      values.where((u) => u.base == base).toList();

  /// Largest unit that shows [baseQuantity] as a whole number, e.g.
  /// 5000 mL → L, 250 mL → mL.
  static QuantityUnit bestFor(BaseUnit base, int baseQuantity) {
    final units = forBase(base)..sort((a, b) => b.factor.compareTo(a.factor));
    return units.firstWhere(
      (u) => baseQuantity % u.factor == 0,
      orElse: () => units.last,
    );
  }

  /// Text for an editable field, e.g. 1500 g in kg → "1.5".
  String format(int baseQuantity) {
    final whole = baseQuantity ~/ factor;
    final rest = baseQuantity % factor;
    if (rest == 0) return '$whole';
    final digits = (factor.toString().length - 1);
    final frac = rest
        .toString()
        .padLeft(digits, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    return '$whole.$frac';
  }

  /// Exact parse into base units. Null when blank, not a number, zero or
  /// negative, too large, or finer than one base unit (e.g. 0.0005 kg).
  int? parse(String raw, {int max = 100000000}) {
    final m = RegExp(r'^\s*(\d{1,9})(?:[.,](\d+))?\s*$').firstMatch(raw);
    if (m == null) return null;
    final digits = factor.toString().length - 1;
    var frac = m.group(2) ?? '';
    frac = frac.replaceFirst(RegExp(r'0+$'), '');
    if (frac.length > digits) return null;
    final value =
        int.parse(m.group(1)!) * factor +
        (frac.isEmpty ? 0 : int.parse(frac.padRight(digits, '0')));
    if (value <= 0 || value > max) return null;
    return value;
  }
}
