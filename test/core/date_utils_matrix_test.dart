import 'package:classplan/core/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppDateUtils hourly greeting matrix', () {
    for (var h = 0; h < 24; h++) {
      final expected = h < 5
          ? 'Quiet hours'
          : (h < 12
                ? 'Good morning'
                : (h < 17
                      ? 'Good afternoon'
                      : (h < 21 ? 'Good evening' : 'Good night')));
      test('hour $h greets with "$expected"', () {
        expect(AppDateUtils.greetingForHour(h), expected);
      });
    }
  });

  group('AppDateUtils startOfWeek across all 7 days', () {
    for (var day = 14; day <= 20; day++) {
      test('2026-12-$day resolves to Monday 2026-12-14', () {
        final d = DateTime(2026, 12, day, 15, 45);
        expect(AppDateUtils.startOfWeek(d), DateTime(2026, 12, 14));
      });
    }
  });

  group('AppDateUtils countdown formatting matrix', () {
    final cases = <(Duration, String)>[
      (const Duration(seconds: -60), 'Now'),
      (Duration.zero, 'Now'),
      (const Duration(seconds: 1), '1s'),
      (const Duration(seconds: 59), '59s'),
      (const Duration(seconds: 60), '1m'),
      (const Duration(seconds: 61), '1m 01s'),
      (const Duration(minutes: 9, seconds: 5), '9m 05s'),
      (const Duration(minutes: 10, seconds: 30), '10m'),
      (const Duration(minutes: 59, seconds: 59), '59m'),
      (const Duration(hours: 1), '1h'),
      (const Duration(hours: 1, minutes: 5), '1h 5m'),
      (const Duration(hours: 23, minutes: 59), '23h 59m'),
      (const Duration(days: 1), '1d'),
      (const Duration(days: 3, hours: 7), '3d 7h'),
    ];
    for (final c in cases) {
      test('countdown ${c.$1} formats as "${c.$2}"', () {
        expect(AppDateUtils.formatCountdown(c.$1), c.$2);
      });
    }
  });
}
