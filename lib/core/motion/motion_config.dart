import 'package:flutter/widgets.dart';

/// Central motion policy respecting `MediaQuery.disableAnimations` and allowing
/// widget tests to disable ambient repeating loops so `pumpAndSettle` completes.
abstract final class MotionConfig {
  /// Optional global override used by test harnesses to suppress infinite loops.
  static bool? ambientLoopsOverride;

  /// Returns true when the user enabled reduced motion in OS accessibility settings.
  static bool reduceMotion(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  /// Returns true when non-essential ambient loops (shimmer repeat, idle float) may run.
  static bool allowAmbientLoops(BuildContext context) {
    if (reduceMotion(context)) return false;
    final scope = context.dependOnInheritedWidgetOfExactType<MotionScope>();
    if (scope != null) return scope.allowAmbientLoops;
    return ambientLoopsOverride ?? true;
  }

  /// Returns [normal] when motion is enabled, or [Duration.zero] when reduced.
  static Duration duration(BuildContext context, Duration normal) {
    return reduceMotion(context) ? Duration.zero : normal;
  }

  static const Duration fast = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration counter = Duration(milliseconds: 620);
  static const Duration splash = Duration(milliseconds: 1100);
}

/// Optional subtree override controlling ambient repeating animations.
class MotionScope extends InheritedWidget {
  const MotionScope({
    super.key,
    required this.allowAmbientLoops,
    required super.child,
  });

  final bool allowAmbientLoops;

  @override
  bool updateShouldNotify(MotionScope oldWidget) =>
      allowAmbientLoops != oldWidget.allowAmbientLoops;
}
