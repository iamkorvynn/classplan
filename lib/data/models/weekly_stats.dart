import '../../core/constants/day_of_week.dart';

/// Class load statistics for a single weekday.
class DayLoad {
  const DayLoad({
    required this.day,
    required this.classCount,
    required this.totalMinutes,
    required this.clashCount,
  });

  final DayOfWeek day;
  final int classCount;
  final int totalMinutes;
  final int clashCount;

  double get hours => totalMinutes / 60.0;
}

/// Morning / Afternoon / Evening time distribution bucket.
class TimeOfDayBucket {
  const TimeOfDayBucket({
    required this.label,
    required this.rangeLabel,
    required this.classCount,
    required this.totalMinutes,
    required this.fraction,
  });

  final String label;
  final String rangeLabel;
  final int classCount;
  final int totalMinutes;
  final double fraction;
}

/// Weekly load share for one subject.
class SubjectLoad {
  const SubjectLoad({
    required this.subject,
    required this.colorIndex,
    required this.classCount,
    required this.totalMinutes,
    required this.fraction,
  });

  final String subject;
  final int colorIndex;
  final int classCount;
  final int totalMinutes;
  final double fraction;
}

/// Complete computed analytics snapshot for the Stats screen.
class WeeklyStats {
  const WeeklyStats({
    required this.totalClasses,
    required this.totalMinutes,
    required this.uniqueSubjects,
    required this.clashCount,
    required this.freeDays,
    required this.dayLoads,
    required this.busiestDay,
    required this.busiestDayByTime,
    required this.timeBuckets,
    required this.subjectLoads,
    required this.averageClassMinutes,
    required this.earliestStartMinutes,
    required this.latestEndMinutes,
  });

  static WeeklyStats empty() => WeeklyStats(
    totalClasses: 0,
    totalMinutes: 0,
    uniqueSubjects: 0,
    clashCount: 0,
    freeDays: 7,
    dayLoads: [
      for (final day in DayOfWeek.values)
        DayLoad(day: day, classCount: 0, totalMinutes: 0, clashCount: 0),
    ],
    busiestDay: null,
    busiestDayByTime: null,
    timeBuckets: const [],
    subjectLoads: const [],
    averageClassMinutes: 0,
    earliestStartMinutes: null,
    latestEndMinutes: null,
  );

  final int totalClasses;
  final int totalMinutes;
  final int uniqueSubjects;
  final int clashCount;
  final int freeDays;
  final List<DayLoad> dayLoads;
  final DayLoad? busiestDay;
  final DayLoad? busiestDayByTime;
  final List<TimeOfDayBucket> timeBuckets;
  final List<SubjectLoad> subjectLoads;
  final int averageClassMinutes;
  final int? earliestStartMinutes;
  final int? latestEndMinutes;

  bool get isEmpty => totalClasses == 0;
  double get totalHours => totalMinutes / 60.0;
}
