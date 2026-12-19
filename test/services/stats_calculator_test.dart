import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/services/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('StatsCalculator', () {
    test('returns empty WeeklyStats when no sessions exist', () {
      final stats = StatsCalculator.compute(const []);
      expect(stats.isEmpty, isTrue);
      expect(stats.totalClasses, 0);
      expect(stats.totalMinutes, 0);
      expect(stats.totalHours, 0.0);
      expect(stats.uniqueSubjects, 0);
      expect(stats.freeDays, 7);
      expect(stats.dayLoads.length, 7);
      expect(stats.busiestDay, isNull);
      expect(stats.busiestDayByTime, isNull);
      expect(stats.earliestStartMinutes, isNull);
      expect(stats.latestEndMinutes, isNull);
    });

    test('computes totals, unique subjects, free days, and window accurately', () {
      final stats = StatsCalculator.compute([
        makeSession(id: 1, subject: 'Math', day: DayOfWeek.monday, start: 8 * 60, end: 9 * 60),
        makeSession(id: 2, subject: 'math', day: DayOfWeek.wednesday, start: 10 * 60, end: 11 * 60 + 30),
        makeSession(id: 3, subject: 'Physics', day: DayOfWeek.monday, start: 14 * 60, end: 16 * 60),
        makeSession(id: 4, subject: 'Art', day: DayOfWeek.friday, start: 18 * 60, end: 19 * 60),
      ]);
      expect(stats.isEmpty, isFalse);
      expect(stats.totalClasses, 4);
      expect(stats.totalMinutes, 60 + 90 + 120 + 60);
      expect(stats.totalHours, 5.5);
      expect(stats.uniqueSubjects, 3);
      expect(stats.freeDays, 4);
      expect(stats.earliestStartMinutes, 8 * 60);
      expect(stats.latestEndMinutes, 19 * 60);
      expect(stats.averageClassMinutes, 83);
      expect(stats.clashCount, 0);
    });

    test('identifies busiestDay by count and busiestDayByTime independently', () {
      final stats = StatsCalculator.compute([
        makeSession(id: 1, day: DayOfWeek.monday, start: 9 * 60, end: 9 * 60 + 30),
        makeSession(id: 2, day: DayOfWeek.monday, start: 10 * 60, end: 10 * 60 + 30),
        makeSession(id: 3, day: DayOfWeek.tuesday, start: 9 * 60, end: 12 * 60),
      ]);
      expect(stats.busiestDay?.day, DayOfWeek.monday);
      expect(stats.busiestDay?.classCount, 2);
      expect(stats.busiestDayByTime?.day, DayOfWeek.tuesday);
      expect(stats.busiestDayByTime?.totalMinutes, 180);
    });

    test('breaks down Morning, Afternoon, and Evening buckets', () {
      final stats = StatsCalculator.compute([
        makeSession(id: 1, start: 9 * 60, end: 10 * 60),
        makeSession(id: 2, start: 11 * 60 + 59, end: 13 * 60),
        makeSession(id: 3, start: 12 * 60, end: 13 * 60),
        makeSession(id: 4, start: 17 * 60, end: 18 * 60),
      ]);
      expect(stats.timeBuckets.length, 3);
      expect(stats.timeBuckets[0].label, 'Morning');
      expect(stats.timeBuckets[0].classCount, 2);
      expect(stats.timeBuckets[0].fraction, 0.5);
      expect(stats.timeBuckets[1].label, 'Afternoon');
      expect(stats.timeBuckets[1].classCount, 1);
      expect(stats.timeBuckets[1].fraction, 0.25);
      expect(stats.timeBuckets[2].label, 'Evening');
      expect(stats.timeBuckets[2].classCount, 1);
      expect(stats.timeBuckets[2].fraction, 0.25);
    });

    test('sorts subjectLoads descending by totalMinutes and counts clashes per day', () {
      final stats = StatsCalculator.compute([
        makeSession(id: 1, subject: 'Short', day: DayOfWeek.monday, start: 9 * 60, end: 10 * 60),
        makeSession(id: 2, subject: 'Long', day: DayOfWeek.monday, start: 9 * 60 + 30, end: 12 * 60),
        makeSession(id: 3, subject: 'Medium', day: DayOfWeek.tuesday, start: 10 * 60, end: 12 * 60),
      ]);
      expect(stats.clashCount, 1);
      expect(stats.dayLoads.first.clashCount, 1);
      expect(stats.subjectLoads.map((s) => s.subject), ['Long', 'Medium', 'Short']);
      final fractionSum = stats.subjectLoads.fold<double>(0, (a, b) => a + b.fraction);
      expect(fractionSum, closeTo(1.0, 0.001));
    });
  });
}
