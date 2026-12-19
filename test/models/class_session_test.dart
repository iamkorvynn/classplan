import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/models/class_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('ClassSession derived getters', () {
    test('durationMinutes computes difference and clamps negative', () {
      final s = makeSession(start: 9 * 60, end: 10 * 60 + 30);
      expect(s.durationMinutes, 90);
      expect(s.formattedDuration, '1h 30m');

      final invalid = makeSession(start: 10 * 60, end: 9 * 60);
      expect(invalid.durationMinutes, 0);
    });

    test('subjectKey trims and lowercases subject', () {
      final s = makeSession(subject: '  Organic Chemistry  ');
      expect(s.subjectKey, 'organic chemistry');
    });

    test('formatTimeRange respects 12h and 24h flags', () {
      final s = makeSession(start: 13 * 60, end: 14 * 60 + 15);
      expect(s.formatTimeRange(), '1:00 PM – 2:15 PM');
      expect(s.formatTimeRange(use24Hour: true), '13:00 – 14:15');
    });
  });

  group('ClassSession clash helpers', () {
    test('does not clash with itself when ids match', () {
      final a = makeSession(id: 1, day: DayOfWeek.monday, start: 540, end: 600);
      final b = makeSession(id: 1, day: DayOfWeek.monday, start: 540, end: 600);
      expect(a.clashesWith(b), isFalse);
      expect(a.overlapWith(b), 0);
    });

    test('does not clash across different days', () {
      final a = makeSession(id: 1, day: DayOfWeek.monday, start: 540, end: 600);
      final b = makeSession(id: 2, day: DayOfWeek.tuesday, start: 540, end: 600);
      expect(a.clashesWith(b), isFalse);
      expect(a.overlapWith(b), 0);
    });

    test('back-to-back classes on same day do not clash', () {
      final a = makeSession(id: 1, start: 540, end: 600);
      final b = makeSession(id: 2, start: 600, end: 660);
      expect(a.clashesWith(b), isFalse);
    });

    test('overlapping classes report exact overlapMinutes', () {
      final a = makeSession(id: 1, start: 540, end: 630);
      final b = makeSession(id: 2, start: 600, end: 690);
      expect(a.clashesWith(b), isTrue);
      expect(a.overlapWith(b), 30);
      expect(b.overlapWith(a), 30);
    });
  });

  group('ClassSession copyWith and serialization', () {
    test('copyWith updates selected fields and can clearId', () {
      final orig = makeSession(id: 7, subject: 'Math', room: 'A1');
      final updated = orig.copyWith(subject: 'Physics', reminderEnabled: false);
      expect(updated.id, 7);
      expect(updated.subject, 'Physics');
      expect(updated.room, 'A1');
      expect(updated.reminderEnabled, isFalse);

      final cleared = updated.copyWith(clearId: true);
      expect(cleared.id, isNull);
    });

    test('toMap trims text fields and encodes booleans as 0/1', () {
      final session = makeSession(
        id: 4,
        subject: '  History  ',
        teacher: ' Prof. Sen ',
        room: ' H-12 ',
        day: DayOfWeek.thursday,
        start: 600,
        end: 690,
        colorIndex: 5,
        notes: ' Essay due ',
        reminderEnabled: false,
      );
      final map = session.toMap();
      expect(map, {
        'id': 4,
        'subject': 'History',
        'teacher': 'Prof. Sen',
        'room': 'H-12',
        'day_of_week': 4,
        'start_minutes': 600,
        'end_minutes': 690,
        'color_index': 5,
        'notes': 'Essay due',
        'reminder_enabled': 0,
      });

      final noId = session.toMap(includeId: false);
      expect(noId.containsKey('id'), isFalse);
    });

    test('fromMap roundtrips cleanly and tolerates missing optional fields', () {
      final orig = makeSession(
        id: 9,
        subject: 'Biology',
        teacher: 'Dr. Roy',
        room: 'Lab 2',
        day: DayOfWeek.friday,
        start: 780,
        end: 870,
        colorIndex: 3,
        notes: 'Bring slides',
        reminderEnabled: true,
      );
      expect(ClassSession.fromMap(orig.toMap()), orig);

      final minimal = ClassSession.fromMap(const {});
      expect(minimal.subject, '');
      expect(minimal.dayOfWeek, DayOfWeek.monday);
      expect(minimal.startMinutes, 0);
      expect(minimal.endMinutes, 60);
      expect(minimal.reminderEnabled, isTrue);
    });

    test('equality, hashCode, and toString behave consistently', () {
      final a = makeSession(id: 1, subject: 'CS101');
      final b = makeSession(id: 1, subject: 'CS101');
      final c = makeSession(id: 2, subject: 'CS101');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(a.toString(), contains('CS101'));
      expect(a.toString(), contains('Mon'));
    });
  });
}
