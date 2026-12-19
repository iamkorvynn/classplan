import '../../core/constants/day_of_week.dart';
import '../models/class_session.dart';
import '../models/weekly_stats.dart';
import 'clash_detector.dart';

/// Pure analytics calculator deriving weekly timetable stats from sessions.
abstract final class StatsCalculator {
  static WeeklyStats compute(Iterable<ClassSession> sessions) {
    final list = sessions.toList(growable: false);
    if (list.isEmpty) return WeeklyStats.empty();

    final clashReport = ClashDetector.detectAll(list);
    final counts = {for (final d in DayOfWeek.values) d: 0};
    final minutes = {for (final d in DayOfWeek.values) d: 0};
    final clashCounts = {for (final d in DayOfWeek.values) d: 0};

    for (final pair in clashReport.pairs) {
      clashCounts[pair.day] = (clashCounts[pair.day] ?? 0) + 1;
    }

    var totalMinutes = 0;
    var earliest = list.first.startMinutes;
    var latest = list.first.endMinutes;

    var morningCount = 0;
    var morningMinutes = 0;
    var afternoonCount = 0;
    var afternoonMinutes = 0;
    var eveningCount = 0;
    var eveningMinutes = 0;

    final subjectMap = <String, _SubjectAcc>{};

    for (final s in list) {
      final d = s.dayOfWeek;
      counts[d] = (counts[d] ?? 0) + 1;
      minutes[d] = (minutes[d] ?? 0) + s.durationMinutes;
      totalMinutes += s.durationMinutes;

      if (s.startMinutes < earliest) earliest = s.startMinutes;
      if (s.endMinutes > latest) latest = s.endMinutes;

      if (s.startMinutes < 12 * 60) {
        morningCount++;
        morningMinutes += s.durationMinutes;
      } else if (s.startMinutes < 17 * 60) {
        afternoonCount++;
        afternoonMinutes += s.durationMinutes;
      } else {
        eveningCount++;
        eveningMinutes += s.durationMinutes;
      }

      final key = s.subjectKey;
      final acc = subjectMap.putIfAbsent(
        key,
        () => _SubjectAcc(s.subject.trim(), s.colorIndex),
      );
      acc.classCount++;
      acc.totalMinutes += s.durationMinutes;
    }

    final dayLoads = [
      for (final d in DayOfWeek.values)
        DayLoad(
          day: d,
          classCount: counts[d] ?? 0,
          totalMinutes: minutes[d] ?? 0,
          clashCount: clashCounts[d] ?? 0,
        ),
    ];

    final freeDays = dayLoads.where((d) => d.classCount == 0).length;

    DayLoad? busiestByCount;
    DayLoad? busiestByTime;
    for (final load in dayLoads) {
      if (load.classCount == 0) continue;
      if (busiestByCount == null ||
          load.classCount > busiestByCount.classCount ||
          (load.classCount == busiestByCount.classCount &&
              load.totalMinutes > busiestByCount.totalMinutes)) {
        busiestByCount = load;
      }
      if (busiestByTime == null ||
          load.totalMinutes > busiestByTime.totalMinutes ||
          (load.totalMinutes == busiestByTime.totalMinutes &&
              load.classCount > busiestByTime.classCount)) {
        busiestByTime = load;
      }
    }

    final totalClasses = list.length;
    final timeBuckets = [
      TimeOfDayBucket(
        label: 'Morning',
        rangeLabel: 'Before 12 PM',
        classCount: morningCount,
        totalMinutes: morningMinutes,
        fraction: morningCount / totalClasses,
      ),
      TimeOfDayBucket(
        label: 'Afternoon',
        rangeLabel: '12 PM – 5 PM',
        classCount: afternoonCount,
        totalMinutes: afternoonMinutes,
        fraction: afternoonCount / totalClasses,
      ),
      TimeOfDayBucket(
        label: 'Evening',
        rangeLabel: '5 PM onwards',
        classCount: eveningCount,
        totalMinutes: eveningMinutes,
        fraction: eveningCount / totalClasses,
      ),
    ];

    final subjectLoads =
        subjectMap.values
            .map(
              (acc) => SubjectLoad(
                subject: acc.name,
                colorIndex: acc.colorIndex,
                classCount: acc.classCount,
                totalMinutes: acc.totalMinutes,
                fraction: totalMinutes > 0
                    ? acc.totalMinutes / totalMinutes
                    : 0.0,
              ),
            )
            .toList()
          ..sort((a, b) {
            final byMin = b.totalMinutes.compareTo(a.totalMinutes);
            return byMin != 0
                ? byMin
                : a.subject.toLowerCase().compareTo(b.subject.toLowerCase());
          });

    return WeeklyStats(
      totalClasses: totalClasses,
      totalMinutes: totalMinutes,
      uniqueSubjects: subjectMap.length,
      clashCount: clashReport.clashCount,
      freeDays: freeDays,
      dayLoads: dayLoads,
      busiestDay: busiestByCount,
      busiestDayByTime: busiestByTime,
      timeBuckets: timeBuckets,
      subjectLoads: subjectLoads,
      averageClassMinutes: (totalMinutes / totalClasses).round(),
      earliestStartMinutes: earliest,
      latestEndMinutes: latest,
    );
  }
}

class _SubjectAcc {
  _SubjectAcc(this.name, this.colorIndex);
  final String name;
  final int colorIndex;
  int classCount = 0;
  int totalMinutes = 0;
}
