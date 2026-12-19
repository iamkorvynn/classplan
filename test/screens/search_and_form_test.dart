import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/ui/screens/class_detail_sheet.dart';
import 'package:classplan/ui/screens/class_form_sheet.dart';
import 'package:classplan/ui/screens/search_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('SearchClassesScreen', () {
    testWidgets('filters by query, day chip, and clash chip', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(
            id: 1,
            subject: 'Calculus',
            teacher: 'Dr. Euler',
            room: 'M-101',
            day: DayOfWeek.monday,
            start: 540,
            end: 630,
          ),
          makeSession(
            id: 2,
            subject: 'Geometry',
            teacher: 'Dr. Euclid',
            room: 'M-102',
            day: DayOfWeek.monday,
            start: 600,
            end: 660,
          ),
          makeSession(
            id: 3,
            subject: 'Chemistry',
            teacher: 'Dr. Curie',
            room: 'C-201',
            day: DayOfWeek.friday,
            start: 600,
            end: 660,
          ),
        ],
      );
      await tester.pumpWidget(
        wrapTestApp(controller: controller, child: const SearchClassesScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('3 results'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'curie');
      await tester.pumpAndSettle();
      expect(find.text('1 result'), findsOneWidget);
      expect(find.text('Chemistry'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('3 results'), findsOneWidget);

      await tester.tap(find.text('Clashes only'));
      await tester.pumpAndSettle();
      expect(find.text('2 results'), findsOneWidget);
    });
  });

  group('ClassFormSheet', () {
    testWidgets('validates required subject and saves new class cleanly', (tester) async {
      final controller = await makeInitializedController();
      await tester.pumpWidget(
        wrapTestApp(
          controller: controller,
          screenSize: const Size(430, 1100),
          child: Builder(
            builder: (ctx) => TextButton(
              onPressed: () => showClassFormSheet(
                context: ctx,
                initialDay: DayOfWeek.tuesday,
              ),
              child: const Text('Open Form'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();

      // Submitting empty form shows validation message
      await tester.ensureVisible(find.text('Add to timetable'));
      await tester.tap(find.text('Add to timetable'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter a subject name.'), findsOneWidget);

      await tester.ensureVisible(find.widgetWithText(TextFormField, 'Subject *'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject *'),
        'Linear Algebra',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Room'),
        'Hall C',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Teacher'),
        'Prof. Rao',
      );
      await tester.ensureVisible(find.text('Add to timetable'));
      await tester.tap(find.text('Add to timetable'));
      await tester.pumpAndSettle();

      expect(controller.sessions.length, 1);
      expect(controller.sessions.single.subject, 'Linear Algebra');
      expect(controller.sessions.single.dayOfWeek, DayOfWeek.tuesday);
    });

    testWidgets('shows live clash warning when time slot overlaps existing class', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(
            id: 1,
            subject: 'Existing Class',
            day: DayOfWeek.wednesday,
            start: 9 * 60,
            end: 10 * 60,
          ),
        ],
      );
      await tester.pumpWidget(
        wrapTestApp(
          controller: controller,
          screenSize: const Size(430, 1100),
          child: Builder(
            builder: (ctx) => TextButton(
              onPressed: () => showClassFormSheet(
                context: ctx,
                initialDay: DayOfWeek.wednesday,
                initialStartMinutes: 9 * 60 + 30,
                initialEndMinutes: 10 * 60 + 30,
              ),
              child: const Text('Add Clash'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Add Clash'));
      await tester.pumpAndSettle();

      expect(find.text('Overlaps with Existing Class'), findsOneWidget);
      expect(find.text('Add with clash'), findsOneWidget);
    });
  });

  group('ClassDetailSheet', () {
    testWidgets('deletes class after confirmation and restores via Undo snackbar', (tester) async {
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(
            id: 1,
            subject: 'Operating Systems',
            room: 'Lab A',
            teacher: 'Dr. Nair',
            notes: 'Bring laptop',
          ),
        ],
      );
      await tester.pumpWidget(
        wrapTestApp(
          controller: controller,
          child: Builder(
            builder: (ctx) => TextButton(
              onPressed: () => showClassDetailSheet(
                context: ctx,
                session: controller.sessions.single,
              ),
              child: const Text('Inspect'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Inspect'));
      await tester.pumpAndSettle();

      expect(find.text('Operating Systems'), findsOneWidget);
      expect(find.text('Bring laptop'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete class'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(controller.sessions, isEmpty);

      expect(find.text('Undo'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(controller.sessions.length, 1);
      expect(controller.sessions.single.subject, 'Operating Systems');
    });
  });
}
