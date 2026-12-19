import '../../core/constants/day_of_week.dart';
import '../../core/utils/search_utils.dart';
import '../models/clash_info.dart';
import '../models/class_session.dart';
import '../models/subject_summary.dart';
import 'clash_detector.dart';

/// Pure search, filter, and sort pipeline for class session lists.
abstract final class ClassFilterSorter {
  static List<ClassSession> filterAndSort(
    Iterable<ClassSession> sessions, {
    String query = '',
    DayOfWeek? dayFilter,
    bool onlyClashes = false,
    ClashReport? clashReport,
    ClassSortOption sort = ClassSortOption.dayAndTime,
  }) {
    final list = sessions.toList(growable: false);
    final report = onlyClashes
        ? (clashReport ?? ClashDetector.detectAll(list))
        : null;

    final filtered = list.where((s) {
      if (dayFilter != null && s.dayOfWeek != dayFilter) return false;
      if (onlyClashes && !(report?.isSessionClashing(s) ?? false)) return false;
      return SearchUtils.matchesAllTokens(query, [
        s.subject,
        s.teacher,
        s.room,
        s.notes,
        s.dayOfWeek.fullName,
        s.dayOfWeek.shortName,
      ]);
    }).toList();

    filtered.sort((a, b) {
      return switch (sort) {
        ClassSortOption.dayAndTime => () {
          final byDay = a.dayOfWeek.isoValue.compareTo(b.dayOfWeek.isoValue);
          if (byDay != 0) return byDay;
          final byStart = a.startMinutes.compareTo(b.startMinutes);
          return byStart != 0
              ? byStart
              : a.subject.toLowerCase().compareTo(b.subject.toLowerCase());
        }(),
        ClassSortOption.subjectAsc => () {
          final byName = a.subject.toLowerCase().compareTo(
            b.subject.toLowerCase(),
          );
          if (byName != 0) return byName;
          final byDay = a.dayOfWeek.isoValue.compareTo(b.dayOfWeek.isoValue);
          return byDay != 0 ? byDay : a.startMinutes.compareTo(b.startMinutes);
        }(),
        ClassSortOption.durationDesc => () {
          final byDur = b.durationMinutes.compareTo(a.durationMinutes);
          return byDur != 0
              ? byDur
              : a.subject.toLowerCase().compareTo(b.subject.toLowerCase());
        }(),
      };
    });

    return filtered;
  }

  /// Returns sessions for a specific [day] sorted chronologically.
  static List<ClassSession> forDay(
    Iterable<ClassSession> sessions,
    DayOfWeek day,
  ) {
    final result = sessions.where((s) => s.dayOfWeek == day).toList()
      ..sort((a, b) {
        final byStart = a.startMinutes.compareTo(b.startMinutes);
        return byStart != 0 ? byStart : a.endMinutes.compareTo(b.endMinutes);
      });
    return result;
  }
}
