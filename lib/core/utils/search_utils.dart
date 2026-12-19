/// Pure text normalization and matching helpers for class/subject search.
abstract final class SearchUtils {
  /// Normalizes a search query by trimming, lowercasing, and collapsing spaces.
  static String normalize(String input) {
    return input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Returns true if [query] is blank or all whitespace-separated tokens appear
  /// somewhere across the combined [fields].
  static bool matchesAllTokens(String query, Iterable<String> fields) {
    final normalizedQuery = normalize(query);
    if (normalizedQuery.isEmpty) return true;

    final haystack = fields.map((f) => f.toLowerCase()).join(' ');
    final tokens = normalizedQuery.split(' ');
    for (final token in tokens) {
      if (!haystack.contains(token)) return false;
    }
    return true;
  }

  /// Finds case-insensitive non-overlapping match ranges of [query] in [text].
  static List<(int start, int end)> findMatchRanges(String text, String query) {
    final normalizedQuery = normalize(query);
    if (normalizedQuery.isEmpty || text.isEmpty) return const [];

    final lowerText = text.toLowerCase();
    final ranges = <(int, int)>[];
    var searchStart = 0;

    while (searchStart < lowerText.length) {
      final index = lowerText.indexOf(normalizedQuery, searchStart);
      if (index == -1) break;
      ranges.add((index, index + normalizedQuery.length));
      searchStart = index + normalizedQuery.length;
    }
    return ranges;
  }
}
