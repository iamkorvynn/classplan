import 'package:classplan/core/constants/day_of_week.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DayOfWeek exhaustive invariants', () {
    for (final day in DayOfWeek.values) {
      test('${day.fullName} roundtrips through fromIso and next/previous', () {
        expect(DayOfWeek.fromIso(day.isoValue), day);
        expect(day.next.previous, day);
        expect(day.previous.next, day);
      });

      test('${day.fullName} has non-empty labels and single-char initial', () {
        expect(day.fullName.length, greaterThanOrEqualTo(6));
        expect(day.shortName.length, 3);
        expect(day.initial.length, 1);
      });

      test('${day.fullName} orderedFrom contains all 7 unique days starting at itself', () {
        final ordered = DayOfWeek.orderedFrom(day);
        expect(ordered.length, 7);
        expect(ordered.toSet().length, 7);
        expect(ordered.first, day);
      });
    }

    for (final a in DayOfWeek.values) {
      for (final b in DayOfWeek.values) {
        test('daysUntil ${a.shortName}->${b.shortName} is in 0..6 and additive', () {
          final dist = a.daysUntil(b);
          expect(dist, inInclusiveRange(0, 6));
          var stepped = a;
          for (var i = 0; i < dist; i++) {
            stepped = stepped.next;
          }
          expect(stepped, b);
        });
      }
    }
  });
}
