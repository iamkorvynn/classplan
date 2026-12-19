import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/class_colors.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/subject_summary.dart';

/// Card summarizing one subject with its class count, hours, teachers, and days.
class SubjectTile extends StatelessWidget {
  const SubjectTile({
    super.key,
    required this.summary,
    this.onTap,
  });

  final SubjectSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = ClassColors.byIndex(summary.colorIndex).swatch;
    final isDark = theme.brightness == Brightness.dark;
    final clashColor = isDark
        ? const Color(0xFFFFB74D)
        : const Color(0xFFB45309);

    return PressableScale(
      onTap: onTap,
      pressedScale: 0.975,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  PhosphorIcons.bookOpenText,
                  size: 22,
                  color: color,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            summary.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (summary.hasClash) ...[
                          const SizedBox(width: 6),
                          Icon(
                            PhosphorIcons.warningFill,
                            size: 16,
                            color: clashColor,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      summary.teachers.isNotEmpty
                          ? summary.teachers.join(', ')
                          : summary.days.map((d) => d.shortName).join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _MiniChip(
                          label:
                              '${summary.classCount} '
                              '${summary.classCount == 1 ? 'class' : 'classes'}',
                          color: color,
                        ),
                        _MiniChip(
                          label:
                              '${TimeUtils.formatHoursDecimal(summary.totalMinutes)}/wk',
                          color: scheme.onSurfaceVariant,
                          neutral: true,
                        ),
                        for (final day in summary.days.take(4))
                          _MiniChip(
                            label: day.shortName,
                            color: scheme.onSurfaceVariant,
                            neutral: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                PhosphorIcons.caretRight,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.label,
    required this.color,
    this.neutral = false,
  });

  final String label;
  final Color color;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: neutral
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.7)
            : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: neutral ? scheme.onSurfaceVariant : color,
        ),
      ),
    );
  }
}
