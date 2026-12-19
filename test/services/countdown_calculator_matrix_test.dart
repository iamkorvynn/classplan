import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/models/countdown_state.dart';
import 'package:classplan/data/services/countdown_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('CountdownCalculator minute-by-minute class transitions', () {
    final session = makeSession(
      id: 1,
      subject: 'Seminar',
      day: DayOfWeek.saturday,
      start: 10 * 60,
      end: 11 * 60,
    );

    final samples = <(int, int, CountdownStatus)>[
      (9, 0, CountdownStatus.upcomingToday),
      (9, 59, CountdownStatus.upcomingToday),
      (10, 0, CountdownStatus.inProgress),
      (10, 15, CountdownStatus.inProgress),
      (10, 30, CountdownStatus.inProgress),
      (10, 59, CountdownStatus.inProgress),
      (11, 0, CountdownStatus.allDoneToday),
      (15, 30, CountdownStatus.allDoneToday),
      (23, 59, CountdownStatus.allDoneToday),
    ];

    for (final s in samples) {
      test('Saturday ${s.$1}:${s.$2.toString().padLeft(2, '0')} -> ${s.$3.name}', () {
        final state = CountdownCalculator.compute(
          sessions: [session],
          now: DateTime(2026, 12, 19, s.$1, s.$2),
        );
        expect(state.status, s.$3);
        expect(state.session, session);
        expect(state.elapsedFraction, inInclusiveRange(0.0, 1.0));
      });
    }
  });

  group('CountdownCalculator multi-day wrap matrix', () {
    for (var offset = 1; offset <= 6; offset++) {
      test('finds next session $offset days ahead cleanly', () {
        final target = DateTime(2026, 12, 19).add(Duration(days: offset));
        final session = makeSession(
          id: offset,
          subject: 'Day $offset',
          day: DayOfWeek.fromDateTime(target),
          start: 9 * 60,
          end: 10 * 60,
        );
        final state = CountdownCalculator.compute(
          sessions: [session],
          now: DateTime(2026, 12, 19, 10, 0),
        );
        expect(state.status, CountdownStatus.upcomingLater);
        expect(state.daysAway, offset);
      });
    }
  });
}
