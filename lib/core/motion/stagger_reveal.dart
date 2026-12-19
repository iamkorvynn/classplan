import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'motion_config.dart';
import 'motion_curves.dart';

/// Staggered fade + slide entrance powered by `flutter_animate`, automatically
/// bypassed when `MediaQuery.disableAnimations` is true.
class StaggerReveal extends StatelessWidget {
  const StaggerReveal({
    super.key,
    required this.index,
    required this.child,
    this.baseDelay = Duration.zero,
    this.stepDelay = const Duration(milliseconds: 45),
    this.offsetY = 0.08,
    this.duration = const Duration(milliseconds: 300),
  });

  final int index;
  final Widget child;
  final Duration baseDelay;
  final Duration stepDelay;
  final double offsetY;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (MotionConfig.reduceMotion(context)) return child;

    final clampedIndex = index.clamp(0, 10);
    final delay = baseDelay + stepDelay * clampedIndex;
    return child
        .animate(delay: delay)
        .fadeIn(duration: duration, curve: MotionCurves.emphasizedDecel)
        .slideY(
          begin: offsetY,
          end: 0,
          duration: duration,
          curve: MotionCurves.emphasizedDecel,
        );
  }
}
