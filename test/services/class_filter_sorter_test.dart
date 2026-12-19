import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/models/subject_summary.dart';
import 'package:classplan/data/services/class_filter_sorter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  final list = [
    makeSession(
      id: 1,
      subject: 'Zoology',
      teacher: 'Dr. Roy',
      room: 'Lab 1',
      day: DayOfWeek.wednesday,
      start: 600,
      end: 660,
      notes: 'Bring microscope',
    ),
    makeSession(
      id: 2,
      subject: 'Algebra',
      teacher: 'Prof. Sen',
      room: 'R-204',
      day: DayOfWeek.monday,
      start: 540,
      end: 660,
    ),
    makeSession(
      id: 3,
      subject: 'Art Studio',
      teacher: 'Ms. Das',
      room: 'Studio 2',
      day: DayOfWeek.monday,
      start: 600,
      end: 690,
    ),
  ];

  group('ClassFilterSorter.filterAndSort', () {
    test('default sort orders chronologically by day and start time', () {
      final res = ClassFilterSorter.filterAndSort(list);
      expect(res.map((s) => s.id), [2, 3, 1]);
    });

    test('subjectAsc sorts alphabetically case-insensitively', () {
      final res = ClassFilterSorter.filterAndSort(
        list,
        sort: ClassSortOption.subjectAsc,
      );
      expect(res.map((s) => s.subject), ['Algebra', 'Art Studio', 'Zoology']);
    });

    test('durationDesc puts longest class first', () {
      final res = ClassFilterSorter.filterAndSort(
        list,
        sort: ClassSortOption.durationDesc,
      );
      expect(res.map((s) => s.id), [2, 3, 1]);
    });

    test('filters by query matching notes, room, teacher, or day', () {
      expect(
        ClassFilterSorter.filterAndSort(list, query: 'microscope').map((s) => s.id),
        [1],
      );
      expect(
        ClassFilterSorter.filterAndSort(list, query: 'r-204').map((s) => s.id),
        [2],
      );
      expect(
        ClassFilterSorter.filterAndSort(list, query: 'das studio').map((s) => s.id),
        [3],
      );
      expect(
        ClassFilterSorter.filterAndSort(list, query: 'mon').map((s) => s.id),
        [2, 3],
      );
    });

    test('filters by dayFilter and onlyClashes', () {
      expect(
        ClassFilterSorter.filterAndSort(list, dayFilter: DayOfWeek.wednesday)
            .map((s) => s.id),
        [1],
      );
      expect(
        ClassFilterSorter.filterAndSort(list, onlyClashes: true)
            .map((s) => s.id),
        [2, 3],
      );
    });
  });

  group('ClassFilterSorter.forDay', () {
    test('returns only sessions on requested day sorted by start/end', () {
      final res = ClassFilterSorter.forDay(list, DayOfWeek.monday);
      expect(res.map((s) => s.id), [2, 3]);
      expect(ClassFilterSorter.forDay(list, DayOfWeek.sunday), isEmpty);
    });
  });
}
