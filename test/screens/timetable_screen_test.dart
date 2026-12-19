import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/ui/screens/timetable_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('TimetableScreen', () {
    testWidgets('shows empty state when no classes exist', (tester) async {
      final controller = await makeInitializedController();
      await tester.pumpWidget(
        wrapTestApp(controller: controller, child: const TimetableScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Build your weekly grid'), findsOneWidget);
    });

    testWidgets('renders Week matrix and switches to Day timeline with clash badge', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(
            id: 1,
            subject: 'Math',
            room: 'A1',
            day: DayOfWeek.wednesday,
            start: 9 * 60,
            end: 10 * 60 + 30,
          ),
          makeSession(
            id: 2,
            subject: 'Physics',
            room: 'B2',
            day: DayOfWeek.wednesday,
            start: 10 * 60,
            end: 11 * 60,
          ),
        ],
      );
      await tester.pumpWidget(
        wrapTestApp(
          controller: controller,
          screenSize: const Size(430, 932),
          child: const TimetableScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Week'), findsOneWidget);
      expect(find.text('Day'), findsOneWidget);
      expect(find.text('1 clash'), findsOneWidget);
      expect(find.text('Math'), findsOneWidget);
      expect(find.text('Physics'), findsOneWidget);

      await tester.tap(find.text('Day'));
      await tester.pumpAndSettle();
      expect(find.text('1 overlapping pair on Wednesday'), findsOneWidget);

      // Select Friday (free day)
      await tester.tap(find.text('Fr'));
      await tester.pumpAndSettle();
      expect(find.text('Free Friday'), findsOneWidget);
    });

    testWidgets('tapping weekday header in Week view drills into Day view', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(id: 1, subject: 'History', day: DayOfWeek.monday),
        ],
      );
      await tester.pumpWidget(
        wrapTestApp(controller: controller, child: const TimetableScreen()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mon'));
      await tester.pumpAndSettle();
      expect(controller.selectedTimetableDay, DayOfWeek.monday);
      expect(find.text('History'), findsOneWidget);
    });
  });
}
