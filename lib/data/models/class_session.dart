import '../../core/constants/day_of_week.dart';
import '../../core/utils/time_utils.dart';

/// Immutable scheduled class session persisted in local SQLite.
class ClassSession {
  const ClassSession({
    this.id,
    required this.subject,
    this.teacher = '',
    this.room = '',
    required this.dayOfWeek,
    required this.startMinutes,
    required this.endMinutes,
    this.colorIndex = 0,
    this.notes = '',
    this.reminderEnabled = true,
  });

  final int? id;
  final String subject;
  final String teacher;
  final String room;
  final DayOfWeek dayOfWeek;

  /// Minutes since midnight (0..1439).
  final int startMinutes;

  /// Minutes since midnight (1..1440), strictly greater than [startMinutes].
  final int endMinutes;

  /// Index into the curated `ClassColors.palette` list.
  final int colorIndex;

  final String notes;
  final bool reminderEnabled;

  /// Total duration in minutes.
  int get durationMinutes => (endMinutes - startMinutes).clamp(0, 1440);

  /// Normalized key for grouping sessions belonging to the same subject.
  String get subjectKey => subject.trim().toLowerCase();

  /// Returns true if this session strictly overlaps [other] on the same day.
  bool clashesWith(ClassSession other) {
    if (dayOfWeek != other.dayOfWeek) return false;
    if (id != null && other.id != null && id == other.id) return false;
    return TimeUtils.intervalsOverlap(
      startMinutes,
      endMinutes,
      other.startMinutes,
      other.endMinutes,
    );
  }

  /// Overlap duration in minutes with [other] (0 when no clash).
  int overlapWith(ClassSession other) {
    if (!clashesWith(other)) return 0;
    return TimeUtils.overlapMinutes(
      startMinutes,
      endMinutes,
      other.startMinutes,
      other.endMinutes,
    );
  }

  /// Formatted time range label (`9:00 AM – 10:30 AM` or `09:00 – 10:30`).
  String formatTimeRange({bool use24Hour = false}) =>
      TimeUtils.formatRange(startMinutes, endMinutes, use24Hour: use24Hour);

  /// Formatted duration label (`1h 30m`).
  String get formattedDuration => TimeUtils.formatDuration(durationMinutes);

  /// Returns a copy with updated fields.
  ClassSession copyWith({
    int? id,
    bool clearId = false,
    String? subject,
    String? teacher,
    String? room,
    DayOfWeek? dayOfWeek,
    int? startMinutes,
    int? endMinutes,
    int? colorIndex,
    String? notes,
    bool? reminderEnabled,
  }) {
    return ClassSession(
      id: clearId ? null : (id ?? this.id),
      subject: subject ?? this.subject,
      teacher: teacher ?? this.teacher,
      room: room ?? this.room,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      colorIndex: colorIndex ?? this.colorIndex,
      notes: notes ?? this.notes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }

  /// Serializes this session into a SQLite row map.
  Map<String, Object?> toMap({bool includeId = true}) {
    return {
      if (includeId && id != null) 'id': id,
      'subject': subject.trim(),
      'teacher': teacher.trim(),
      'room': room.trim(),
      'day_of_week': dayOfWeek.isoValue,
      'start_minutes': startMinutes,
      'end_minutes': endMinutes,
      'color_index': colorIndex,
      'notes': notes.trim(),
      'reminder_enabled': reminderEnabled ? 1 : 0,
    };
  }

  /// Deserializes a SQLite row map into a [ClassSession].
  factory ClassSession.fromMap(Map<String, Object?> map) {
    return ClassSession(
      id: map['id'] as int?,
      subject: (map['subject'] as String?) ?? '',
      teacher: (map['teacher'] as String?) ?? '',
      room: (map['room'] as String?) ?? '',
      dayOfWeek: DayOfWeek.fromIso((map['day_of_week'] as int?) ?? 1),
      startMinutes: (map['start_minutes'] as int?) ?? 0,
      endMinutes: (map['end_minutes'] as int?) ?? 60,
      colorIndex: (map['color_index'] as int?) ?? 0,
      notes: (map['notes'] as String?) ?? '',
      reminderEnabled: ((map['reminder_enabled'] as int?) ?? 1) == 1,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClassSession &&
        other.id == id &&
        other.subject == subject &&
        other.teacher == teacher &&
        other.room == room &&
        other.dayOfWeek == dayOfWeek &&
        other.startMinutes == startMinutes &&
        other.endMinutes == endMinutes &&
        other.colorIndex == colorIndex &&
        other.notes == notes &&
        other.reminderEnabled == reminderEnabled;
  }

  @override
  int get hashCode => Object.hash(
    id,
    subject,
    teacher,
    room,
    dayOfWeek,
    startMinutes,
    endMinutes,
    colorIndex,
    notes,
    reminderEnabled,
  );

  @override
  String toString() =>
      'ClassSession(id: $id, subject: $subject, day: ${dayOfWeek.shortName}, '
      '${TimeUtils.formatRange(startMinutes, endMinutes, use24Hour: true)})';
}
