import 'package:classplan/core/constants/app_constants.dart';
import 'package:classplan/data/services/class_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClassValidator duration boundary matrix', () {
    final validDurations = [15, 30, 45, 60, 90, 120, 180, 360, 720];
    for (final d in validDurations) {
      test('accepts duration ${d}m starting at 08:00', () {
        expect(ClassValidator.validateTimeRange(480, 480 + d), isNull);
      });
    }

    final invalidDurations = [-60, -1, 0, 1, 5, 10, 14, 721, 900];
    for (final d in invalidDurations) {
      test('rejects duration ${d}m starting at 08:00', () {
        expect(ClassValidator.validateTimeRange(480, 480 + d), isNotNull);
      });
    }
  });

  group('ClassValidator length boundary matrix', () {
    test('subject exact limit vs limit+1', () {
      expect(ClassValidator.validateSubject('x' * AppConstants.maxSubjectLength), isNull);
      expect(ClassValidator.validateSubject('x' * (AppConstants.maxSubjectLength + 1)), isNotNull);
    });

    test('teacher exact limit vs limit+1', () {
      expect(ClassValidator.validateTeacher('x' * AppConstants.maxTeacherLength), isNull);
      expect(ClassValidator.validateTeacher('x' * (AppConstants.maxTeacherLength + 1)), isNotNull);
    });

    test('room exact limit vs limit+1', () {
      expect(ClassValidator.validateRoom('x' * AppConstants.maxRoomLength), isNull);
      expect(ClassValidator.validateRoom('x' * (AppConstants.maxRoomLength + 1)), isNotNull);
    });

    test('notes exact limit vs limit+1', () {
      expect(ClassValidator.validateNotes('x' * AppConstants.maxNotesLength), isNull);
      expect(ClassValidator.validateNotes('x' * (AppConstants.maxNotesLength + 1)), isNotNull);
    });
  });
}
