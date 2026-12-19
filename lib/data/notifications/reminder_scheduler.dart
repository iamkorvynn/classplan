import '../models/class_session.dart';

/// Pure notification trigger-time calculator for weekly repeating class reminders.
abstract final class ReminderScheduler {
  /// Returns the next local [DateTime] when a reminder should fire before
  /// [session], given [leadMinutes] and current time [now].
  static DateTime nextTriggerDateTime({
    required ClassSession session,
    required int leadMinutes,
    required DateTime now,
  }) {
    final safeLead = leadMinutes.clamp(0, 180);
    final dayOffset = (session.dayOfWeek.isoValue - now.weekday + 7) % 7;

    var classStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(Duration(days: dayOffset, minutes: session.startMinutes));

    var trigger = classStart.subtract(Duration(minutes: safeLead));

    // If that reminder moment has already passed, schedule for next week.
    if (!trigger.isAfter(now)) {
      classStart = classStart.add(const Duration(days: 7));
      trigger = classStart.subtract(Duration(minutes: safeLead));
    }

    return trigger;
  }

  /// Stable positive notification id derived from a session's database id.
  static int notificationIdFor(ClassSession session) {
    final id = session.id ?? session.hashCode;
    return notificationIdForValue(id);
  }

  /// Stable positive notification id derived from a raw integer key.
  static int notificationIdForValue(int rawId) {
    return (rawId.abs() % 2000000000) + 1;
  }

  /// Builds the user-visible notification title.
  static String buildTitle(ClassSession session, int leadMinutes) {
    if (leadMinutes <= 0) return '${session.subject} starts now';
    return '${session.subject} in $leadMinutes min';
  }

  /// Builds the user-visible notification body with room/teacher details.
  static String buildBody(ClassSession session) {
    final parts = <String>[];
    if (session.room.trim().isNotEmpty) {
      parts.add('Room ${session.room.trim()}');
    }
    if (session.teacher.trim().isNotEmpty) {
      parts.add(session.teacher.trim());
    }
    if (parts.isEmpty) {
      return '${session.dayOfWeek.fullName} class reminder';
    }
    return parts.join(' • ');
  }
}
