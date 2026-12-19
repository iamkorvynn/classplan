import '../../core/constants/day_of_week.dart';
import '../models/class_session.dart';
import '../models/countdown_state.dart';

/// Pure calculator computing current-class progress or next-class countdown.
abstract final class CountdownCalculator {
  static CountdownState compute({
    required Iterable<ClassSession> sessions,
    required DateTime now,
  }) {
    final list = sessions.toList(growable: false);
    if (list.isEmpty) return CountdownState.empty;

    final today = DayOfWeek.fromDateTime(now);
    final nowSeconds = now.hour * 3600 + now.minute * 60 + now.second;
    final nowMinutes = now.hour * 60 + now.minute;

    final todaySessions = list.where((s) => s.dayOfWeek == today).toList()
      ..sort((a, b) {
        final byStart = a.startMinutes.compareTo(b.startMinutes);
        return byStart != 0 ? byStart : a.endMinutes.compareTo(b.endMinutes);
      });

    // Check if any class is currently in progress.
    final active = todaySessions.where(
      (s) => s.startMinutes <= nowMinutes && nowMinutes < s.endMinutes,
    );
    if (active.isNotEmpty) {
      final current = active.first;
      final startSec = current.startMinutes * 60;
      final endSec = current.endMinutes * 60;
      final totalSec = endSec - startSec;
      final elapsedSec = (nowSeconds - startSec).clamp(0, totalSec);
      final remainingSec = (endSec - nowSeconds).clamp(0, totalSec);
      final nextToday = todaySessions
          .where((s) => s.startMinutes > nowMinutes)
          .firstOrNull;

      return CountdownState(
        status: CountdownStatus.inProgress,
        session: current,
        nextSession: nextToday,
        remaining: Duration(seconds: remainingSec),
        elapsedFraction: totalSec > 0 ? elapsedSec / totalSec : 1.0,
      );
    }

    // Check upcoming classes later today.
    final upcomingToday = todaySessions
        .where((s) => s.startMinutes > nowMinutes)
        .toList();
    if (upcomingToday.isNotEmpty) {
      final next = upcomingToday.first;
      final startSec = next.startMinutes * 60;
      final remainingSec = (startSec - nowSeconds).clamp(0, 86400);

      // Show a smooth lead-in ring over the preceding 2 hours (or elapsed day gap).
      const leadWindowSeconds = 2 * 3600;
      final progress = remainingSec >= leadWindowSeconds
          ? 0.08
          : (1.0 - (remainingSec / leadWindowSeconds)).clamp(0.08, 0.99);

      return CountdownState(
        status: CountdownStatus.upcomingToday,
        session: next,
        nextSession: upcomingToday.length > 1 ? upcomingToday[1] : null,
        remaining: Duration(seconds: remainingSec),
        elapsedFraction: progress,
      );
    }

    // No more classes today — find the next class later in the week.
    for (var offset = 1; offset <= 7; offset++) {
      final targetDay = DayOfWeek.fromIso(((today.isoValue - 1 + offset) % 7) + 1);
      final daySessions = list.where((s) => s.dayOfWeek == targetDay).toList()
        ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
      if (daySessions.isNotEmpty) {
        final next = daySessions.first;
        final secondsUntilMidnight = 86400 - nowSeconds;
        final totalSeconds =
            secondsUntilMidnight + (offset - 1) * 86400 + next.startMinutes * 60;
        return CountdownState(
          status: todaySessions.isNotEmpty
              ? CountdownStatus.allDoneToday
              : CountdownStatus.upcomingLater,
          session: next,
          remaining: Duration(seconds: totalSeconds),
          elapsedFraction: todaySessions.isNotEmpty ? 1.0 : 0.0,
          daysAway: offset,
        );
      }
    }

    return CountdownState.empty;
  }
}
