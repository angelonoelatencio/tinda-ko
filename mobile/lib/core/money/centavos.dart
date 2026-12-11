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

  /// Parses typed peso text ("23", "23.5", "1,234.56", "₱23.00") into
  /// centavos without floating point. Returns null for invalid input,
  /// negatives, more than two decimals or amounts above [max].
  static int? tryParsePeso(String raw, {int max = 1000000000}) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[₱,\s]'), '');
    final m = RegExp(r'^(\d{1,9})(?:\.(\d{0,2}))?$').firstMatch(cleaned);
    if (m == null) return null;
    final pesos = int.parse(m.group(1)!);
    final cents = int.parse((m.group(2) ?? '').padRight(2, '0'));
    final value = pesos * 100 + cents;
    return value > max ? null : value;
  }

  /// Plain editable text for a centavo amount, e.g. 2350 → "23.50".
  static String toInputText(int centavos) =>
      '${centavos ~/ 100}.${(centavos % 100).toString().padLeft(2, '0')}';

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
