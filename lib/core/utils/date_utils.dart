import 'package:intl/intl.dart';

/// Pure date, greeting, and countdown formatting utilities.
abstract final class AppDateUtils {
  /// Returns a contextual greeting based on local hour of day.
  static String greetingForHour(int hour) {
    final h = hour.clamp(0, 23);
    if (h < 5) return 'Quiet hours';
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    if (h < 21) return 'Good evening';
    return 'Good night';
  }

  /// Formats a date header such as `Saturday, 19 Dec`.
  static String formatDayHeader(DateTime date) {
    return DateFormat('EEEE, d MMM').format(date);
  }

  /// Formats a short date such as `19 Dec`.
  static String formatShortDate(DateTime date) {
    return DateFormat('d MMM').format(date);
  }

  /// Formats a countdown duration such as `2h 14m`, `18m`, `45s`, or `Now`.
  static String formatCountdown(Duration duration) {
    if (duration.isNegative || duration == Duration.zero) return 'Now';
    final totalSeconds = duration.inSeconds;
    final days = totalSeconds ~/ 86400;
    final hours = (totalSeconds % 86400) ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (days > 0) {
      return hours > 0 ? '${days}d ${hours}h' : '${days}d';
    }
    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
    if (minutes > 0) {
      return minutes < 10 && seconds > 0
          ? '${minutes}m ${seconds.toString().padLeft(2, '0')}s'
          : '${minutes}m';
    }
    return '${seconds}s';
  }

  /// Returns a human label describing minutes before class.
  static String formatLeadTime(int minutes) {
    if (minutes <= 0) return 'At start time';
    if (minutes == 60) return '1 hour before';
    if (minutes % 60 == 0) return '${minutes ~/ 60} hours before';
    return '$minutes min before';
  }

  /// Returns the Monday start date for the week containing [date].
  static DateTime startOfWeek(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return normalized.subtract(Duration(days: date.weekday - DateTime.monday));
  }

  /// Returns true if two [DateTime] values fall on the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
