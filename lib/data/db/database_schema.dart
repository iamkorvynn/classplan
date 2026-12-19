import '../../core/constants/app_constants.dart';

/// SQLite schema definitions for ClassPlan.
/// The database intentionally starts completely empty with zero seed/demo data.
abstract final class DatabaseSchema {
  static const int version = AppConstants.databaseVersion;
  static const String classesTable = 'classes';
  static const String settingsTable = 'app_settings';

  static const String createClassesTable = '''
    CREATE TABLE $classesTable (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      subject TEXT NOT NULL,
      teacher TEXT NOT NULL DEFAULT '',
      room TEXT NOT NULL DEFAULT '',
      day_of_week INTEGER NOT NULL CHECK(day_of_week BETWEEN 1 AND 7),
      start_minutes INTEGER NOT NULL CHECK(start_minutes >= 0 AND start_minutes < 1440),
      end_minutes INTEGER NOT NULL CHECK(end_minutes > start_minutes AND end_minutes <= 1440),
      color_index INTEGER NOT NULL DEFAULT 0,
      notes TEXT NOT NULL DEFAULT '',
      reminder_enabled INTEGER NOT NULL DEFAULT 1
    )
  ''';

  static const String createClassesDayIndex = '''
    CREATE INDEX idx_classes_day_start
    ON $classesTable (day_of_week, start_minutes)
  ''';

  static const String createSettingsTable = '''
    CREATE TABLE $settingsTable (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
  ''';

  static const List<String> createStatements = [
    createClassesTable,
    createClassesDayIndex,
    createSettingsTable,
  ];
}
