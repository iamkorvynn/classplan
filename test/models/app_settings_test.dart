import 'package:classplan/core/constants/app_constants.dart';
import 'package:classplan/data/models/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppSettings defaults and copyWith', () {
    test('defaults match app constants and start with onboarding false', () {
      const s = AppSettings();
      expect(s.themeMode, ThemeMode.system);
      expect(s.accentIndex, AppConstants.defaultAccentIndex);
      expect(s.remindersEnabled, isTrue);
      expect(s.reminderLeadMinutes, AppConstants.defaultReminderLeadMinutes);
      expect(s.onboardingCompleted, isFalse);
      expect(s.use24HourFormat, isFalse);
    });

    test('copyWith modifies only targeted fields', () {
      const base = AppSettings();
      final next = base.copyWith(
        themeMode: ThemeMode.dark,
        accentIndex: 4,
        remindersEnabled: false,
        reminderLeadMinutes: 30,
        onboardingCompleted: true,
        use24HourFormat: true,
      );
      expect(next.themeMode, ThemeMode.dark);
      expect(next.accentIndex, 4);
      expect(next.remindersEnabled, isFalse);
      expect(next.reminderLeadMinutes, 30);
      expect(next.onboardingCompleted, isTrue);
      expect(next.use24HourFormat, isTrue);
      expect(base.themeMode, ThemeMode.system);
    });
  });

  group('AppSettings serialization', () {
    test('toKeyValueMap and fromKeyValueMap roundtrip all values', () {
      const original = AppSettings(
        themeMode: ThemeMode.light,
        accentIndex: 6,
        remindersEnabled: false,
        reminderLeadMinutes: 45,
        onboardingCompleted: true,
        use24HourFormat: true,
      );
      final map = original.toKeyValueMap();
      final restored = AppSettings.fromKeyValueMap(map);
      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
    });

    test('fromKeyValueMap uses safe defaults on empty or corrupt map', () {
      final restored = AppSettings.fromKeyValueMap(const {
        'theme_mode': 'invalid_mode',
        'accent_index': '-5',
        'reminder_lead_minutes': 'not_a_number',
      });
      expect(restored.themeMode, ThemeMode.system);
      expect(restored.accentIndex, 0);
      expect(restored.reminderLeadMinutes, AppConstants.defaultReminderLeadMinutes);
      expect(restored.remindersEnabled, isTrue);
      expect(restored.onboardingCompleted, isFalse);
      expect(restored.use24HourFormat, isFalse);
    });

    test('negative reminder lead minutes clamps to zero', () {
      final restored = AppSettings.fromKeyValueMap(const {
        'reminder_lead_minutes': '-10',
      });
      expect(restored.reminderLeadMinutes, 0);
    });
  });
}
