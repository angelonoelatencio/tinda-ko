/// Search-key folding shared by stored keys and typed queries.
///
/// Lower-cases (Unicode-aware via Dart), strips common Latin diacritics
/// (ñ→n, é→e, …), and collapses whitespace. Stored in
/// `products.search_text`; queries are folded the same way, so "MANTIKA",
/// "mantika" and "Mántika" match each other.
abstract final class SearchText {
  static const _fold = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'ã': 'a',
    'å': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'ö': 'o',
    'õ': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ñ': 'n',
    'ç': 'c',
    'ý': 'y',
    'ÿ': 'y',
  };
  static final _spaces = RegExp(r'\s+');

  /// Folds one piece of text.
  static String normalize(String input) {
    final lower = input.toLowerCase();
    final out = StringBuffer();
    for (final rune in lower.runes) {
      final ch = String.fromCharCode(rune);
      out.write(_fold[ch] ?? ch);
    }
    return out.toString().trim().replaceAll(_spaces, ' ');
  }

  /// Builds the stored key from several fields; NULL/blank parts skipped.
  /// Fields are separated by ` | ` so a query cannot match across fields
  /// unless it contains that separator.
  static String buildKey(Iterable<String?> parts) => parts
      .whereType<String>()
      .map(normalize)
      .where((p) => p.isNotEmpty)
      .join(' | ');
}
