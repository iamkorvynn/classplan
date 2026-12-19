import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';

/// Persisted user preferences stored in SQLite (`app_settings` table).
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.accentIndex = AppConstants.defaultAccentIndex,
    this.remindersEnabled = true,
    this.reminderLeadMinutes = AppConstants.defaultReminderLeadMinutes,
    this.onboardingCompleted = false,
    this.use24HourFormat = false,
  });

  final ThemeMode themeMode;
  final int accentIndex;
  final bool remindersEnabled;
  final int reminderLeadMinutes;
  final bool onboardingCompleted;
  final bool use24HourFormat;

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? accentIndex,
    bool? remindersEnabled,
    int? reminderLeadMinutes,
    bool? onboardingCompleted,
    bool? use24HourFormat,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentIndex: accentIndex ?? this.accentIndex,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderLeadMinutes: reminderLeadMinutes ?? this.reminderLeadMinutes,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      use24HourFormat: use24HourFormat ?? this.use24HourFormat,
    );
  }

  /// Converts settings to key-value rows for SQLite storage.
  Map<String, String> toKeyValueMap() {
    return {
      'theme_mode': themeMode.name,
      'accent_index': accentIndex.toString(),
      'reminders_enabled': remindersEnabled ? '1' : '0',
      'reminder_lead_minutes': reminderLeadMinutes.toString(),
      'onboarding_completed': onboardingCompleted ? '1' : '0',
      'use_24_hour_format': use24HourFormat ? '1' : '0',
    };
  }

  /// Builds [AppSettings] from SQLite key-value entries with safe defaults.
  factory AppSettings.fromKeyValueMap(Map<String, String> map) {
    final themeName = map['theme_mode'] ?? 'system';
    final parsedTheme = ThemeMode.values.firstWhere(
      (mode) => mode.name == themeName,
      orElse: () => ThemeMode.system,
    );

    final parsedAccent =
        int.tryParse(map['accent_index'] ?? '') ?? AppConstants.defaultAccentIndex;
    final parsedLead =
        int.tryParse(map['reminder_lead_minutes'] ?? '') ??
        AppConstants.defaultReminderLeadMinutes;

    return AppSettings(
      themeMode: parsedTheme,
      accentIndex: parsedAccent < 0 ? 0 : parsedAccent,
      remindersEnabled: (map['reminders_enabled'] ?? '1') == '1',
      reminderLeadMinutes: parsedLead < 0 ? 0 : parsedLead,
      onboardingCompleted: (map['onboarding_completed'] ?? '0') == '1',
      use24HourFormat: (map['use_24_hour_format'] ?? '0') == '1',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.themeMode == themeMode &&
        other.accentIndex == accentIndex &&
        other.remindersEnabled == remindersEnabled &&
        other.reminderLeadMinutes == reminderLeadMinutes &&
        other.onboardingCompleted == onboardingCompleted &&
        other.use24HourFormat == use24HourFormat;
  }

  @override
  int get hashCode => Object.hash(
    themeMode,
    accentIndex,
    remindersEnabled,
    reminderLeadMinutes,
    onboardingCompleted,
    use24HourFormat,
  );
}
