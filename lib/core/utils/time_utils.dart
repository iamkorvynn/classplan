import 'package:material_ui/material_ui.dart';

/// Pure helpers for converting and formatting minutes-since-midnight times.
abstract final class TimeUtils {
  static const int minutesPerHour = 60;
  static const int minutesPerDay = 24 * 60;

  /// Converts a [TimeOfDay] into minutes since midnight (0..1439).
  static int toMinutes(TimeOfDay time) => time.hour * minutesPerHour + time.minute;

  /// Converts minutes since midnight (clamped 0..1439) into a [TimeOfDay].
  static TimeOfDay fromMinutes(int totalMinutes) {
    final clamped = totalMinutes.clamp(0, minutesPerDay - 1);
    return TimeOfDay(
      hour: clamped ~/ minutesPerHour,
      minute: clamped % minutesPerHour,
    );
  }

  /// Extracts minutes since midnight from a [DateTime].
  static int fromDateTime(DateTime dt) => dt.hour * minutesPerHour + dt.minute;

  /// Formats minutes since midnight as 24-hour (`09:05`) or 12-hour (`9:05 AM`).
  static String formatMinutes(int totalMinutes, {bool use24Hour = false}) {
    final clamped = totalMinutes.clamp(0, minutesPerDay - 1);
    final hour = clamped ~/ minutesPerHour;
    final minute = clamped % minutesPerHour;
    final mm = minute.toString().padLeft(2, '0');

    if (use24Hour) {
      final hh = hour.toString().padLeft(2, '0');
      return '$hh:$mm';
    }

    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$displayHour:$mm $period';
  }

  /// Formats an hour label for timetable axes (`9 AM` or `09:00`).
  static String formatHourAxis(int hour, {bool use24Hour = false}) {
    final h = hour.clamp(0, 23);
    if (use24Hour) {
      return '${h.toString().padLeft(2, '0')}:00';
    }
    final period = h >= 12 ? 'PM' : 'AM';
    final displayHour = h % 12 == 0 ? 12 : h % 12;
    return '$displayHour $period';
  }

  /// Formats a [TimeOfDay] using ClassPlan's formatting rules.
  static String formatTimeOfDay(TimeOfDay time, {bool use24Hour = false}) {
    return formatMinutes(toMinutes(time), use24Hour: use24Hour);
  }

  /// Formats a time range like `9:00 AM – 10:30 AM`.
  static String formatRange(
    int startMinutes,
    int endMinutes, {
    bool use24Hour = false,
  }) {
    return '${formatMinutes(startMinutes, use24Hour: use24Hour)} – '
        '${formatMinutes(endMinutes, use24Hour: use24Hour)}';
  }

  /// Formats a duration in minutes (`45m`, `1h`, `1h 30m`).
  static String formatDuration(int minutes) {
    if (minutes <= 0) return '0m';
    final hours = minutes ~/ minutesPerHour;
    final mins = minutes % minutesPerHour;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  /// Formats total weekly hours cleanly (`2h`, `2.5h`, `14.25h`).
  static String formatHoursDecimal(int totalMinutes) {
    if (totalMinutes <= 0) return '0h';
    final hours = totalMinutes / minutesPerHour;
    if (hours == hours.roundToDouble()) {
      return '${hours.toInt()}h';
    }
    final oneDecimal = hours.toStringAsFixed(1);
    return oneDecimal.endsWith('.0')
        ? '${hours.toInt()}h'
        : '${oneDecimal}h';
  }

  /// Snaps minutes to the nearest increment (default 5 minutes).
  static int snapMinutes(int minutes, {int step = 5}) {
    if (step <= 1) return minutes.clamp(0, minutesPerDay - 1);
    final snapped = ((minutes / step).round() * step);
    return snapped.clamp(0, minutesPerDay - 1);
  }

  /// Returns true if two half-open minute intervals `[aStart, aEnd)` and
  /// `[bStart, bEnd)` overlap strictly.
  static bool intervalsOverlap(int aStart, int aEnd, int bStart, int bEnd) {
    return aStart < bEnd && bStart < aEnd;
  }

  /// Returns the overlap duration in minutes between two intervals (0 if none).
  static int overlapMinutes(int aStart, int aEnd, int bStart, int bEnd) {
    final start = aStart > bStart ? aStart : bStart;
    final end = aEnd < bEnd ? aEnd : bEnd;
    return end > start ? end - start : 0;
  }
}
