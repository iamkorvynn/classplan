import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../icons/phosphor_icons.dart';
import 'motion_config.dart';
import 'motion_curves.dart';

/// Animated checkmark or error feedback icon badge.
class FeedbackBadge extends StatelessWidget {
  const FeedbackBadge({
    super.key,
    required this.isSuccess,
    this.size = 44,
  });

  final bool isSuccess;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = isSuccess
        ? scheme.primaryContainer
        : scheme.errorContainer;
    final fg = isSuccess ? scheme.primary : scheme.error;
    final icon = isSuccess
        ? PhosphorIcons.checkCircleFill
        : PhosphorIcons.warningCircleFill;

    final widget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, size: size * 0.56, color: fg),
    );

    if (MotionConfig.reduceMotion(context)) return widget;

    return widget
        .animate()
        .scale(
          begin: const Offset(0.5, 0.5),
          end: const Offset(1, 1),
          duration: const Duration(milliseconds: 340),
          curve: MotionCurves.snappySpring,
        )
        .fadeIn(duration: const Duration(milliseconds: 180));
  }
}
