import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/motion_config.dart';
import '../../core/motion/motion_curves.dart';
import '../../core/theme/app_spacing.dart';

/// Brief animated splash screen displaying the ClassPlan emblem and wordmark.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduced = MotionConfig.reduceMotion(context);

    final emblem = Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary,
            Color.alphaBlend(
              Colors.white.withValues(alpha: 0.16),
              scheme.primary,
            ),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.30),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Icon(
        PhosphorIcons.calendarDotsFill,
        size: 48,
        color: scheme.onPrimary,
      ),
    );

    final title = Text(
      AppConstants.appName,
      style: theme.textTheme.headlineMedium?.copyWith(
        fontSize: 32,
        letterSpacing: -1.0,
      ),
    );

    final tagline = Text(
      AppConstants.appTagline,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    );

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              reduced
                  ? emblem
                  : emblem
                        .animate()
                        .scale(
                          begin: const Offset(0.7, 0.7),
                          end: const Offset(1.0, 1.0),
                          duration: const Duration(milliseconds: 500),
                          curve: MotionCurves.snappySpring,
                        )
                        .fadeIn(duration: const Duration(milliseconds: 300)),
              const SizedBox(height: AppSpacing.lg),
              reduced
                  ? title
                  : title
                        .animate(delay: const Duration(milliseconds: 120))
                        .fadeIn(duration: const Duration(milliseconds: 360))
                        .slideY(begin: 0.25, end: 0, curve: MotionCurves.emphasizedDecel),
              const SizedBox(height: AppSpacing.xs),
              reduced
                  ? tagline
                  : tagline
                        .animate(delay: const Duration(milliseconds: 220))
                        .fadeIn(duration: const Duration(milliseconds: 360))
                        .slideY(begin: 0.25, end: 0, curve: MotionCurves.emphasizedDecel),
            ],
          ),
        ),
      ),
    );
  }
}
