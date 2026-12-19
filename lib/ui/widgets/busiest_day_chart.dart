import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/day_of_week.dart';
import '../../core/motion/motion_config.dart';
import '../../core/motion/motion_curves.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/weekly_stats.dart';

/// Interactive animated Mon–Sun bar chart showing classes per day.
class BusiestDayChart extends StatefulWidget {
  const BusiestDayChart({
    super.key,
    required this.dayLoads,
    this.busiestDay,
  });

  final List<DayLoad> dayLoads;
  final DayOfWeek? busiestDay;

  @override
  State<BusiestDayChart> createState() => _BusiestDayChartState();
}

class _BusiestDayChartState extends State<BusiestDayChart> {
  DayOfWeek? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduced = MotionConfig.reduceMotion(context);
    final maxClasses = widget.dayLoads.fold<int>(
      1,
      (prev, item) => math.max(prev, item.classCount),
    );
    final activeDay = _selectedDay ?? widget.busiestDay;
    final activeLoad = widget.dayLoads
        .where((d) => d.day == activeDay)
        .firstOrNull;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Weekly Rhythm', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        activeLoad == null || activeLoad.classCount == 0
                            ? 'Tap a day bar to inspect class load'
                            : '${activeLoad.day.fullName}: '
                                  '${activeLoad.classCount} '
                                  '${activeLoad.classCount == 1 ? 'class' : 'classes'} • '
                                  '${TimeUtils.formatDuration(activeLoad.totalMinutes)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.busiestDay != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Text(
                      'Peak: ${widget.busiestDay!.shortName}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 152,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final load in widget.dayLoads)
                    Expanded(
                      child: _DayBar(
                        load: load,
                        maxClasses: maxClasses,
                        isPeak: load.day == widget.busiestDay,
                        isSelected: load.day == activeDay,
                        reduced: reduced,
                        onTap: () => setState(() => _selectedDay = load.day),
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

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.load,
    required this.maxClasses,
    required this.isPeak,
    required this.isSelected,
    required this.reduced,
    required this.onTap,
  });

  final DayLoad load;
  final int maxClasses;
  final bool isPeak;
  final bool isSelected;
  final bool reduced;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = load.classCount == 0 ? 0.0 : load.classCount / maxClasses;
    final targetHeight = load.classCount == 0
        ? 8.0
        : (20.0 + ratio * 84.0).clamp(20.0, 104.0);

    final barColor = load.classCount == 0
        ? scheme.surfaceContainerHighest
        : (isPeak
              ? scheme.primary
              : (isSelected
                    ? scheme.primary.withValues(alpha: 0.78)
                    : scheme.primary.withValues(alpha: 0.36)));

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            load.classCount == 0 ? '–' : '${load.classCount}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected || isPeak
                  ? FontWeight.w800
                  : FontWeight.w600,
              color: load.classCount == 0
                  ? scheme.onSurfaceVariant.withValues(alpha: 0.5)
                  : (isPeak || isSelected
                        ? scheme.primary
                        : scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 8.0, end: targetHeight),
            duration: reduced
                ? Duration.zero
                : const Duration(milliseconds: 560),
            curve: MotionCurves.emphasizedDecel,
            builder: (context, height, _) {
              return Container(
                width: 24,
                height: height,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(10),
                  border: isSelected && load.classCount > 0
                      ? Border.all(color: scheme.primary, width: 1.5)
                      : null,
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            load.day.shortName.substring(0, 2),
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected || isPeak
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: isSelected || isPeak
                  ? scheme.onSurface
                  : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
