import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/models/clash_info.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  final a = makeSession(id: 1, subject: 'Math', day: DayOfWeek.monday, start: 540, end: 600);
  final b = makeSession(id: 2, subject: 'Physics', day: DayOfWeek.monday, start: 570, end: 630);
  final c = makeSession(id: 3, subject: 'Art', day: DayOfWeek.tuesday, start: 600, end: 660);

  group('ClashPair', () {
    test('exposes day and otherThan symmetrically', () {
      final pair = ClashPair(first: a, second: b, overlapMinutes: 30);
      expect(pair.day, DayOfWeek.monday);
      expect(pair.otherThan(a), b);
      expect(pair.otherThan(b), a);
      expect(pair.otherThan(c), isNull);
    });
  });

  group('ClashReport', () {
    test('empty report has no clashes', () {
      expect(ClashReport.empty.hasClashes, isFalse);
      expect(ClashReport.empty.clashCount, 0);
      expect(ClashReport.empty.isSessionClashing(a), isFalse);
      expect(ClashReport.empty.clashesForDay(DayOfWeek.monday), isEmpty);
      expect(ClashReport.empty.conflictsWith(a), isEmpty);
    });

    test('identifies clashing sessions, days, and conflict partners', () {
      final report = ClashReport(
        pairs: [ClashPair(first: a, second: b, overlapMinutes: 30)],
        clashingSessionIds: const {1, 2},
        clashingDays: const {DayOfWeek.monday},
      );
      expect(report.hasClashes, isTrue);
      expect(report.clashCount, 1);
      expect(report.isSessionClashing(a), isTrue);
      expect(report.isSessionClashing(b), isTrue);
      expect(report.isSessionClashing(c), isFalse);
      expect(report.clashesForDay(DayOfWeek.monday).length, 1);
      expect(report.clashesForDay(DayOfWeek.tuesday), isEmpty);
      expect(report.conflictsWith(a), [b]);
      expect(report.conflictsWith(b), [a]);
      expect(report.conflictsWith(c), isEmpty);
    });

    test('isSessionClashing works for unsaved sessions without id', () {
      final u1 = makeSession(subject: 'X', start: 540, end: 600);
      final u2 = makeSession(subject: 'Y', start: 570, end: 630);
      final report = ClashReport(
        pairs: [ClashPair(first: u1, second: u2, overlapMinutes: 30)],
        clashingSessionIds: const {},
        clashingDays: const {DayOfWeek.monday},
      );
      expect(report.isSessionClashing(u1), isTrue);
      expect(report.isSessionClashing(u2), isTrue);
      expect(report.isSessionClashing(c), isFalse);
    });
  });
}
