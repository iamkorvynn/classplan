import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/time_utils.dart';

/// Start / End time picker row with live duration badge and validation error.
class TimeRangeField extends StatelessWidget {
  const TimeRangeField({
    super.key,
    required this.startMinutes,
    required this.endMinutes,
    required this.use24Hour,
    required this.onPickStart,
    required this.onPickEnd,
    this.errorText,
  });

  final int startMinutes;
  final int endMinutes;
  final bool use24Hour;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration = endMinutes - startMinutes;
    final isInvalid = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _TimeTile(
                label: 'Starts',
                value: TimeUtils.formatMinutes(
                  startMinutes,
                  use24Hour: use24Hour,
                ),
                isError: isInvalid,
                onTap: onPickStart,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Icon(
                PhosphorIcons.arrowRight,
                size: 18,
                color: isInvalid ? scheme.error : scheme.onSurfaceVariant,
              ),
            ),
            Expanded(
              child: _TimeTile(
                label: 'Ends',
                value: TimeUtils.formatMinutes(
                  endMinutes,
                  use24Hour: use24Hour,
                ),
                isError: isInvalid,
                onTap: onPickEnd,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            if (isInvalid)
              Expanded(
                child: Text(
                  errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      PhosphorIcons.timer,
                      size: 13,
                      color: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Duration: ${TimeUtils.formatDuration(duration)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.label,
    required this.value,
    required this.isError,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool isError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 2,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2330) : const Color(0xFFEEF1F7),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: isError
                ? scheme.error
                : (isDark
                      ? Colors.white.withValues(alpha: 0.10)
                      : Colors.black.withValues(alpha: 0.08)),
            width: isError ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              PhosphorIcons.clock,
              size: 18,
              color: isError ? scheme.error : scheme.primary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
