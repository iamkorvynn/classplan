import 'package:classplan/core/constants/app_constants.dart';
import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/services/class_validator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('ClassValidator field checks', () {
    test('validateSubject rejects blank and overly long values', () {
      expect(ClassValidator.validateSubject(null), isNotNull);
      expect(ClassValidator.validateSubject(''), isNotNull);
      expect(ClassValidator.validateSubject('   '), isNotNull);
      expect(
        ClassValidator.validateSubject('a' * (AppConstants.maxSubjectLength + 1)),
        isNotNull,
      );
      expect(
        ClassValidator.validateSubject('a' * AppConstants.maxSubjectLength),
        isNull,
      );
      expect(ClassValidator.validateSubject('Calculus'), isNull);
    });

    test('validateTeacher allows empty and enforces max length', () {
      expect(ClassValidator.validateTeacher(null), isNull);
      expect(ClassValidator.validateTeacher(''), isNull);
      expect(ClassValidator.validateTeacher('Dr. Smith'), isNull);
      expect(
        ClassValidator.validateTeacher('t' * (AppConstants.maxTeacherLength + 1)),
        isNotNull,
      );
    });

    test('validateRoom allows empty and enforces max length', () {
      expect(ClassValidator.validateRoom(null), isNull);
      expect(ClassValidator.validateRoom(''), isNull);
      expect(ClassValidator.validateRoom('Lab 3B'), isNull);
      expect(
        ClassValidator.validateRoom('r' * (AppConstants.maxRoomLength + 1)),
        isNotNull,
      );
    });

    test('validateNotes allows empty and enforces max length', () {
      expect(ClassValidator.validateNotes(null), isNull);
      expect(ClassValidator.validateNotes('Bring lab coat'), isNull);
      expect(
        ClassValidator.validateNotes('n' * (AppConstants.maxNotesLength + 1)),
        isNotNull,
      );
    });
  });

  group('ClassValidator.validateTimeRange', () {
    test('rejects invalid start or end bounds', () {
      expect(ClassValidator.validateTimeRange(-1, 60), isNotNull);
      expect(ClassValidator.validateTimeRange(1440, 1460), isNotNull);
      expect(ClassValidator.validateTimeRange(60, 0), isNotNull);
      expect(ClassValidator.validateTimeRange(60, 1441), isNotNull);
    });

    test('rejects equal or reversed times', () {
      expect(ClassValidator.validateTimeRange(600, 600), isNotNull);
      expect(ClassValidator.validateTimeRange(660, 600), isNotNull);
    });

    test('enforces minimum and maximum duration', () {
      expect(ClassValidator.validateTimeRange(600, 610), isNotNull);
      expect(ClassValidator.validateTimeRange(600, 615), isNull);
      expect(ClassValidator.validateTimeRange(0, 720), isNull);
      expect(ClassValidator.validateTimeRange(0, 721), isNotNull);
    });

    test('accepts class ending exactly at midnight (1440)', () {
      expect(ClassValidator.validateTimeRange(1380, 1440), isNull);
    });
  });

  group('ClassValidator.validate composite', () {
    final existing = [
      makeSession(id: 10, subject: 'OS', day: DayOfWeek.monday, start: 540, end: 630),
    ];

    test('valid non-clashing draft passes cleanly', () {
      final res = ClassValidator.validate(
        subject: 'Networks',
        teacher: 'Dr. Nair',
        room: 'C-101',
        notes: '',
        dayOfWeek: DayOfWeek.monday,
        startMinutes: 630,
        endMinutes: 720,
        existing: existing,
      );
      expect(res.isValid, isTrue);
      expect(res.hasClashWarning, isFalse);
      expect(res.clashes, isEmpty);
    });

    test('valid clashing draft flags warning without invalidating', () {
      final res = ClassValidator.validate(
        subject: 'Networks',
        teacher: '',
        room: '',
        notes: '',
        dayOfWeek: DayOfWeek.monday,
        startMinutes: 600,
        endMinutes: 660,
        existing: existing,
      );
      expect(res.isValid, isTrue);
      expect(res.hasClashWarning, isTrue);
      expect(res.clashes.single.id, 10);
    });

    test('ignoreId skips self-clash when editing', () {
      final res = ClassValidator.validate(
        subject: 'OS',
        teacher: '',
        room: '',
        notes: '',
        dayOfWeek: DayOfWeek.monday,
        startMinutes: 540,
        endMinutes: 630,
        existing: existing,
        ignoreId: 10,
      );
      expect(res.isValid, isTrue);
      expect(res.hasClashWarning, isFalse);
    });

    test('skips clash lookup when timeRange is invalid', () {
      final res = ClassValidator.validate(
        subject: 'Bad Time',
        teacher: '',
        room: '',
        notes: '',
        dayOfWeek: DayOfWeek.monday,
        startMinutes: 630,
        endMinutes: 540,
        existing: existing,
      );
      expect(res.isValid, isFalse);
      expect(res.timeError, isNotNull);
      expect(res.clashes, isEmpty);
    });
  });
}
