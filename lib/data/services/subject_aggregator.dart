import '../../core/constants/day_of_week.dart';
import '../../core/utils/search_utils.dart';
import '../models/clash_info.dart';
import '../models/class_session.dart';
import '../models/subject_summary.dart';
import 'clash_detector.dart';

/// Pure aggregation, filtering, and sorting service for the Subjects view.
abstract final class SubjectAggregator {
  static List<SubjectSummary> aggregate(
    Iterable<ClassSession> sessions, {
    ClashReport? clashReport,
  }) {
    final list = sessions.toList(growable: false);
    if (list.isEmpty) return const [];

    final report = clashReport ?? ClashDetector.detectAll(list);
    final grouped = <String, List<ClassSession>>{};

    for (final session in list) {
      grouped.putIfAbsent(session.subjectKey, () => []).add(session);
    }

    final summaries = <SubjectSummary>[];
    for (final entry in grouped.entries) {
      final group = entry.value
        ..sort((a, b) {
          final byDay = a.dayOfWeek.isoValue.compareTo(b.dayOfWeek.isoValue);
          return byDay != 0 ? byDay : a.startMinutes.compareTo(b.startMinutes);
        });

      final teachers = <String>{};
      final rooms = <String>{};
      final days = <DayOfWeek>{};
      var totalMinutes = 0;
      var hasClash = false;

      for (final s in group) {
        if (s.teacher.trim().isNotEmpty) teachers.add(s.teacher.trim());
        if (s.room.trim().isNotEmpty) rooms.add(s.room.trim());
        days.add(s.dayOfWeek);
        totalMinutes += s.durationMinutes;
        if (report.isSessionClashing(s)) hasClash = true;
      }

      final sortedDays = days.toList()
        ..sort((a, b) => a.isoValue.compareTo(b.isoValue));

      summaries.add(
        SubjectSummary(
          key: entry.key,
          displayName: group.first.subject.trim(),
          colorIndex: group.first.colorIndex,
          sessions: List.unmodifiable(group),
          teachers: teachers.toList()..sort(),
          rooms: rooms.toList()..sort(),
          days: sortedDays,
          totalMinutes: totalMinutes,
          hasClash: hasClash,
        ),
      );
    }

    return summaries;
  }

  static List<SubjectSummary> filterAndSort(
    List<SubjectSummary> subjects, {
    String query = '',
    bool onlyWithClashes = false,
    DayOfWeek? dayFilter,
    SubjectSortOption sort = SubjectSortOption.nameAsc,
  }) {
    final filtered = subjects.where((s) {
      if (onlyWithClashes && !s.hasClash) return false;
      if (dayFilter != null && !s.days.contains(dayFilter)) return false;
      return SearchUtils.matchesAllTokens(query, [
        s.displayName,
        ...s.teachers,
        ...s.rooms,
        ...s.days.map((d) => d.fullName),
      ]);
    }).toList();

    filtered.sort((a, b) {
      return switch (sort) {
        SubjectSortOption.nameAsc => a.displayName.toLowerCase().compareTo(
          b.displayName.toLowerCase(),
        ),
        SubjectSortOption.nameDesc => b.displayName.toLowerCase().compareTo(
          a.displayName.toLowerCase(),
        ),
        SubjectSortOption.mostClasses => () {
          final c = b.classCount.compareTo(a.classCount);
          return c != 0
              ? c
              : a.displayName.toLowerCase().compareTo(
                  b.displayName.toLowerCase(),
                );
        }(),
        SubjectSortOption.mostHours => () {
          final m = b.totalMinutes.compareTo(a.totalMinutes);
          return m != 0
              ? m
              : a.displayName.toLowerCase().compareTo(
                  b.displayName.toLowerCase(),
                );
        }(),
      };
    });

    return filtered;
  }
}
