import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/animated_counter.dart';
import '../../core/motion/animated_progress_bar.dart';
import '../../core/motion/empty_state_view.dart';
import '../../core/motion/skeleton_shimmer.dart';
import '../../core/motion/stagger_reveal.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/class_colors.dart';
import '../../core/utils/time_utils.dart';
import '../../state/app_scope.dart';
import '../widgets/busiest_day_chart.dart';
import '../widgets/distribution_card.dart';
import 'class_form_sheet.dart';

/// Analytics screen with animated counters, busiest-day chart, time-of-day
/// distribution, and per-subject load breakdown.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (controller.isLoading) {
      return const ClassListSkeleton(itemCount: 3);
    }

    final stats = controller.stats;
    if (stats.isEmpty) {
      return EmptyStateView(
        icon: PhosphorIcons.chartBarLight,
        title: 'No insights yet',
        message:
            'Once you add classes, your weekly hours, busiest day chart, and subject load will appear here.',
        actionLabel: 'Add class',
        actionIcon: PhosphorIcons.plusBold,
        onAction: () => showClassFormSheet(context: context),
      );
    }

    final use24Hour = controller.settings.use24HourFormat;
    final clashColor = theme.brightness == Brightness.dark
        ? const Color(0xFFFFB74D)
        : const Color(0xFFB45309);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.xs,
        AppSpacing.screenPadding,
        104,
      ),
      children: [
        StaggerReveal(
          index: 0,
          child: Row(
            children: [
              Expanded(
                child: _KpiTile(
                  icon: PhosphorIcons.calendarCheckFill,
                  color: scheme.primary,
                  label: 'Classes / week',
                  value: AnimatedCounter(
                    value: stats.totalClasses,
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _KpiTile(
                  icon: PhosphorIcons.clockFill,
                  color: const Color(0xFF0E7C7B),
                  label: 'Weekly hours',
                  value: AnimatedDecimalCounter(
                    value: stats.totalHours,
                    suffix: 'h',
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        StaggerReveal(
          index: 1,
          child: Row(
            children: [
              Expanded(
                child: _KpiTile(
                  icon: PhosphorIcons.booksFill,
                  color: const Color(0xFF6B4CE6),
                  label: 'Subjects',
                  value: AnimatedCounter(
                    value: stats.uniqueSubjects,
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _KpiTile(
                  icon: stats.clashCount > 0
                      ? PhosphorIcons.warningFill
                      : PhosphorIcons.checkCircleFill,
                  color: stats.clashCount > 0
                      ? clashColor
                      : const Color(0xFF1F7A52),
                  label: stats.clashCount > 0 ? 'Clashes' : 'Free days',
                  value: AnimatedCounter(
                    value: stats.clashCount > 0
                        ? stats.clashCount
                        : stats.freeDays,
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        StaggerReveal(
          index: 2,
          child: BusiestDayChart(
            dayLoads: stats.dayLoads,
            busiestDay: stats.busiestDay?.day,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        StaggerReveal(
          index: 3,
          child: DistributionCard(buckets: stats.timeBuckets),
        ),
        const SizedBox(height: AppSpacing.md),
        StaggerReveal(
          index: 4,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Schedule Window', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _WindowDetail(
                          label: 'Earliest start',
                          value: stats.earliestStartMinutes != null
                              ? TimeUtils.formatMinutes(
                                  stats.earliestStartMinutes!,
                                  use24Hour: use24Hour,
                                )
                              : '–',
                        ),
                      ),
                      Expanded(
                        child: _WindowDetail(
                          label: 'Latest end',
                          value: stats.latestEndMinutes != null
                              ? TimeUtils.formatMinutes(
                                  stats.latestEndMinutes!,
                                  use24Hour: use24Hour,
                                )
                              : '–',
                        ),
                      ),
                      Expanded(
                        child: _WindowDetail(
                          label: 'Avg length',
                          value: TimeUtils.formatDuration(
                            stats.averageClassMinutes,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        StaggerReveal(
          index: 5,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Subject Load', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < stats.subjectLoads.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.sm + 2),
                    _SubjectLoadRow(
                      subject: stats.subjectLoads[i].subject,
                      color: ClassColors.byIndex(
                        stats.subjectLoads[i].colorIndex,
                      ).swatch,
                      classCount: stats.subjectLoads[i].classCount,
                      totalMinutes: stats.subjectLoads[i].totalMinutes,
                      fraction: stats.subjectLoads[i].fraction,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(height: AppSpacing.sm),
            value,
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowDetail extends StatelessWidget {
  const _WindowDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SubjectLoadRow extends StatelessWidget {
  const _SubjectLoadRow({
    required this.subject,
    required this.color,
    required this.classCount,
    required this.totalMinutes,
    required this.fraction,
  });

  final String subject;
  final Color color;
  final int classCount;
  final int totalMinutes;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                subject,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '$classCount • ${TimeUtils.formatHoursDecimal(totalMinutes)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AnimatedProgressBar(fraction: fraction, color: color, height: 8),
      ],
    );
  }
}
