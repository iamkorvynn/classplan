import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/ui/screens/subjects_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('SubjectsScreen', () {
    testWidgets('shows empty state when timetable is empty', (tester) async {
      final controller = await makeInitializedController();
      await tester.pumpWidget(
        wrapTestApp(controller: controller, child: const SubjectsScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('No subjects yet'), findsOneWidget);
    });

    testWidgets('filters by query and clash chip, and opens subject detail', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(
            id: 1,
            subject: 'Algorithms',
            teacher: 'Dr. Rao',
            day: DayOfWeek.monday,
            start: 540,
            end: 630,
          ),
          makeSession(
            id: 2,
            subject: 'Algorithms',
            teacher: 'Dr. Rao',
            day: DayOfWeek.wednesday,
            start: 540,
            end: 600,
          ),
          makeSession(
            id: 3,
            subject: 'Databases',
            teacher: 'Dr. Nair',
            day: DayOfWeek.monday,
            start: 600,
            end: 660,
          ),
          makeSession(
            id: 4,
            subject: 'Ethics',
            teacher: 'Dr. Bose',
            day: DayOfWeek.friday,
            start: 600,
            end: 660,
          ),
        ],
      );
      await tester.pumpWidget(
        wrapTestApp(controller: controller, child: const SubjectsScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Algorithms'), findsOneWidget);
      expect(find.text('Databases'), findsOneWidget);
      expect(find.text('Ethics'), findsOneWidget);

      await tester.tap(find.text('With clashes'));
      await tester.pumpAndSettle();
      expect(find.text('Ethics'), findsNothing);
      expect(find.text('Algorithms'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'nair');
      await tester.pumpAndSettle();
      expect(find.text('Databases'), findsOneWidget);
      expect(find.text('Algorithms'), findsNothing);

      await tester.tap(find.text('Databases'));
      await tester.pumpAndSettle();
      expect(find.text('Scheduled Sessions'), findsOneWidget);
    });
  });
}
