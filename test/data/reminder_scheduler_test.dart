import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/notifications/reminder_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  // Wednesday, 16 Dec 2026 at 10:00 AM
  final wed1000 = DateTime(2026, 12, 16, 10, 0);

  group('ReminderScheduler.nextTriggerDateTime', () {
    test('schedules later same day when trigger time is in the future', () {
      final session = makeSession(
        day: DayOfWeek.wednesday,
        start: 11 * 60,
        end: 12 * 60,
      );
      final trigger = ReminderScheduler.nextTriggerDateTime(
        session: session,
        leadMinutes: 15,
        now: wed1000,
      );
      expect(trigger, DateTime(2026, 12, 16, 10, 45));
    });

    test('rolls over to next week if today reminder time already passed', () {
      final session = makeSession(
        day: DayOfWeek.wednesday,
        start: 10 * 60 + 10,
        end: 11 * 60,
      );
      final trigger = ReminderScheduler.nextTriggerDateTime(
        session: session,
        leadMinutes: 15,
        now: wed1000,
      );
      expect(trigger, DateTime(2026, 12, 23, 9, 55));
    });

    test('rolls over to next week when trigger equals now exactly', () {
      final session = makeSession(
        day: DayOfWeek.wednesday,
        start: 10 * 60 + 10,
        end: 11 * 60,
      );
      final trigger = ReminderScheduler.nextTriggerDateTime(
        session: session,
        leadMinutes: 10,
        now: wed1000,
      );
      expect(trigger, DateTime(2026, 12, 23, 10, 0));
    });

    test('schedules upcoming day in same week accurately', () {
      final session = makeSession(
        day: DayOfWeek.friday,
        start: 9 * 60,
        end: 10 * 60,
      );
      final trigger = ReminderScheduler.nextTriggerDateTime(
        session: session,
        leadMinutes: 30,
        now: wed1000,
      );
      expect(trigger, DateTime(2026, 12, 18, 8, 30));
    });

    test('wraps past Sunday to Monday cleanly', () {
      final session = makeSession(
        day: DayOfWeek.monday,
        start: 8 * 60,
        end: 9 * 60,
      );
      final trigger = ReminderScheduler.nextTriggerDateTime(
        session: session,
        leadMinutes: 20,
        now: wed1000,
      );
      expect(trigger, DateTime(2026, 12, 21, 7, 40));
    });

    test('clamps leadMinutes between 0 and 180', () {
      final session = makeSession(
        day: DayOfWeek.thursday,
        start: 12 * 60,
        end: 13 * 60,
      );
      expect(
        ReminderScheduler.nextTriggerDateTime(
          session: session,
          leadMinutes: -10,
          now: wed1000,
        ),
        DateTime(2026, 12, 17, 12, 0),
      );
      expect(
        ReminderScheduler.nextTriggerDateTime(
          session: session,
          leadMinutes: 500,
          now: wed1000,
        ),
        DateTime(2026, 12, 17, 9, 0),
      );
    });
  });

  group('ReminderScheduler ids and copy', () {
    test('notificationIdForValue always returns positive bounded id', () {
      expect(ReminderScheduler.notificationIdForValue(0), 1);
      expect(ReminderScheduler.notificationIdForValue(42), 43);
      expect(ReminderScheduler.notificationIdForValue(-42), 43);
      expect(ReminderScheduler.notificationIdForValue(2000000000), 1);
    });

    test('notificationIdFor matches notificationIdForValue for persisted id', () {
      final s = makeSession(id: 17);
      expect(
        ReminderScheduler.notificationIdFor(s),
        ReminderScheduler.notificationIdForValue(17),
      );
    });

    test('buildTitle handles zero and positive lead time', () {
      final s = makeSession(subject: 'Physics');
      expect(ReminderScheduler.buildTitle(s, 0), 'Physics starts now');
      expect(ReminderScheduler.buildTitle(s, 10), 'Physics in 10 min');
    });

    test('buildBody composes room, teacher, or weekday fallback', () {
      expect(
        ReminderScheduler.buildBody(
          makeSession(room: 'B-12', teacher: 'Dr. Roy', day: DayOfWeek.tuesday),
        ),
        'Room B-12 • Dr. Roy',
      );
      expect(
        ReminderScheduler.buildBody(
          makeSession(room: 'Lab 4', teacher: '  ', day: DayOfWeek.tuesday),
        ),
        'Room Lab 4',
      );
      expect(
        ReminderScheduler.buildBody(
          makeSession(room: '', teacher: 'Dr. Roy', day: DayOfWeek.tuesday),
        ),
        'Dr. Roy',
      );
      expect(
        ReminderScheduler.buildBody(
          makeSession(room: '', teacher: '', day: DayOfWeek.friday),
        ),
        'Friday class reminder',
      );
    });
  });
}
