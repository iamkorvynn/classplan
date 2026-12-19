import 'package:classplan/core/utils/search_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SearchUtils.normalize', () {
    test('trims, lowercases, and collapses whitespace', () {
      expect(SearchUtils.normalize('  Hello   World \t '), 'hello world');
      expect(SearchUtils.normalize(''), '');
      expect(SearchUtils.normalize('   '), '');
      expect(SearchUtils.normalize('CHEM 101'), 'chem 101');
    });
  });

  group('SearchUtils.matchesAllTokens', () {
    final fields = ['Organic Chemistry', 'Dr. Patel', 'Lab C4', 'Monday'];

    test('returns true for blank or whitespace query', () {
      expect(SearchUtils.matchesAllTokens('', fields), isTrue);
      expect(SearchUtils.matchesAllTokens('   ', fields), isTrue);
    });

    test('matches single token case-insensitively', () {
      expect(SearchUtils.matchesAllTokens('chem', fields), isTrue);
      expect(SearchUtils.matchesAllTokens('PATEL', fields), isTrue);
      expect(SearchUtils.matchesAllTokens('c4', fields), isTrue);
    });

    test('matches multiple tokens across different fields', () {
      expect(SearchUtils.matchesAllTokens('patel c4 mon', fields), isTrue);
      expect(SearchUtils.matchesAllTokens('organic monday', fields), isTrue);
    });

    test('returns false if any token is missing', () {
      expect(SearchUtils.matchesAllTokens('organic physics', fields), isFalse);
      expect(SearchUtils.matchesAllTokens('room99', fields), isFalse);
    });

    test('handles empty fields iterable safely', () {
      expect(SearchUtils.matchesAllTokens('', const []), isTrue);
      expect(SearchUtils.matchesAllTokens('math', const []), isFalse);
    });
  });

  group('SearchUtils.findMatchRanges', () {
    test('returns empty list for blank query or empty text', () {
      expect(SearchUtils.findMatchRanges('Physics', ''), isEmpty);
      expect(SearchUtils.findMatchRanges('', 'phy'), isEmpty);
      expect(SearchUtils.findMatchRanges('Physics', '   '), isEmpty);
    });

    test('finds single case-insensitive range', () {
      expect(
        SearchUtils.findMatchRanges('Linear Algebra', 'algebra'),
        [(7, 14)],
      );
    });

    test('finds multiple non-overlapping ranges', () {
      expect(
        SearchUtils.findMatchRanges('Lab A and lab B and LAB C', 'lab'),
        [(0, 3), (10, 13), (20, 23)],
      );
    });

    test('returns empty when substring absent', () {
      expect(SearchUtils.findMatchRanges('Linear Algebra', 'chem'), isEmpty);
    });

    test('handles repeated overlapping pattern non-overlappingly', () {
      expect(SearchUtils.findMatchRanges('aaaa', 'aa'), [(0, 2), (2, 4)]);
    });
  });
}
