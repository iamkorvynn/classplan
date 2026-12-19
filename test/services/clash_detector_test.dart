import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/services/clash_detector.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('ClashDetector.detectAll', () {
    test('returns empty report for empty or non-overlapping schedule', () {
      expect(ClashDetector.detectAll(const []).hasClashes, isFalse);

      final report = ClashDetector.detectAll([
        makeSession(id: 1, day: DayOfWeek.monday, start: 540, end: 600),
        makeSession(id: 2, day: DayOfWeek.monday, start: 600, end: 660),
        makeSession(id: 3, day: DayOfWeek.tuesday, start: 540, end: 600),
      ]);
      expect(report.hasClashes, isFalse);
      expect(report.clashCount, 0);
      expect(report.clashingSessionIds, isEmpty);
      expect(report.clashingDays, isEmpty);
    });

    test('detects single overlapping pair and exact overlap minutes', () {
      final report = ClashDetector.detectAll([
        makeSession(id: 1, subject: 'Math', start: 540, end: 630),
        makeSession(id: 2, subject: 'Bio', start: 600, end: 690),
      ]);
      expect(report.clashCount, 1);
      expect(report.pairs.first.overlapMinutes, 30);
      expect(report.clashingSessionIds, {1, 2});
      expect(report.clashingDays, {DayOfWeek.monday});
    });

    test('detects all 3 pairwise clashes for a triple overlap', () {
      final report = ClashDetector.detectAll([
        makeSession(id: 1, start: 540, end: 720),
        makeSession(id: 2, start: 570, end: 690),
        makeSession(id: 3, start: 600, end: 660),
      ]);
      expect(report.clashCount, 3);
      expect(report.clashingSessionIds, {1, 2, 3});
    });

    test('separates clashes per weekday independently', () {
      final report = ClashDetector.detectAll([
        makeSession(id: 1, day: DayOfWeek.monday, start: 540, end: 630),
        makeSession(id: 2, day: DayOfWeek.monday, start: 600, end: 660),
        makeSession(id: 3, day: DayOfWeek.wednesday, start: 700, end: 790),
        makeSession(id: 4, day: DayOfWeek.wednesday, start: 750, end: 810),
        makeSession(id: 5, day: DayOfWeek.friday, start: 540, end: 600),
      ]);
      expect(report.clashCount, 2);
      expect(report.clashingDays, {DayOfWeek.monday, DayOfWeek.wednesday});
      expect(report.clashesForDay(DayOfWeek.monday).length, 1);
      expect(report.clashesForDay(DayOfWeek.wednesday).length, 1);
      expect(report.clashesForDay(DayOfWeek.friday), isEmpty);
    });
  });

  group('ClashDetector.findConflicts', () {
    final existing = [
      makeSession(id: 1, subject: 'Chem', day: DayOfWeek.tuesday, start: 540, end: 600),
      makeSession(id: 2, subject: 'Lab', day: DayOfWeek.tuesday, start: 630, end: 720),
      makeSession(id: 3, subject: 'Art', day: DayOfWeek.wednesday, start: 540, end: 660),
    ];

    test('returns empty for invalid reversed range', () {
      expect(
        ClashDetector.findConflicts(
          existing: existing,
          dayOfWeek: DayOfWeek.tuesday,
          startMinutes: 600,
          endMinutes: 540,
        ),
        isEmpty,
      );
    });

    test('finds sorted conflicts on target day only', () {
      final conflicts = ClashDetector.findConflicts(
        existing: existing,
        dayOfWeek: DayOfWeek.tuesday,
        startMinutes: 570,
        endMinutes: 660,
      );
      expect(conflicts.map((s) => s.id), [1, 2]);
    });

    test('ignoreId prevents self-conflict while editing', () {
      final conflicts = ClashDetector.findConflicts(
        existing: existing,
        dayOfWeek: DayOfWeek.tuesday,
        startMinutes: 540,
        endMinutes: 600,
        ignoreId: 1,
      );
      expect(conflicts, isEmpty);
    });
  });

  group('ClashDetector.assignColumns', () {
    test('returns empty map for empty input', () {
      expect(ClashDetector.assignColumns(const []), isEmpty);
    });

    test('assigns single column when sessions do not overlap', () {
      final a = makeSession(id: 1, start: 540, end: 600);
      final b = makeSession(id: 2, start: 600, end: 660);
      final map = ClashDetector.assignColumns([a, b]);
      expect(map[a], (0, 1));
      expect(map[b], (0, 1));
    });

    test('places overlapping pair side-by-side in 2 columns', () {
      final a = makeSession(id: 1, start: 540, end: 630);
      final b = makeSession(id: 2, start: 600, end: 690);
      final map = ClashDetector.assignColumns([a, b]);
      expect(map[a]?.$2, 2);
      expect(map[b]?.$2, 2);
      expect(map[a]?.$1, isNot(map[b]?.$1));
    });

    test('reuses freed column inside a chain overlap cluster', () {
      final a = makeSession(id: 1, start: 540, end: 660);
      final b = makeSession(id: 2, start: 570, end: 600);
      final c = makeSession(id: 3, start: 600, end: 640);
      final map = ClashDetector.assignColumns([a, b, c]);
      expect(map[a], (0, 2));
      expect(map[b], (1, 2));
      expect(map[c], (1, 2));
    });

    test('uses 3 columns for simultaneous triple overlap', () {
      final a = makeSession(id: 1, start: 540, end: 660);
      final b = makeSession(id: 2, start: 540, end: 630);
      final c = makeSession(id: 3, start: 540, end: 600);
      final map = ClashDetector.assignColumns([a, b, c]);
      expect(map[a]?.$2, 3);
      expect(map[b]?.$2, 3);
      expect(map[c]?.$2, 3);
      expect({map[a]?.$1, map[b]?.$1, map[c]?.$1}, {0, 1, 2});
    });
  });
}
