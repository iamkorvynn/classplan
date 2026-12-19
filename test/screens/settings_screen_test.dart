import 'package:classplan/ui/screens/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('SettingsScreen', () {
    testWidgets('updates theme mode, accent color, lead time, and 24-hour clock', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [makeSession(id: 1, subject: 'Math')],
      );
      await tester.pumpWidget(
        wrapTestApp(
          controller: controller,
          screenSize: const Size(430, 1100),
          child: const SettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(controller.settings.themeMode, ThemeMode.dark);

      await tester.tap(find.byTooltip('Teal'));
      await tester.pumpAndSettle();
      expect(controller.settings.accentIndex, 1);

      await tester.tap(find.text('30m'));
      await tester.pumpAndSettle();
      expect(controller.settings.reminderLeadMinutes, 30);

      await tester.scrollUntilVisible(
        find.text('24-hour clock'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      final switches = find.byType(Switch);
      await tester.scrollUntilVisible(
        switches.last,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(switches.last);
      await tester.pumpAndSettle();
      expect(controller.settings.use24HourFormat, isTrue);
    });

    testWidgets('Clear all classes prompts confirmation dialog and clears data', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [makeSession(id: 1, subject: 'Math')],
      );
      await tester.pumpWidget(
        wrapTestApp(
          controller: controller,
          screenSize: const Size(430, 1100),
          child: const SettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Clear all classes'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Clear all classes'));
      await tester.pumpAndSettle();
      expect(find.text('Clear all classes?'), findsOneWidget);

      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();
      expect(controller.sessions, isEmpty);
    });

    testWidgets('toggling reminders off disables lead time chips', (tester) async {
      final controller = await makeInitializedController();
      await tester.pumpWidget(
        wrapTestApp(
          controller: controller,
          screenSize: const Size(430, 1100),
          child: const SettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(controller.settings.remindersEnabled, isFalse);

      final chip = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '15m'));
      expect(chip.onSelected, isNull);
    });
  });
}
