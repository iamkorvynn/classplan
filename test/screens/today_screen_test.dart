import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/ui/screens/today_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('TodayScreen', () {
    testWidgets('shows empty state when timetable has no classes', (tester) async {
      final controller = await makeInitializedController();
      await tester.pumpWidget(
        wrapTestApp(controller: controller, child: const TodayScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your timetable is empty'), findsOneWidget);
      expect(find.text('Add first class'), findsOneWidget);
    });

    testWidgets('shows greeting, countdown, and today classes when populated', (tester) async {
      // testClockWed1000 => Wednesday 10:00 AM
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(
            id: 1,
            subject: 'Compilers',
            room: 'C-201',
            day: DayOfWeek.wednesday,
            start: 10 * 60 + 30,
            end: 11 * 60 + 30,
          ),
          makeSession(
            id: 2,
            subject: 'Networks',
            day: DayOfWeek.wednesday,
            start: 11 * 60,
            end: 12 * 60,
          ),
        ],
      );
      await tester.pumpWidget(
        wrapTestApp(controller: controller, child: const TodayScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Good morning'), findsOneWidget);
      expect(find.text('UP NEXT'), findsOneWidget);
      expect(find.text('1 clash today'), findsOneWidget);
      expect(find.text('Compilers'), findsWidgets);
      expect(find.text('Networks'), findsOneWidget);
    });

    testWidgets('shows free day card when classes exist only on other days', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(
            id: 1,
            subject: 'Friday Seminar',
            day: DayOfWeek.friday,
            start: 14 * 60,
            end: 15 * 60,
          ),
        ],
      );
      await tester.pumpWidget(
        wrapTestApp(controller: controller, child: const TodayScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('No classes scheduled today'), findsOneWidget);
      expect(find.text('NEXT CLASS'), findsOneWidget);
      expect(find.text('Friday Seminar'), findsOneWidget);
    });
  });
}
