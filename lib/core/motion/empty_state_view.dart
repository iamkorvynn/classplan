import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'motion_config.dart';
import 'motion_curves.dart';
import 'pressable_scale.dart';

/// Animated empty state with a gentle hero Phosphor icon, concise message, and
/// optional primary CTA button. Safe under `pumpAndSettle` when reduced motion
/// or disabled ambient loops are active.
class EmptyStateView extends StatefulWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  State<EmptyStateView> createState() => _EmptyStateViewState();
}

class _EmptyStateViewState extends State<EmptyStateView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  bool _floating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final allow = MotionConfig.allowAmbientLoops(context);
    if (allow && !_floating) {
      _floating = true;
      _floatController.repeat(reverse: true);
    } else if (!allow && _floatController.isAnimating) {
      _floatController.stop();
      _floatController.value = 0.0;
      _floating = false;
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final reduced = MotionConfig.reduceMotion(context);

    final iconBadge = AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        final dy = _floating ? (-6.0 * _floatController.value) : 0.0;
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primaryContainer,
              scheme.primaryContainer.withValues(alpha: 0.55),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: scheme.primary.withValues(alpha: 0.16),
          ),
        ),
        child: Icon(widget.icon, size: 40, color: scheme.primary),
      ),
    );

    final content = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xxl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconBadge,
              const SizedBox(height: AppSpacing.lg),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              if (widget.actionLabel != null && widget.onAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                PressableScale(
                  onTap: widget.onAction,
                  child: FilledButton.icon(
                    onPressed: widget.onAction,
                    icon: widget.actionIcon != null
                        ? Icon(widget.actionIcon, size: 18)
                        : const SizedBox.shrink(),
                    label: Text(widget.actionLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (reduced) return content;

    return content
        .animate()
        .fadeIn(duration: MotionConfig.medium, curve: MotionCurves.emphasizedDecel)
        .scale(
          begin: const Offset(0.96, 0.96),
          end: const Offset(1, 1),
          duration: MotionConfig.medium,
          curve: MotionCurves.emphasizedDecel,
        );
  }
}
