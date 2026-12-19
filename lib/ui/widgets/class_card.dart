import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/class_colors.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/class_session.dart';

/// Polished card representing one class session in lists and timelines.
class ClassCard extends StatelessWidget {
  const ClassCard({
    super.key,
    required this.session,
    required this.use24Hour,
    this.hasClash = false,
    this.isActive = false,
    this.showDay = false,
    this.remindersGloballyEnabled = true,
    this.onTap,
  });

  final ClassSession session;
  final bool use24Hour;
  final bool hasClash;
  final bool isActive;
  final bool showDay;
  final bool remindersGloballyEnabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colorOption = ClassColors.byIndex(session.colorIndex);
    final accent = colorOption.swatch;
    final isDark = theme.brightness == Brightness.dark;
    final clashColor = isDark
        ? const Color(0xFFFFB74D)
        : const Color(0xFFB45309);

    return PressableScale(
      onTap: onTap,
      pressedScale: 0.975,
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: hasClash
                ? clashColor.withValues(alpha: 0.65)
                : isActive
                ? accent.withValues(alpha: 0.7)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.10)
                      : Colors.black.withValues(alpha: 0.08)),
            width: (hasClash || isActive) ? 1.5 : 1,
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(AppSpacing.radiusLg - 1),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md - 2,
                    vertical: AppSpacing.sm + 2,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              session.subject,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          if (isActive)
                            _StatusPill(
                              label: 'LIVE',
                              color: accent,
                              icon: PhosphorIcons.clockFill,
                            )
                          else if (hasClash)
                            _StatusPill(
                              label: 'Clash',
                              color: clashColor,
                              icon: PhosphorIcons.warningFill,
                            )
                          else if (!session.reminderEnabled ||
                              !remindersGloballyEnabled)
                            Icon(
                              PhosphorIcons.bellSlash,
                              size: 16,
                              color: scheme.onSurfaceVariant.withValues(
                                alpha: 0.6,
                              ),
                            )
                          else
                            Icon(
                              PhosphorIcons.bell,
                              size: 16,
                              color: scheme.onSurfaceVariant.withValues(
                                alpha: 0.75,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MetaItem(
                            icon: PhosphorIcons.clock,
                            text: showDay
                                ? '${session.dayOfWeek.shortName} • '
                                      '${TimeUtils.formatRange(session.startMinutes, session.endMinutes, use24Hour: use24Hour)}'
                                : TimeUtils.formatRange(
                                    session.startMinutes,
                                    session.endMinutes,
                                    use24Hour: use24Hour,
                                  ),
                            color: accent,
                          ),
                          _MetaItem(
                            icon: PhosphorIcons.timer,
                            text: session.formattedDuration,
                          ),
                        ],
                      ),
                      if (session.room.trim().isNotEmpty ||
                          session.teacher.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: 4,
                          children: [
                            if (session.room.trim().isNotEmpty)
                              _MetaItem(
                                icon: PhosphorIcons.door,
                                text: session.room.trim(),
                              ),
                            if (session.teacher.trim().isNotEmpty)
                              _MetaItem(
                                icon: PhosphorIcons.chalkboardTeacher,
                                text: session.teacher.trim(),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = color ?? scheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color != null ? fg : scheme.onSurfaceVariant,
              fontWeight: color != null ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
