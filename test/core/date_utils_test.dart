import 'package:classplan/core/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppDateUtils.greetingForHour', () {
    test('returns contextual greetings across full 24h range', () {
      expect(AppDateUtils.greetingForHour(0), 'Quiet hours');
      expect(AppDateUtils.greetingForHour(4), 'Quiet hours');
      expect(AppDateUtils.greetingForHour(5), 'Good morning');
      expect(AppDateUtils.greetingForHour(11), 'Good morning');
      expect(AppDateUtils.greetingForHour(12), 'Good afternoon');
      expect(AppDateUtils.greetingForHour(16), 'Good afternoon');
      expect(AppDateUtils.greetingForHour(17), 'Good evening');
      expect(AppDateUtils.greetingForHour(20), 'Good evening');
      expect(AppDateUtils.greetingForHour(21), 'Good night');
      expect(AppDateUtils.greetingForHour(23), 'Good night');
    });

    test('clamps out-of-range hour inputs safely', () {
      expect(AppDateUtils.greetingForHour(-5), 'Quiet hours');
      expect(AppDateUtils.greetingForHour(42), 'Good night');
    });
  });

  group('AppDateUtils date formatting', () {
    test('formatDayHeader formats weekday and short month', () {
      expect(
        AppDateUtils.formatDayHeader(DateTime(2026, 12, 19)),
        'Saturday, 19 Dec',
      );
      expect(
        AppDateUtils.formatDayHeader(DateTime(2026, 1, 5)),
        'Monday, 5 Jan',
      );
    });

    test('formatShortDate formats day and short month', () {
      expect(AppDateUtils.formatShortDate(DateTime(2026, 12, 19)), '19 Dec');
      expect(AppDateUtils.formatShortDate(DateTime(2026, 3, 2)), '2 Mar');
    });
  });

  group('AppDateUtils.formatCountdown', () {
    test('returns Now for zero or negative duration', () {
      expect(AppDateUtils.formatCountdown(Duration.zero), 'Now');
      expect(AppDateUtils.formatCountdown(const Duration(seconds: -5)), 'Now');
    });

    test('formats seconds only when under a minute', () {
      expect(AppDateUtils.formatCountdown(const Duration(seconds: 45)), '45s');
      expect(AppDateUtils.formatCountdown(const Duration(seconds: 1)), '1s');
    });

    test('formats minutes and seconds when under 10 minutes', () {
      expect(
        AppDateUtils.formatCountdown(const Duration(minutes: 4, seconds: 7)),
        '4m 07s',
      );
      expect(
        AppDateUtils.formatCountdown(const Duration(minutes: 9, seconds: 59)),
        '9m 59s',
      );
      expect(AppDateUtils.formatCountdown(const Duration(minutes: 5)), '5m');
    });

    test('formats whole minutes when 10 minutes or more', () {
      expect(
        AppDateUtils.formatCountdown(const Duration(minutes: 18, seconds: 40)),
        '18m',
      );
      expect(AppDateUtils.formatCountdown(const Duration(minutes: 59)), '59m');
    });

    test('formats hours and minutes cleanly', () {
      expect(AppDateUtils.formatCountdown(const Duration(hours: 2)), '2h');
      expect(
        AppDateUtils.formatCountdown(const Duration(hours: 2, minutes: 14)),
        '2h 14m',
      );
    });

    test('formats days and hours cleanly', () {
      expect(AppDateUtils.formatCountdown(const Duration(days: 1)), '1d');
      expect(
        AppDateUtils.formatCountdown(const Duration(days: 2, hours: 5)),
        '2d 5h',
      );
    });
  });

  group('AppDateUtils.formatLeadTime', () {
    test('formats lead times across options', () {
      expect(AppDateUtils.formatLeadTime(0), 'At start time');
      expect(AppDateUtils.formatLeadTime(-5), 'At start time');
      expect(AppDateUtils.formatLeadTime(10), '10 min before');
      expect(AppDateUtils.formatLeadTime(15), '15 min before');
      expect(AppDateUtils.formatLeadTime(60), '1 hour before');
      expect(AppDateUtils.formatLeadTime(120), '2 hours before');
    });
  });

  group('AppDateUtils calendar helpers', () {
    test('startOfWeek returns Monday midnight for any weekday', () {
      final wed = DateTime(2026, 12, 16, 14, 30);
      final sun = DateTime(2026, 12, 20, 23, 59);
      final mon = DateTime(2026, 12, 14, 0, 1);

      expect(AppDateUtils.startOfWeek(wed), DateTime(2026, 12, 14));
      expect(AppDateUtils.startOfWeek(sun), DateTime(2026, 12, 14));
      expect(AppDateUtils.startOfWeek(mon), DateTime(2026, 12, 14));
    });

    test('isSameDay ignores time-of-day components', () {
      expect(
        AppDateUtils.isSameDay(
          DateTime(2026, 12, 19, 0, 0),
          DateTime(2026, 12, 19, 23, 59),
        ),
        isTrue,
      );
      expect(
        AppDateUtils.isSameDay(
          DateTime(2026, 12, 19),
          DateTime(2026, 12, 20),
        ),
        isFalse,
      );
    });
  });
}
