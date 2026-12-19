import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/services/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('StatsCalculator bucket boundaries', () {
    final cases = <(int, String)>[
      (0, 'Morning'),
      (6 * 60, 'Morning'),
      (11 * 60 + 59, 'Morning'),
      (12 * 60, 'Afternoon'),
      (14 * 60 + 30, 'Afternoon'),
      (16 * 60 + 59, 'Afternoon'),
      (17 * 60, 'Evening'),
      (20 * 60, 'Evening'),
      (23 * 60, 'Evening'),
    ];
    for (final c in cases) {
      test('start minute ${c.$1} maps to ${c.$2} bucket', () {
        final stats = StatsCalculator.compute([
          makeSession(id: 1, start: c.$1, end: (c.$1 + 60).clamp(1, 1440)),
        ]);
        final matched = stats.timeBuckets.singleWhere((b) => b.classCount == 1);
        expect(matched.label, c.$2);
        expect(matched.fraction, 1.0);
      });
    }
  });

  group('StatsCalculator freeDays invariant', () {
    for (var usedDays = 1; usedDays <= 7; usedDays++) {
      test('$usedDays active days yield ${7 - usedDays} free days', () {
        final sessions = [
          for (var i = 0; i < usedDays; i++)
            makeSession(id: i + 1, day: DayOfWeek.values[i]),
        ];
        final stats = StatsCalculator.compute(sessions);
        expect(stats.freeDays, 7 - usedDays);
        expect(stats.totalClasses, usedDays);
      });
    }
  });

  group('StatsCalculator tie-breaking', () {
    test('equal class counts break busiestDay tie by totalMinutes', () {
      final stats = StatsCalculator.compute([
        makeSession(id: 1, day: DayOfWeek.monday, start: 540, end: 600),
        makeSession(id: 2, day: DayOfWeek.tuesday, start: 540, end: 660),
      ]);
      expect(stats.busiestDay?.day, DayOfWeek.tuesday);
      expect(stats.busiestDayByTime?.day, DayOfWeek.tuesday);
    });
  });
}
