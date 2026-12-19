import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/core/icons/phosphor_icons.dart';
import 'package:classplan/data/models/countdown_state.dart';
import 'package:classplan/data/models/subject_summary.dart';
import 'package:classplan/data/models/weekly_stats.dart';
import 'package:classplan/ui/widgets/app_snackbar.dart';
import 'package:classplan/ui/widgets/busiest_day_chart.dart';
import 'package:classplan/ui/widgets/clash_warning_banner.dart';
import 'package:classplan/ui/widgets/class_card.dart';
import 'package:classplan/ui/widgets/color_picker_row.dart';
import 'package:classplan/ui/widgets/confirm_delete_dialog.dart';
import 'package:classplan/ui/widgets/countdown_card.dart';
import 'package:classplan/ui/widgets/day_selector_strip.dart';
import 'package:classplan/ui/widgets/distribution_card.dart';
import 'package:classplan/ui/widgets/subject_tile.dart';
import 'package:classplan/ui/widgets/time_range_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('ClassCard', () {
    testWidgets('shows subject, time, room, teacher, and LIVE badge when active', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(
          child: ClassCard(
            session: makeSession(
              subject: 'Algorithms',
              room: 'Hall A',
              teacher: 'Dr. Rao',
              start: 540,
              end: 630,
            ),
            use24Hour: false,
            isActive: true,
            showDay: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Algorithms'), findsOneWidget);
      expect(find.text('LIVE'), findsOneWidget);
      expect(find.text('Hall A'), findsOneWidget);
      expect(find.text('Dr. Rao'), findsOneWidget);
      expect(find.textContaining('Mon • 9:00 AM'), findsOneWidget);
    });

    testWidgets('shows Clash pill and muted bell icon appropriately', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(
          child: Column(
            children: [
              ClassCard(
                session: makeSession(id: 1, subject: 'Conflict'),
                use24Hour: true,
                hasClash: true,
              ),
              ClassCard(
                session: makeSession(id: 2, subject: 'Muted', reminderEnabled: false),
                use24Hour: true,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Clash'), findsOneWidget);
      expect(find.byIcon(PhosphorIcons.bellSlash), findsOneWidget);
    });
  });

  group('ClashWarningBanner', () {
    testWidgets('forConflicts handles single and multiple overlapping sessions', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(
          child: Column(
            children: [
              ClashWarningBanner.forConflicts(
                conflicts: [makeSession(id: 1, subject: 'Physics')],
                use24Hour: false,
              ),
              ClashWarningBanner.forConflicts(
                conflicts: [
                  makeSession(id: 1, subject: 'Physics'),
                  makeSession(id: 2, subject: 'Chemistry'),
                ],
                use24Hour: true,
                compact: true,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Overlaps with Physics'), findsOneWidget);
      expect(find.text('Overlaps with 2 classes'), findsOneWidget);
    });
  });

  group('CountdownCard', () {
    testWidgets('renders inProgress, upcomingToday, allDoneToday, upcomingLater, and empty', (tester) async {
      final session = makeSession(subject: 'OS Lab', room: 'Lab 2', start: 600, end: 690);
      for (final status in CountdownStatus.values) {
        await tester.pumpWidget(
          wrapTestApp(
            child: CountdownCard(
              state: CountdownState(
                status: status,
                session: status == CountdownStatus.empty ? null : session,
                remaining: const Duration(minutes: 25),
                elapsedFraction: 0.4,
              ),
              use24Hour: false,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(find.byType(CountdownCard), findsOneWidget);
    });
  });

  group('ColorPickers & DaySelectorStrip', () {
    testWidgets('ClassColorPicker and AccentColorPicker call onSelected', (tester) async {
      int? pickedClass;
      int? pickedAccent;
      await tester.pumpWidget(
        wrapTestApp(
          child: Column(
            children: [
              ClassColorPicker(selectedIndex: 0, onSelected: (i) => pickedClass = i),
              AccentColorPicker(selectedIndex: 0, onSelected: (i) => pickedAccent = i),
            ],
          ),
        ),
      );
      await tester.tap(find.byTooltip('Teal').first);
      await tester.tap(find.byTooltip('Emerald').last);
      await tester.pumpAndSettle();
      expect(pickedClass, 1);
      expect(pickedAccent, 3);
    });

    testWidgets('DaySelectorStrip emits selected weekday on tap', (tester) async {
      DayOfWeek? selected;
      await tester.pumpWidget(
        wrapTestApp(
          child: DaySelectorStrip(
            selectedDay: DayOfWeek.monday,
            today: DayOfWeek.wednesday,
            classCounts: const {DayOfWeek.monday: 2, DayOfWeek.friday: 1},
            clashingDays: const {DayOfWeek.friday},
            onSelect: (d) => selected = d,
          ),
        ),
      );
      await tester.tap(find.text('Fr'));
      await tester.pumpAndSettle();
      expect(selected, DayOfWeek.friday);
    });
  });

  group('TimeRangeField, SubjectTile, Charts', () {
    testWidgets('TimeRangeField shows duration badge and error state', (tester) async {
      var startTapped = false;
      var endTapped = false;
      await tester.pumpWidget(
        wrapTestApp(
          child: TimeRangeField(
            startMinutes: 540,
            endMinutes: 630,
            use24Hour: false,
            onPickStart: () => startTapped = true,
            onPickEnd: () => endTapped = true,
          ),
        ),
      );
      expect(find.text('Duration: 1h 30m'), findsOneWidget);
      await tester.tap(find.text('Starts'));
      await tester.tap(find.text('Ends'));
      expect(startTapped, isTrue);
      expect(endTapped, isTrue);

      await tester.pumpWidget(
        wrapTestApp(
          child: TimeRangeField(
            startMinutes: 630,
            endMinutes: 540,
            use24Hour: true,
            errorText: 'End time must be after start time.',
            onPickStart: () {},
            onPickEnd: () {},
          ),
        ),
      );
      expect(find.text('End time must be after start time.'), findsOneWidget);
    });

    testWidgets('SubjectTile displays metadata and clash icon', (tester) async {
      final summary = SubjectSummary(
        key: 'physics',
        displayName: 'Physics',
        colorIndex: 1,
        sessions: [makeSession(subject: 'Physics', day: DayOfWeek.monday)],
        teachers: const ['Dr. Curie'],
        rooms: const ['Lab 1'],
        days: const [DayOfWeek.monday, DayOfWeek.thursday],
        totalMinutes: 120,
        hasClash: true,
      );
      await tester.pumpWidget(wrapTestApp(child: SubjectTile(summary: summary)));
      await tester.pumpAndSettle();
      expect(find.text('Physics'), findsOneWidget);
      expect(find.text('Dr. Curie'), findsOneWidget);
      expect(find.text('1 class'), findsOneWidget);
      expect(find.text('2h/wk'), findsOneWidget);
      expect(find.byIcon(PhosphorIcons.warningFill), findsOneWidget);
    });

    testWidgets('BusiestDayChart updates inspected day label on tap', (tester) async {
      final loads = [
        for (final d in DayOfWeek.values)
          DayLoad(
            day: d,
            classCount: d == DayOfWeek.tuesday ? 3 : (d == DayOfWeek.friday ? 1 : 0),
            totalMinutes: d == DayOfWeek.tuesday ? 180 : (d == DayOfWeek.friday ? 60 : 0),
            clashCount: 0,
          ),
      ];
      await tester.pumpWidget(
        wrapTestApp(
          child: BusiestDayChart(dayLoads: loads, busiestDay: DayOfWeek.tuesday),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Peak: Tue'), findsOneWidget);
      expect(find.textContaining('Tuesday: 3 classes'), findsOneWidget);
      await tester.tap(find.text('Fr'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Friday: 1 class'), findsOneWidget);
    });

    testWidgets('DistributionCard renders all buckets and percentages', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(
          child: const DistributionCard(
            buckets: [
              TimeOfDayBucket(
                label: 'Morning',
                rangeLabel: 'Before 12 PM',
                classCount: 2,
                totalMinutes: 120,
                fraction: 0.5,
              ),
              TimeOfDayBucket(
                label: 'Afternoon',
                rangeLabel: '12 PM – 5 PM',
                classCount: 1,
                totalMinutes: 60,
                fraction: 0.25,
              ),
              TimeOfDayBucket(
                label: 'Evening',
                rangeLabel: '5 PM onwards',
                classCount: 1,
                totalMinutes: 60,
                fraction: 0.25,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Morning'), findsOneWidget);
      expect(find.text('Afternoon'), findsOneWidget);
      expect(find.text('Evening'), findsOneWidget);
    });
  });

  group('Dialogs and Snackbars', () {
    testWidgets('showConfirmDeleteDialog returns true/false properly', (tester) async {
      bool? outcome;
      await tester.pumpWidget(
        wrapTestApp(
          child: Builder(
            builder: (ctx) => TextButton(
              onPressed: () async {
                outcome = await showConfirmDeleteDialog(
                  context: ctx,
                  title: 'Delete item?',
                  message: 'Cannot undo.',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(outcome, isFalse);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(outcome, isTrue);
    });

    testWidgets('AppSnackbar shows success, error, info, and triggers undo', (tester) async {
      var undone = false;
      await tester.pumpWidget(
        wrapTestApp(
          child: Builder(
            builder: (ctx) => Column(
              children: [
                TextButton(
                  onPressed: () => AppSnackbar.showSuccess(
                    ctx,
                    'Deleted Math',
                    actionLabel: 'Undo',
                    onAction: () => undone = true,
                  ),
                  child: const Text('Success'),
                ),
                TextButton(
                  onPressed: () => AppSnackbar.showError(ctx, 'Oops'),
                  child: const Text('Error'),
                ),
                TextButton(
                  onPressed: () => AppSnackbar.showInfo(ctx, 'Heads up'),
                  child: const Text('Info'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Success'));
      await tester.pumpAndSettle();
      expect(find.text('Deleted Math'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(undone, isTrue);

      await tester.tap(find.text('Error'));
      await tester.pumpAndSettle();
      expect(find.text('Oops'), findsOneWidget);

      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();
      expect(find.text('Heads up'), findsOneWidget);
    });
  });
}
