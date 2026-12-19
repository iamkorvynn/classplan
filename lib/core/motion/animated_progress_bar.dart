import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'motion_config.dart';
import 'motion_curves.dart';

/// Animated rounded progress bar filling smoothly to [fraction].
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.fraction,
    this.height = 10,
    this.color,
    this.trackColor,
    this.duration = const Duration(milliseconds: 560),
    this.delay = Duration.zero,
  });

  final double fraction;
  final double height;
  final Color? color;
  final Color? trackColor;
  final Duration duration;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = color ?? scheme.primary;
    final track = trackColor ?? active.withValues(alpha: 0.14);
    final target = fraction.clamp(0.0, 1.0);
    final effectiveDuration = MotionConfig.duration(context, duration);

    Widget bar(double value) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: Container(
          height: height,
          width: double.infinity,
          color: track,
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: active,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
            ),
          ),
        ),
      );
    }

    if (effectiveDuration == Duration.zero) {
      return bar(target);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: target),
      duration: effectiveDuration,
      curve: MotionCurves.emphasizedDecel,
      builder: (context, value, _) => bar(value),
    );
  }
}
