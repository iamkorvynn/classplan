/// ISO weekday representation (Monday = 1 .. Sunday = 7) used throughout ClassPlan.
enum DayOfWeek {
  monday(1, 'Monday', 'Mon', 'M'),
  tuesday(2, 'Tuesday', 'Tue', 'T'),
  wednesday(3, 'Wednesday', 'Wed', 'W'),
  thursday(4, 'Thursday', 'Thu', 'T'),
  friday(5, 'Friday', 'Fri', 'F'),
  saturday(6, 'Saturday', 'Sat', 'S'),
  sunday(7, 'Sunday', 'Sun', 'S');

  const DayOfWeek(this.isoValue, this.fullName, this.shortName, this.initial);

  final int isoValue;
  final String fullName;
  final String shortName;
  final String initial;

  /// Whether this day falls on the standard weekend.
  bool get isWeekend => this == DayOfWeek.saturday || this == DayOfWeek.sunday;

  /// Returns the next weekday wrapping from Sunday back to Monday.
  DayOfWeek get next => fromIso(isoValue == 7 ? 1 : isoValue + 1);

  /// Returns the previous weekday wrapping from Monday back to Sunday.
  DayOfWeek get previous => fromIso(isoValue == 1 ? 7 : isoValue - 1);

  /// Distance in days (0..6) from `this` forward to [other].
  int daysUntil(DayOfWeek other) => (other.isoValue - isoValue + 7) % 7;

  /// Resolves an ISO weekday (1..7) to [DayOfWeek].
  static DayOfWeek fromIso(int value) {
    for (final day in DayOfWeek.values) {
      if (day.isoValue == value) return day;
    }
    throw ArgumentError.value(value, 'value', 'Expected ISO weekday in 1..7');
  }

  /// Resolves a [DateTime]'s weekday to [DayOfWeek].
  static DayOfWeek fromDateTime(DateTime dateTime) => fromIso(dateTime.weekday);

  /// Ordered week starting from [startDay] (defaults to Monday).
  static List<DayOfWeek> orderedFrom([DayOfWeek startDay = DayOfWeek.monday]) {
    final startIndex = DayOfWeek.values.indexOf(startDay);
    return [
      for (var i = 0; i < DayOfWeek.values.length; i++)
        DayOfWeek.values[(startIndex + i) % DayOfWeek.values.length],
    ];
  }
}
