import '../../core/constants/day_of_week.dart';
import '../../core/utils/time_utils.dart';
import '../models/clash_info.dart';
import '../models/class_session.dart';

/// Pure clash/overlap detection and free-slot calculation service.
abstract final class ClashDetector {
  /// Scans all [sessions] and builds a complete [ClashReport].
  static ClashReport detectAll(Iterable<ClassSession> sessions) {
    final byDay = <DayOfWeek, List<ClassSession>>{};
    for (final session in sessions) {
      byDay.putIfAbsent(session.dayOfWeek, () => []).add(session);
    }

    final pairs = <ClashPair>[];
    final clashingIds = <int>{};
    final clashingDays = <DayOfWeek>{};

    for (final entry in byDay.entries) {
      final list = entry.value
        ..sort((a, b) {
          final byStart = a.startMinutes.compareTo(b.startMinutes);
          return byStart != 0 ? byStart : a.endMinutes.compareTo(b.endMinutes);
        });

      for (var i = 0; i < list.length; i++) {
        final a = list[i];
        for (var j = i + 1; j < list.length; j++) {
          final b = list[j];
          if (b.startMinutes >= a.endMinutes) break;
          final overlap = TimeUtils.overlapMinutes(
            a.startMinutes,
            a.endMinutes,
            b.startMinutes,
            b.endMinutes,
          );
          if (overlap > 0) {
            pairs.add(ClashPair(first: a, second: b, overlapMinutes: overlap));
            clashingDays.add(entry.key);
            if (a.id != null) clashingIds.add(a.id!);
            if (b.id != null) clashingIds.add(b.id!);
          }
        }
      }
    }

    return ClashReport(
      pairs: pairs,
      clashingSessionIds: clashingIds,
      clashingDays: clashingDays,
    );
  }

  /// Returns all existing sessions that overlap a candidate slot.
  /// Pass [ignoreId] when editing an existing session so it never clashes with itself.
  static List<ClassSession> findConflicts({
    required Iterable<ClassSession> existing,
    required DayOfWeek dayOfWeek,
    required int startMinutes,
    required int endMinutes,
    int? ignoreId,
  }) {
    if (endMinutes <= startMinutes) return const [];
    final conflicts = <ClassSession>[];
    for (final session in existing) {
      if (session.dayOfWeek != dayOfWeek) continue;
      if (ignoreId != null && session.id == ignoreId) continue;
      if (TimeUtils.intervalsOverlap(
        startMinutes,
        endMinutes,
        session.startMinutes,
        session.endMinutes,
      )) {
        conflicts.add(session);
      }
    }
    conflicts.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return conflicts;
  }

  /// Groups overlapping sessions on a single day into visual column lanes so
  /// timetable blocks can be laid out side by side without hiding one another.
  static Map<ClassSession, (int column, int totalColumns)> assignColumns(
    List<ClassSession> daySessions,
  ) {
    if (daySessions.isEmpty) return const {};

    final sorted = [...daySessions]
      ..sort((a, b) {
        final s = a.startMinutes.compareTo(b.startMinutes);
        return s != 0 ? s : b.durationMinutes.compareTo(a.durationMinutes);
      });

    final result = <ClassSession, (int, int)>{};
    var cluster = <ClassSession>[];
    var clusterEnd = -1;

    void flushCluster() {
      if (cluster.isEmpty) return;
      final columnEnds = <int>[];
      final placed = <(ClassSession, int)>[];

      for (final item in cluster) {
        var assigned = -1;
        for (var col = 0; col < columnEnds.length; col++) {
          if (columnEnds[col] <= item.startMinutes) {
            assigned = col;
            columnEnds[col] = item.endMinutes;
            break;
          }
        }
        if (assigned == -1) {
          assigned = columnEnds.length;
          columnEnds.add(item.endMinutes);
        }
        placed.add((item, assigned));
      }

      final totalCols = columnEnds.length;
      for (final (item, col) in placed) {
        result[item] = (col, totalCols);
      }
      cluster = [];
      clusterEnd = -1;
    }

    for (final session in sorted) {
      if (cluster.isNotEmpty && session.startMinutes >= clusterEnd) {
        flushCluster();
      }
      cluster.add(session);
      if (session.endMinutes > clusterEnd) {
        clusterEnd = session.endMinutes;
      }
    }
    flushCluster();
    return result;
  }
}
