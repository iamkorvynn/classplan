import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/models/countdown_state.dart';
import 'package:classplan/data/services/countdown_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  // Wednesday, 16 Dec 2026
  DateTime wedAt(int h, int m, [int s = 0]) => DateTime(2026, 12, 16, h, m, s);

  group('CountdownCalculator', () {
    test('returns empty state when schedule is empty', () {
      final state = CountdownCalculator.compute(
        sessions: const [],
        now: wedAt(10, 0),
      );
      expect(state.status, CountdownStatus.empty);
      expect(state.session, isNull);
    });

    test('detects inProgress class with elapsed fraction and remaining duration', () {
      final active = makeSession(
        id: 1,
        subject: 'Databases',
        day: DayOfWeek.wednesday,
        start: 10 * 60,
        end: 11 * 60,
      );
      final later = makeSession(
        id: 2,
        subject: 'AI',
        day: DayOfWeek.wednesday,
        start: 13 * 60,
        end: 14 * 60,
      );
      final state = CountdownCalculator.compute(
        sessions: [active, later],
        now: wedAt(10, 30),
      );
      expect(state.status, CountdownStatus.inProgress);
      expect(state.session, active);
      expect(state.nextSession, later);
      expect(state.remaining, const Duration(minutes: 30));
      expect(state.elapsedFraction, closeTo(0.5, 0.001));
    });

    test('detects upcomingToday within 2-hour lead window with progress', () {
      final next = makeSession(
        id: 1,
        subject: 'Compilers',
        day: DayOfWeek.wednesday,
        start: 11 * 60,
        end: 12 * 60,
      );
      final state = CountdownCalculator.compute(
        sessions: [next],
        now: wedAt(10, 0),
      );
      expect(state.status, CountdownStatus.upcomingToday);
      expect(state.session, next);
      expect(state.remaining, const Duration(hours: 1));
      expect(state.elapsedFraction, closeTo(0.5, 0.01));
    });

    test('floors progress at 0.08 when upcomingToday is more than 2 hours away', () {
      final next = makeSession(
        id: 1,
        subject: 'Late Lab',
        day: DayOfWeek.wednesday,
        start: 18 * 60,
        end: 19 * 60,
      );
      final state = CountdownCalculator.compute(
        sessions: [next],
        now: wedAt(9, 0),
      );
      expect(state.status, CountdownStatus.upcomingToday);
      expect(state.elapsedFraction, 0.08);
      expect(state.remaining, const Duration(hours: 9));
    });

    test('returns allDoneToday pointing to next class later in the week', () {
      final doneToday = makeSession(
        id: 1,
        subject: 'Morning Yoga',
        day: DayOfWeek.wednesday,
        start: 8 * 60,
        end: 9 * 60,
      );
      final friClass = makeSession(
        id: 2,
        subject: 'Physics',
        day: DayOfWeek.friday,
        start: 9 * 60,
        end: 10 * 60,
      );
      final state = CountdownCalculator.compute(
        sessions: [doneToday, friClass],
        now: wedAt(12, 0),
      );
      expect(state.status, CountdownStatus.allDoneToday);
      expect(state.session, friClass);
      expect(state.daysAway, 2);
      expect(state.elapsedFraction, 1.0);
      expect(state.remaining, const Duration(hours: 45));
    });

    test('returns upcomingLater when today has zero classes', () {
      final thuClass = makeSession(
        id: 1,
        subject: 'Graphics',
        day: DayOfWeek.thursday,
        start: 10 * 60,
        end: 11 * 60,
      );
      final state = CountdownCalculator.compute(
        sessions: [thuClass],
        now: wedAt(18, 0),
      );
      expect(state.status, CountdownStatus.upcomingLater);
      expect(state.session, thuClass);
      expect(state.daysAway, 1);
      expect(state.elapsedFraction, 0.0);
      expect(state.remaining, const Duration(hours: 16));
    });

    test('wraps around week boundary when only earlier weekday has classes', () {
      final monClass = makeSession(
        id: 1,
        subject: 'Literature',
        day: DayOfWeek.monday,
        start: 9 * 60,
        end: 10 * 60,
      );
      final state = CountdownCalculator.compute(
        sessions: [monClass],
        now: wedAt(10, 0),
      );
      expect(state.status, CountdownStatus.upcomingLater);
      expect(state.session, monClass);
      expect(state.daysAway, 5);
    });
  });
}
