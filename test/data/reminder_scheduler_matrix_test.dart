import 'package:classplan/core/constants/app_constants.dart';
import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/notifications/reminder_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  final anchor = DateTime(2026, 12, 19, 10, 0); // Saturday 10:00 AM

  group('ReminderScheduler 7x7 weekday x leadTime matrix', () {
    for (final day in DayOfWeek.values) {
      for (final lead in AppConstants.reminderLeadTimeOptions) {
        test('${day.shortName} with ${lead}m lead always schedules strictly after now', () {
          final session = makeSession(
            id: day.isoValue * 100 + lead,
            day: day,
            start: 10 * 60 + 30,
            end: 11 * 60 + 30,
          );
          final trigger = ReminderScheduler.nextTriggerDateTime(
            session: session,
            leadMinutes: lead,
            now: anchor,
          );
          expect(trigger.isAfter(anchor), isTrue);
          expect(trigger.difference(anchor).inDays, lessThanOrEqualTo(7));
          final classStart = trigger.add(Duration(minutes: lead));
          expect(classStart.weekday, day.isoValue);
          expect(classStart.hour, 10);
          expect(classStart.minute, 30);
        });
      }
    }
  });
}
