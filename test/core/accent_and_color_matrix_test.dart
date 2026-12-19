import 'package:classplan/core/theme/accent_palette.dart';
import 'package:classplan/core/theme/app_theme.dart';
import 'package:classplan/core/theme/class_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AccentPalette and AppTheme matrix', () {
    for (var i = 0; i < AccentPalette.options.length; i++) {
      final name = AccentPalette.options[i].name;
      test('accent $i ($name) builds valid light and dark themes', () {
        final light = AppTheme.light(i);
        final dark = AppTheme.dark(i);
        expect(light.colorScheme.primary, isNot(equals(dark.colorScheme.surface)));
        expect(dark.colorScheme.primary, isNot(equals(dark.colorScheme.surface)));
        expect(light.cardTheme.color, isNotNull);
        expect(dark.cardTheme.color, isNotNull);
        expect(light.appBarTheme.centerTitle, isFalse);
        expect(dark.appBarTheme.centerTitle, isFalse);
      });
    }
  });

  group('ClassColors palette matrix', () {
    for (var i = 0; i < ClassColors.palette.length; i++) {
      final opt = ClassColors.palette[i];
      test('class color $i (${opt.name}) produces opaque light/dark derivations', () {
        expect(opt.swatch.a, 1.0);
        expect(opt.containerFor(Brightness.light).a, 1.0);
        expect(opt.containerFor(Brightness.dark).a, 1.0);
        expect(opt.textFor(Brightness.light).a, 1.0);
        expect(opt.textFor(Brightness.dark).a, 1.0);
        expect(opt.borderFor(Brightness.light).a, greaterThan(0));
        expect(opt.borderFor(Brightness.dark).a, greaterThan(0));
      });
    }
  });
}
