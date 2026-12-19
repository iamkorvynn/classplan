import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/models/subject_summary.dart';
import 'package:classplan/data/services/subject_aggregator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  final sessions = [
    makeSession(
      id: 1,
      subject: 'Algorithms',
      teacher: 'Dr. Rao',
      room: 'A-101',
      day: DayOfWeek.monday,
      start: 540,
      end: 600,
    ),
    makeSession(
      id: 2,
      subject: 'algorithms',
      teacher: 'Prof. Mehta',
      room: 'A-102',
      day: DayOfWeek.wednesday,
      start: 600,
      end: 690,
    ),
    makeSession(
      id: 3,
      subject: 'Databases',
      teacher: 'Dr. Nair',
      room: 'B-202',
      day: DayOfWeek.monday,
      start: 570,
      end: 660,
    ),
    makeSession(
      id: 4,
      subject: 'Ethics',
      teacher: 'Dr. Bose',
      room: '',
      day: DayOfWeek.friday,
      start: 720,
      end: 780,
    ),
  ];

  group('SubjectAggregator.aggregate', () {
    test('returns empty list for empty sessions', () {
      expect(SubjectAggregator.aggregate(const []), isEmpty);
    });

    test('groups subjects case-insensitively and collects metadata', () {
      final summaries = SubjectAggregator.aggregate(sessions);
      expect(summaries.length, 3);
      final algo = summaries.firstWhere((s) => s.key == 'algorithms');
      expect(algo.classCount, 2);
      expect(algo.totalMinutes, 150);
      expect(algo.weeklyHours, 2.5);
      expect(algo.teachers, ['Dr. Rao', 'Prof. Mehta']);
      expect(algo.rooms, ['A-101', 'A-102']);
      expect(algo.days, [DayOfWeek.monday, DayOfWeek.wednesday]);
      expect(algo.hasClash, isTrue);

      final ethics = summaries.firstWhere((s) => s.key == 'ethics');
      expect(ethics.hasClash, isFalse);
      expect(ethics.rooms, isEmpty);
    });
  });

  group('SubjectAggregator.filterAndSort', () {
    final summaries = SubjectAggregator.aggregate(sessions);

    test('filters by query across name, teacher, room, and day', () {
      expect(
        SubjectAggregator.filterAndSort(summaries, query: 'mehta').map((s) => s.key),
        ['algorithms'],
      );
      expect(
        SubjectAggregator.filterAndSort(summaries, query: 'b-202').map((s) => s.key),
        ['databases'],
      );
      expect(
        SubjectAggregator.filterAndSort(summaries, query: 'friday').map((s) => s.key),
        ['ethics'],
      );
    });

    test('filters by onlyWithClashes and dayFilter', () {
      expect(
        SubjectAggregator.filterAndSort(summaries, onlyWithClashes: true)
            .map((s) => s.key)
            .toSet(),
        {'algorithms', 'databases'},
      );
      expect(
        SubjectAggregator.filterAndSort(summaries, dayFilter: DayOfWeek.wednesday)
            .map((s) => s.key),
        ['algorithms'],
      );
    });

    test('sorts by nameAsc, nameDesc, mostClasses, and mostHours', () {
      expect(
        SubjectAggregator.filterAndSort(summaries, sort: SubjectSortOption.nameAsc)
            .map((s) => s.key),
        ['algorithms', 'databases', 'ethics'],
      );
      expect(
        SubjectAggregator.filterAndSort(summaries, sort: SubjectSortOption.nameDesc)
            .map((s) => s.key),
        ['ethics', 'databases', 'algorithms'],
      );
      expect(
        SubjectAggregator.filterAndSort(summaries, sort: SubjectSortOption.mostClasses)
            .first
            .key,
        'algorithms',
      );
      expect(
        SubjectAggregator.filterAndSort(summaries, sort: SubjectSortOption.mostHours)
            .map((s) => s.key),
        ['algorithms', 'databases', 'ethics'],
      );
    });
  });
}
