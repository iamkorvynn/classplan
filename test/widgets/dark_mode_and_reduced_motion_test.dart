import 'package:classplan/app.dart';
import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/models/app_settings.dart';
import 'package:classplan/ui/screens/settings_screen.dart';
import 'package:classplan/ui/screens/stats_screen.dart';
import 'package:classplan/ui/screens/subjects_screen.dart';
import 'package:classplan/ui/screens/timetable_screen.dart';
import 'package:classplan/ui/screens/today_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  final sample = [
    makeSession(
      id: 1,
      subject: 'Quantum Mechanics',
      teacher: 'Dr. Bose',
      room: 'P-101',
      day: DayOfWeek.wednesday,
      start: 9 * 60,
      end: 10 * 60 + 30,
      colorIndex: 2,
    ),
    makeSession(
      id: 2,
      subject: 'Solid State Physics',
      teacher: 'Dr. Raman',
      room: 'P-202',
      day: DayOfWeek.wednesday,
      start: 10 * 60,
      end: 11 * 60,
      colorIndex: 4,
    ),
  ];

  for (final brightness in [Brightness.light, Brightness.dark]) {
    final label = brightness.name;

    group('Reduced motion & $label mode rendering', () {
      testWidgets('TodayScreen renders cleanly', (tester) async {
        final controller = await makeInitializedController(
          initialSessions: sample,
          settings: AppSettings(
            onboardingCompleted: true,
            themeMode: brightness == Brightness.dark
                ? ThemeMode.dark
                : ThemeMode.light,
          ),
        );
        await tester.pumpWidget(
          wrapTestApp(
            controller: controller,
            brightness: brightness,
            disableAnimations: true,
            child: const TodayScreen(),
          ),
        );
        expect(find.text('Quantum Mechanics'), findsWidgets);
      });

      testWidgets('TimetableScreen renders Week and Day cleanly', (tester) async {
        final controller = await makeInitializedController(initialSessions: sample);
        await tester.pumpWidget(
          wrapTestApp(
            controller: controller,
            brightness: brightness,
            disableAnimations: true,
            child: const TimetableScreen(),
          ),
        );
        expect(find.text('Quantum Mechanics'), findsOneWidget);
        await tester.tap(find.text('Day'));
        await tester.pumpAndSettle();
        expect(find.text('Solid State Physics'), findsOneWidget);
      });

      testWidgets('SubjectsScreen renders cleanly', (tester) async {
        final controller = await makeInitializedController(initialSessions: sample);
        await tester.pumpWidget(
          wrapTestApp(
            controller: controller,
            brightness: brightness,
            disableAnimations: true,
            child: const SubjectsScreen(),
          ),
        );
        expect(find.text('Quantum Mechanics'), findsOneWidget);
      });

      testWidgets('StatsScreen renders cleanly', (tester) async {
        final controller = await makeInitializedController(initialSessions: sample);
        await tester.pumpWidget(
          wrapTestApp(
            controller: controller,
            brightness: brightness,
            disableAnimations: true,
            child: const StatsScreen(),
          ),
        );
        expect(find.text('Weekly Rhythm'), findsOneWidget);
      });

      testWidgets('SettingsScreen renders cleanly', (tester) async {
        final controller = await makeInitializedController(initialSessions: sample);
        await tester.pumpWidget(
          wrapTestApp(
            controller: controller,
            brightness: brightness,
            disableAnimations: true,
            child: const SettingsScreen(),
          ),
        );
        expect(find.text('Settings'), findsOneWidget);
      });

      testWidgets('ClassPlanApp boots cleanly with accent cycling', (tester) async {
        final controller = await makeInitializedController(
          initialSessions: sample,
          settings: AppSettings(
            onboardingCompleted: true,
            themeMode: brightness == Brightness.dark
                ? ThemeMode.dark
                : ThemeMode.light,
            accentIndex: brightness == Brightness.dark ? 4 : 1,
          ),
        );
        await tester.pumpWidget(
          ClassPlanApp(
            controller: controller,
            splashDuration: Duration.zero,
            allowAmbientLoops: false,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Today'), findsWidgets);
      });
    });
  }
}
