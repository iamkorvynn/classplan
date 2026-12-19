import '../../core/constants/app_constants.dart';
import '../../core/constants/day_of_week.dart';
import '../models/class_session.dart';
import 'clash_detector.dart';

/// Structured validation result returned by [ClassValidator].
class ClassValidationResult {
  const ClassValidationResult({
    this.subjectError,
    this.teacherError,
    this.roomError,
    this.notesError,
    this.timeError,
    this.clashes = const [],
  });

  final String? subjectError;
  final String? teacherError;
  final String? roomError;
  final String? notesError;
  final String? timeError;
  final List<ClassSession> clashes;

  bool get isValid =>
      subjectError == null &&
      teacherError == null &&
      roomError == null &&
      notesError == null &&
      timeError == null;

  bool get hasClashWarning => clashes.isNotEmpty;
}

/// Pure field and time-slot validator for adding/editing class sessions.
abstract final class ClassValidator {
  static String? validateSubject(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Please enter a subject name.';
    }
    if (trimmed.length > AppConstants.maxSubjectLength) {
      return 'Subject name must be ${AppConstants.maxSubjectLength} characters or fewer.';
    }
    return null;
  }

  static String? validateTeacher(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.length > AppConstants.maxTeacherLength) {
      return 'Teacher name must be ${AppConstants.maxTeacherLength} characters or fewer.';
    }
    return null;
  }

  static String? validateRoom(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.length > AppConstants.maxRoomLength) {
      return 'Room label must be ${AppConstants.maxRoomLength} characters or fewer.';
    }
    return null;
  }

  static String? validateNotes(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.length > AppConstants.maxNotesLength) {
      return 'Notes must be ${AppConstants.maxNotesLength} characters or fewer.';
    }
    return null;
  }

  static String? validateTimeRange(int startMinutes, int endMinutes) {
    if (startMinutes < 0 || startMinutes >= 1440) {
      return 'Start time must be a valid time of day.';
    }
    if (endMinutes <= 0 || endMinutes > 1440) {
      return 'End time must be a valid time of day.';
    }
    if (endMinutes <= startMinutes) {
      return 'End time must be after start time.';
    }
    final duration = endMinutes - startMinutes;
    if (duration < AppConstants.minClassDurationMinutes) {
      return 'Class must be at least ${AppConstants.minClassDurationMinutes} minutes long.';
    }
    if (duration > AppConstants.maxClassDurationMinutes) {
      return 'Class duration cannot exceed ${AppConstants.maxClassDurationMinutes ~/ 60} hours.';
    }
    return null;
  }

  static ClassValidationResult validate({
    required String subject,
    required String teacher,
    required String room,
    required String notes,
    required DayOfWeek dayOfWeek,
    required int startMinutes,
    required int endMinutes,
    Iterable<ClassSession> existing = const [],
    int? ignoreId,
  }) {
    final timeError = validateTimeRange(startMinutes, endMinutes);
    final clashes = timeError == null
        ? ClashDetector.findConflicts(
            existing: existing,
            dayOfWeek: dayOfWeek,
            startMinutes: startMinutes,
            endMinutes: endMinutes,
            ignoreId: ignoreId,
          )
        : const <ClassSession>[];

    return ClassValidationResult(
      subjectError: validateSubject(subject),
      teacherError: validateTeacher(teacher),
      roomError: validateRoom(room),
      notesError: validateNotes(notes),
      timeError: timeError,
      clashes: clashes,
    );
  }
}
