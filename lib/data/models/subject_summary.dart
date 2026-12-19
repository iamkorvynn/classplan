import '../../core/constants/day_of_week.dart';
import 'class_session.dart';

/// Aggregated summary of all classes sharing a normalized subject name.
class SubjectSummary {
  const SubjectSummary({
    required this.key,
    required this.displayName,
    required this.colorIndex,
    required this.sessions,
    required this.teachers,
    required this.rooms,
    required this.days,
    required this.totalMinutes,
    required this.hasClash,
  });

  final String key;
  final String displayName;
  final int colorIndex;
  final List<ClassSession> sessions;
  final List<String> teachers;
  final List<String> rooms;
  final List<DayOfWeek> days;
  final int totalMinutes;
  final bool hasClash;

  int get classCount => sessions.length;
  double get weeklyHours => totalMinutes / 60.0;
}

/// Sorting choices for the Subjects list screen.
enum SubjectSortOption {
  nameAsc('Name A–Z'),
  nameDesc('Name Z–A'),
  mostClasses('Most classes'),
  mostHours('Most hours');

  const SubjectSortOption(this.label);
  final String label;
}

/// Sorting choices for the Search / All Classes list.
enum ClassSortOption {
  dayAndTime('Day & time'),
  subjectAsc('Subject A–Z'),
  durationDesc('Longest first');

  const ClassSortOption(this.label);
  final String label;
}
