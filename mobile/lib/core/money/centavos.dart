import 'package:intl/intl.dart';

/// Money is always handled as integer centavos (₱1.00 = 100).
/// Never use doubles for business calculations.
abstract final class Centavos {
  /// Throws [ArgumentError] for a negative selling price.
  static int validateSellingPrice(int centavos) {
    if (centavos < 0) {
      throw ArgumentError.value(centavos, 'centavos', 'must not be negative');
    }
    return centavos;
  }

  /// Formats with the peso sign and exactly two decimals, e.g. 1250 → ₱12.50,
  /// 123456 → ₱1,234.56. Uses integer arithmetic only.
  static String formatPeso(int centavos) {
    final negative = centavos < 0;
    final abs = centavos.abs();
    // Philippine peso amounts use comma grouping and a period decimal
    // separator in both English and Filipino.
    final pesos = NumberFormat.decimalPattern('en').format(abs ~/ 100);
    final cents = (abs % 100).toString().padLeft(2, '0');
    return '${negative ? '-' : ''}₱$pesos.$cents';
  }
}
