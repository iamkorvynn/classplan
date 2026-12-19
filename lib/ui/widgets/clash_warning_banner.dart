import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/motion_config.dart';
import '../../core/motion/motion_curves.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/class_session.dart';

/// Animated warning banner surfacing overlapping class schedules.
class ClashWarningBanner extends StatelessWidget {
  const ClashWarningBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.compact = false,
  });

  factory ClashWarningBanner.forConflicts({
    Key? key,
    required List<ClassSession> conflicts,
    required bool use24Hour,
    VoidCallback? onTap,
    bool compact = false,
  }) {
    final first = conflicts.first;
    final count = conflicts.length;
    final title = count == 1
        ? 'Overlaps with ${first.subject}'
        : 'Overlaps with $count classes';
    final subtitle = count == 1
        ? '${first.dayOfWeek.shortName} • ${first.formatTimeRange(use24Hour: use24Hour)}'
        : conflicts.map((c) => c.subject).take(3).join(', ');
    return ClashWarningBanner(
      key: key,
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      compact: compact,
    );
  }

  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark
        ? const Color(0xFF3A2410)
        : const Color(0xFFFFF4E5);
    final border = isDark
        ? const Color(0xFF8C5319)
        : const Color(0xFFF2C17D);
    final accent = isDark
        ? const Color(0xFFFFB74D)
        : const Color(0xFFB45309);

    final banner = Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 2,
            vertical: compact ? AppSpacing.xs + 2 : AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Icon(
                PhosphorIcons.warningFill,
                size: compact ? 18 : 22,
                color: accent,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: accent,
                        fontSize: compact ? 13 : 14,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(PhosphorIcons.caretRight, size: 16, color: accent),
            ],
          ),
        ),
      ),
    );

    if (MotionConfig.reduceMotion(context)) return banner;

    return banner
        .animate()
        .fadeIn(duration: MotionConfig.fast, curve: MotionCurves.emphasizedDecel)
        .slideY(begin: -0.1, end: 0, duration: MotionConfig.medium);
  }
}
