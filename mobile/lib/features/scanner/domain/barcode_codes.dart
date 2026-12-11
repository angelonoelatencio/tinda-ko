/// Barcode text rules.
///
/// Codes are stored exactly as entered/scanned (trimmed), so leading zeros
/// are kept. The only equivalence recognized is UPC-A (12 digits) ↔ the same
/// code as EAN-13 with a leading `0` (13 digits): many scanners report one
/// or the other for the same printed barcode. Both forms are checked for
/// uniqueness and lookup, so one physical barcode never maps to two items.
///
/// UPC-E (8 digits) is not expanded: an 8-digit value may also be an EAN-8,
/// and guessing would risk matching the wrong product. EAN-8 and Code 128
/// match exactly.
abstract final class BarcodeCodes {
  static final _digits = RegExp(r'^\d+$');

  /// Trimmed code, or null when blank.
  static String? normalize(String? raw) {
    final t = raw?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  /// The code itself plus its equivalent form, if any.
  static List<String> forms(String code) {
    if (!_digits.hasMatch(code)) return [code];
    if (code.length == 12) return [code, '0$code'];
    if (code.length == 13 && code.startsWith('0')) {
      return [code, code.substring(1)];
    }
    return [code];
  }
}
