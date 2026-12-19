import 'package:classplan/app.dart';
import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/models/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_fixtures.dart';

void main() {
  group('ClassPlanApp end-to-end flows', () {
    testWidgets('fresh install shows splash then 3-page onboarding then empty Today', (tester) async {
      final controller = await makeInitializedController(
        settings: const AppSettings(onboardingCompleted: false),
      );
      await tester.pumpWidget(
        ClassPlanApp(
          controller: controller,
          splashDuration: const Duration(milliseconds: 200),
          allowAmbientLoops: false,
        ),
      );
      expect(find.text('ClassPlan'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.text('Map out your week'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Your timetable is empty'), findsOneWidget);
      expect(controller.settings.onboardingCompleted, isTrue);
    });

    testWidgets('navigates across all 4 tabs and opens Search and Settings', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(
            id: 1,
            subject: 'Distributed Systems',
            day: DayOfWeek.wednesday,
            start: 11 * 60,
            end: 12 * 60,
          ),
        ],
      );
      await tester.pumpWidget(
        ClassPlanApp(
          controller: controller,
          splashDuration: Duration.zero,
          allowAmbientLoops: false,
        ),
      );
      await tester.pumpAndSettle();

      // Today
      expect(find.text('Today'), findsWidgets);
      expect(find.text('Distributed Systems'), findsWidgets);

      // Week tab
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(find.text('Timetable'), findsOneWidget);

      // Subjects tab
      await tester.tap(find.text('Subjects'));
      await tester.pumpAndSettle();
      expect(find.text('Distributed Systems'), findsOneWidget);

      // Stats tab
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.text('Weekly Rhythm'), findsOneWidget);

      // Open Search from AppBar
      await tester.tap(find.byTooltip('Search classes'));
      await tester.pumpAndSettle();
      expect(find.text('1 result'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Open Settings from AppBar
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('APPEARANCE'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    });

    testWidgets('supports FAB add class flow directly from empty shell', (tester) async {
      final controller = await makeInitializedController();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(430, 1100)),
          child: ClassPlanApp(
            controller: controller,
            splashDuration: Duration.zero,
            allowAmbientLoops: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your timetable is empty'), findsOneWidget);

      await tester.tap(find.byTooltip('Add class'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject *'),
        'Macroeconomics',
      );
      await tester.ensureVisible(find.text('Add to timetable'));
      await tester.tap(find.text('Add to timetable'));
      await tester.pumpAndSettle();

      expect(controller.sessions.length, 1);
      expect(find.text('Macroeconomics'), findsWidgets);
    });
  });
}
