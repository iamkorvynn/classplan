import 'package:classplan/core/constants/app_constants.dart';
import 'package:classplan/core/theme/accent_palette.dart';
import 'package:classplan/core/theme/app_spacing.dart';
import 'package:classplan/core/theme/app_theme.dart';
import 'package:classplan/core/theme/class_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AccentPalette', () {
    test('provides 8 named accent options', () {
      expect(AccentPalette.options.length, 8);
      for (final option in AccentPalette.options) {
        expect(option.name, isNotEmpty);
        expect(option.seed.a, 1.0);
      }
    });

    test('byIndex returns matching option and falls back to first for invalid index', () {
      expect(AccentPalette.byIndex(0).name, 'Cobalt');
      expect(AccentPalette.byIndex(3).name, 'Emerald');
      expect(AccentPalette.byIndex(7).name, 'Rose');
      expect(AccentPalette.byIndex(-1), AccentPalette.options.first);
      expect(AccentPalette.byIndex(99), AccentPalette.options.first);
    });

    test('seedAt matches option seed', () {
      for (var i = 0; i < AccentPalette.options.length; i++) {
        expect(AccentPalette.seedAt(i), AccentPalette.options[i].seed);
      }
    });
  });

  group('ClassColors', () {
    test('provides 12 curated class colors with unique names', () {
      expect(ClassColors.palette.length, 12);
      final names = ClassColors.palette.map((e) => e.name).toSet();
      expect(names.length, 12);
    });

    test('byIndex wraps both positive and negative overflow safely', () {
      expect(ClassColors.byIndex(0), ClassColors.palette.first);
      expect(ClassColors.byIndex(12), ClassColors.palette.first);
      expect(ClassColors.byIndex(13), ClassColors.palette[1]);
      expect(ClassColors.byIndex(-1), ClassColors.palette.last);
      expect(ClassColors.byIndex(-12), ClassColors.palette.first);
    });

    test('color derivations produce distinct light and dark variants', () {
      final option = ClassColors.byIndex(0);
      expect(
        option.containerFor(Brightness.light),
        isNot(option.containerFor(Brightness.dark)),
      );
      expect(
        option.textFor(Brightness.light),
        isNot(option.textFor(Brightness.dark)),
      );
      expect(
        option.borderFor(Brightness.light).a,
        lessThan(option.borderFor(Brightness.dark).a),
      );
    });
  });

  group('AppTheme', () {
    test('builds light and dark Material 3 themes for every accent index', () {
      for (var i = 0; i < AccentPalette.options.length; i++) {
        final light = AppTheme.light(i);
        final dark = AppTheme.dark(i);
        expect(light.useMaterial3, isTrue);
        expect(dark.useMaterial3, isTrue);
        expect(light.brightness, Brightness.light);
        expect(dark.brightness, Brightness.dark);
        expect(light.colorScheme.brightness, Brightness.light);
        expect(dark.colorScheme.brightness, Brightness.dark);
      }
    });

    test('themeTransitionDuration is positive for cross-fade animation', () {
      expect(AppTheme.themeTransitionDuration.inMilliseconds, greaterThan(0));
    });
  });

  group('AppConstants and AppSpacing sanity', () {
    test('reminder lead time options are sorted ascending and contain default', () {
      final opts = AppConstants.reminderLeadTimeOptions;
      expect(opts, contains(AppConstants.defaultReminderLeadMinutes));
      for (var i = 1; i < opts.length; i++) {
        expect(opts[i], greaterThan(opts[i - 1]));
      }
    });

    test('spacing scale increases monotonically', () {
      expect(AppSpacing.xs, lessThan(AppSpacing.sm));
      expect(AppSpacing.sm, lessThan(AppSpacing.md));
      expect(AppSpacing.md, lessThan(AppSpacing.lg));
      expect(AppSpacing.lg, lessThan(AppSpacing.xl));
      expect(AppSpacing.xl, lessThan(AppSpacing.xxl));
    });
  });
}
