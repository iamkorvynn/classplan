import 'package:classplan/core/constants/day_of_week.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DayOfWeek ISO values and labels', () {
    test('has exactly 7 values ordered Monday to Sunday', () {
      expect(DayOfWeek.values, [
        DayOfWeek.monday,
        DayOfWeek.tuesday,
        DayOfWeek.wednesday,
        DayOfWeek.thursday,
        DayOfWeek.friday,
        DayOfWeek.saturday,
        DayOfWeek.sunday,
      ]);
    });

    for (final entry in {
      DayOfWeek.monday: (1, 'Monday', 'Mon', 'M', false),
      DayOfWeek.tuesday: (2, 'Tuesday', 'Tue', 'T', false),
      DayOfWeek.wednesday: (3, 'Wednesday', 'Wed', 'W', false),
      DayOfWeek.thursday: (4, 'Thursday', 'Thu', 'T', false),
      DayOfWeek.friday: (5, 'Friday', 'Fri', 'F', false),
      DayOfWeek.saturday: (6, 'Saturday', 'Sat', 'S', true),
      DayOfWeek.sunday: (7, 'Sunday', 'Sun', 'S', true),
    }.entries) {
      test('${entry.key.name} metadata matches ISO standard', () {
        expect(entry.key.isoValue, entry.value.$1);
        expect(entry.key.fullName, entry.value.$2);
        expect(entry.key.shortName, entry.value.$3);
        expect(entry.key.initial, entry.value.$4);
        expect(entry.key.isWeekend, entry.value.$5);
      });
    }
  });

  group('DayOfWeek navigation', () {
    test('next wraps Sunday to Monday', () {
      expect(DayOfWeek.sunday.next, DayOfWeek.monday);
    });

    test('next advances Monday through Saturday', () {
      expect(DayOfWeek.monday.next, DayOfWeek.tuesday);
      expect(DayOfWeek.tuesday.next, DayOfWeek.wednesday);
      expect(DayOfWeek.wednesday.next, DayOfWeek.thursday);
      expect(DayOfWeek.thursday.next, DayOfWeek.friday);
      expect(DayOfWeek.friday.next, DayOfWeek.saturday);
      expect(DayOfWeek.saturday.next, DayOfWeek.sunday);
    });

    test('previous wraps Monday to Sunday', () {
      expect(DayOfWeek.monday.previous, DayOfWeek.sunday);
    });

    test('previous decrements Sunday through Tuesday', () {
      expect(DayOfWeek.sunday.previous, DayOfWeek.saturday);
      expect(DayOfWeek.saturday.previous, DayOfWeek.friday);
      expect(DayOfWeek.friday.previous, DayOfWeek.thursday);
      expect(DayOfWeek.thursday.previous, DayOfWeek.wednesday);
      expect(DayOfWeek.wednesday.previous, DayOfWeek.tuesday);
      expect(DayOfWeek.tuesday.previous, DayOfWeek.monday);
    });

    test('daysUntil computes forward modular distance', () {
      expect(DayOfWeek.monday.daysUntil(DayOfWeek.monday), 0);
      expect(DayOfWeek.monday.daysUntil(DayOfWeek.wednesday), 2);
      expect(DayOfWeek.friday.daysUntil(DayOfWeek.monday), 3);
      expect(DayOfWeek.sunday.daysUntil(DayOfWeek.saturday), 6);
      expect(DayOfWeek.saturday.daysUntil(DayOfWeek.sunday), 1);
    });
  });

  group('DayOfWeek factory helpers', () {
    test('fromIso resolves 1..7 accurately', () {
      for (var i = 1; i <= 7; i++) {
        expect(DayOfWeek.fromIso(i).isoValue, i);
      }
    });

    test('fromIso throws ArgumentError for invalid integers', () {
      expect(() => DayOfWeek.fromIso(0), throwsArgumentError);
      expect(() => DayOfWeek.fromIso(-1), throwsArgumentError);
      expect(() => DayOfWeek.fromIso(8), throwsArgumentError);
      expect(() => DayOfWeek.fromIso(99), throwsArgumentError);
    });

    test('fromDateTime maps calendar dates to expected weekday', () {
      expect(DayOfWeek.fromDateTime(DateTime(2026, 12, 14)), DayOfWeek.monday);
      expect(DayOfWeek.fromDateTime(DateTime(2026, 12, 16)), DayOfWeek.wednesday);
      expect(DayOfWeek.fromDateTime(DateTime(2026, 12, 19)), DayOfWeek.saturday);
      expect(DayOfWeek.fromDateTime(DateTime(2026, 12, 20)), DayOfWeek.sunday);
    });

    test('orderedFrom defaults to Monday start', () {
      expect(DayOfWeek.orderedFrom(), DayOfWeek.values);
    });

    test('orderedFrom rotates week starting at Sunday', () {
      expect(DayOfWeek.orderedFrom(DayOfWeek.sunday), [
        DayOfWeek.sunday,
        DayOfWeek.monday,
        DayOfWeek.tuesday,
        DayOfWeek.wednesday,
        DayOfWeek.thursday,
        DayOfWeek.friday,
        DayOfWeek.saturday,
      ]);
    });

    test('orderedFrom rotates week starting at Wednesday', () {
      final rotated = DayOfWeek.orderedFrom(DayOfWeek.wednesday);
      expect(rotated.first, DayOfWeek.wednesday);
      expect(rotated.last, DayOfWeek.tuesday);
      expect(rotated.length, 7);
    });
  });
}
