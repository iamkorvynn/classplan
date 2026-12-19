import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/ui/screens/stats_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('StatsScreen', () {
    testWidgets('shows empty state when no classes exist', (tester) async {
      final controller = await makeInitializedController();
      await tester.pumpWidget(
        wrapTestApp(controller: controller, child: const StatsScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('No insights yet'), findsOneWidget);
    });

    testWidgets('renders animated KPI counters, busiest day chart, and subject load', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(
            id: 1,
            subject: 'Calculus',
            day: DayOfWeek.monday,
            start: 9 * 60,
            end: 10 * 60 + 30,
          ),
          makeSession(
            id: 2,
            subject: 'Calculus',
            day: DayOfWeek.tuesday,
            start: 10 * 60,
            end: 11 * 60,
          ),
          makeSession(
            id: 3,
            subject: 'Optics',
            day: DayOfWeek.monday,
            start: 14 * 60,
            end: 15 * 60,
          ),
        ],
      );
      await tester.pumpWidget(
        wrapTestApp(
          controller: controller,
          screenSize: const Size(430, 1200),
          child: const StatsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Classes / week'), findsOneWidget);
      expect(find.text('3'), findsWidgets);
      expect(find.text('Weekly hours'), findsOneWidget);
      expect(find.text('3.5h'), findsOneWidget);
      expect(find.text('Subjects'), findsOneWidget);
      expect(find.text('Free days'), findsOneWidget);
      expect(find.text('Weekly Rhythm'), findsOneWidget);
      expect(find.text('Peak: Mon'), findsOneWidget);
      expect(find.text('Time of Day'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Subject Load'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Subject Load'), findsOneWidget);
    });
  });
}
