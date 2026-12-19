import 'class_session.dart';

/// Status of the Today view's hero countdown card.
enum CountdownStatus {
  empty,
  inProgress,
  upcomingToday,
  upcomingLater,
  allDoneToday,
}

/// Snapshot of the current or next upcoming class relative to a moment in time.
class CountdownState {
  const CountdownState({
    required this.status,
    this.session,
    this.nextSession,
    this.remaining,
    this.elapsedFraction = 0.0,
    this.daysAway = 0,
  });

  static const CountdownState empty = CountdownState(
    status: CountdownStatus.empty,
  );

  final CountdownStatus status;

  /// Active class when [status] is [CountdownStatus.inProgress], or upcoming
  /// class when [status] is [CountdownStatus.upcomingToday] / [upcomingLater].
  final ClassSession? session;

  /// Following class queued after the current one (if any today).
  final ClassSession? nextSession;

  /// Time remaining until class ends (when inProgress) or starts (when upcoming).
  final Duration? remaining;

  /// Progress fraction 0.0..1.0 for ring/bar display.
  final double elapsedFraction;

  /// Number of calendar days away when [status] is [CountdownStatus.upcomingLater].
  final int daysAway;
}
