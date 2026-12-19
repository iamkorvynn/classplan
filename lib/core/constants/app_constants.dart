/// Central app-wide constants and validation bounds for ClassPlan.
abstract final class AppConstants {
  static const String appName = 'ClassPlan';
  static const String appTagline = 'Your week, clearly scheduled.';
  static const String appVersion = '1.0.0';

  // Database
  static const String databaseName = 'classplan.db';
  static const int databaseVersion = 1;

  // Notifications
  static const String notificationChannelId = 'classplan_reminders';
  static const String notificationChannelName = 'Class Reminders';
  static const String notificationChannelDescription =
      'Notifications fired before your scheduled classes begin.';

  // Timetable defaults
  static const int defaultStartHour = 7;
  static const int defaultEndHour = 22;
  static const int defaultClassStartMinutes = 9 * 60;
  static const int defaultClassDurationMinutes = 60;
  static const int minClassDurationMinutes = 15;
  static const int maxClassDurationMinutes = 12 * 60;
  static const int timeStepMinutes = 5;

  // Field length limits
  static const int maxSubjectLength = 80;
  static const int maxTeacherLength = 80;
  static const int maxRoomLength = 40;
  static const int maxNotesLength = 400;

  // Reminder lead time options in minutes
  static const List<int> reminderLeadTimeOptions = [5, 10, 15, 20, 30, 45, 60];
  static const int defaultReminderLeadMinutes = 10;

  // Default theme / accent indexes
  static const int defaultAccentIndex = 0;
  static const int defaultClassColorIndex = 0;

  // UI sizing breakpoints
  static const double timetableHourHeight = 64.0;
  static const double compactWeekHourHeight = 52.0;
  static const double minCardHeight = 28.0;
}
