import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/animated_progress_ring.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/class_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/countdown_state.dart';

/// Hero card displaying live progress for an active class or countdown to the
/// next upcoming class.
class CountdownCard extends StatelessWidget {
  const CountdownCard({
    super.key,
    required this.state,
    required this.use24Hour,
    this.onTapSession,
  });

  final CountdownState state;
  final bool use24Hour;
  final VoidCallback? onTapSession;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final session = state.session;
    if (session == null || state.status == CountdownStatus.empty) {
      return const SizedBox.shrink();
    }

    final classAccent = ClassColors.byIndex(session.colorIndex).swatch;
    final remaining = state.remaining ?? Duration.zero;
    final countdownText = AppDateUtils.formatCountdown(remaining);
    final isDark = theme.brightness == Brightness.dark;

    final String badgeText;
    final IconData badgeIcon;
    final String headline;
    final String detail;
    final Color ringColor;

    switch (state.status) {
      case CountdownStatus.inProgress:
        badgeText = 'IN SESSION';
        badgeIcon = PhosphorIcons.clockFill;
        headline = session.subject;
        detail = 'Ends at ${TimeUtils.formatMinutes(session.endMinutes, use24Hour: use24Hour)}';
        ringColor = classAccent;
      case CountdownStatus.upcomingToday:
        badgeText = 'UP NEXT';
        badgeIcon = PhosphorIcons.clockCountdownFill;
        headline = session.subject;
        detail = TimeUtils.formatRange(
          session.startMinutes,
          session.endMinutes,
          use24Hour: use24Hour,
        );
        ringColor = scheme.primary;
      case CountdownStatus.allDoneToday:
        badgeText = 'DONE FOR TODAY';
        badgeIcon = PhosphorIcons.checkCircleFill;
        headline = 'Next: ${session.subject}';
        detail =
            '${session.dayOfWeek.fullName} • '
            '${TimeUtils.formatMinutes(session.startMinutes, use24Hour: use24Hour)}';
        ringColor = classAccent;
      case CountdownStatus.upcomingLater:
        badgeText = 'NEXT CLASS';
        badgeIcon = PhosphorIcons.calendarCheckFill;
        headline = session.subject;
        detail =
            '${session.dayOfWeek.fullName} • '
            '${TimeUtils.formatMinutes(session.startMinutes, use24Hour: use24Hour)}';
        ringColor = scheme.primary;
      case CountdownStatus.empty:
        return const SizedBox.shrink();
    }

    final cardGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [
              Color.alphaBlend(
                ringColor.withValues(alpha: 0.22),
                const Color(0xFF171B24),
              ),
              const Color(0xFF151922),
            ]
          : [
              Color.alphaBlend(
                ringColor.withValues(alpha: 0.12),
                Colors.white,
              ),
              Colors.white,
            ],
    );

    return PressableScale(
      onTap: onTapSession,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg - 2),
        decoration: BoxDecoration(
          gradient: cardGradient,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl - 4),
          border: Border.all(color: ringColor.withValues(alpha: 0.28)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: ringColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(badgeIcon, size: 13, color: ringColor),
                        const SizedBox(width: 5),
                        Text(
                          badgeText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: ringColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    headline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 21,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    detail,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (session.room.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          PhosphorIcons.door,
                          size: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            session.room.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            AnimatedProgressRing(
              progress: state.elapsedFraction,
              size: 86,
              strokeWidth: 7.5,
              color: ringColor,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        countdownText,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: ringColor,
                        ),
                      ),
                    ),
                    Text(
                      state.status == CountdownStatus.inProgress
                          ? 'left'
                          : 'away',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
