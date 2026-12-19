import '../../core/constants/day_of_week.dart';
import 'class_session.dart';

/// Represents a single overlapping pair of classes on the same day.
class ClashPair {
  const ClashPair({
    required this.first,
    required this.second,
    required this.overlapMinutes,
  });

  final ClassSession first;
  final ClassSession second;
  final int overlapMinutes;

  DayOfWeek get day => first.dayOfWeek;

  /// Returns the session in this pair that is not [session], or null.
  ClassSession? otherThan(ClassSession session) {
    if (session == first || (session.id != null && session.id == first.id)) {
      return second;
    }
    if (session == second || (session.id != null && session.id == second.id)) {
      return first;
    }
    return null;
  }
}

/// Summary of all timetable clashes across a set of class sessions.
class ClashReport {
  const ClashReport({
    required this.pairs,
    required this.clashingSessionIds,
    required this.clashingDays,
  });

  static const ClashReport empty = ClashReport(
    pairs: [],
    clashingSessionIds: {},
    clashingDays: {},
  );

  final List<ClashPair> pairs;
  final Set<int> clashingSessionIds;
  final Set<DayOfWeek> clashingDays;

  bool get hasClashes => pairs.isNotEmpty;
  int get clashCount => pairs.length;

  bool isSessionClashing(ClassSession session) {
    if (session.id != null) {
      return clashingSessionIds.contains(session.id);
    }
    return pairs.any((p) => p.first == session || p.second == session);
  }

  /// Returns all clash pairs involving [day].
  List<ClashPair> clashesForDay(DayOfWeek day) =>
      pairs.where((p) => p.day == day).toList(growable: false);

  /// Returns all sessions clashing with [session].
  List<ClassSession> conflictsWith(ClassSession session) {
    final result = <ClassSession>[];
    for (final pair in pairs) {
      final other = pair.otherThan(session);
      if (other != null) result.add(other);
    }
    return result;
  }
}
