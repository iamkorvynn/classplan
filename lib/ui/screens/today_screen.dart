import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/day_of_week.dart';
import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/empty_state_view.dart';
import '../../core/motion/motion_config.dart';
import '../../core/motion/skeleton_shimmer.dart';
import '../../core/motion/stagger_reveal.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/countdown_state.dart';
import '../../data/services/countdown_calculator.dart';
import '../../state/app_scope.dart';
import '../widgets/clash_warning_banner.dart';
import '../widgets/class_card.dart';
import '../widgets/countdown_card.dart';
import 'class_detail_sheet.dart';
import 'class_form_sheet.dart';

/// Today view showing greeting, live next-class countdown ring, clashes, and timeline.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  Timer? _ticker;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final allowTick = MotionConfig.allowAmbientLoops(context);
    if (allowTick && _ticker == null) {
      _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) setState(() {});
      });
    } else if (!allowTick && _ticker != null) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (controller.isLoading) {
      return const ClassListSkeleton(itemCount: 3);
    }

    final now = controller.now;
    final today = DayOfWeek.fromDateTime(now);
    final todayClasses = controller.sessionsForDay(today);
    final todayClashes = controller.clashReport.clashesForDay(today);
    final countdown = CountdownCalculator.compute(
      sessions: controller.sessions,
      now: now,
    );
    final nowMinutes = TimeUtils.fromDateTime(now);

    if (controller.sessions.isEmpty) {
      return EmptyStateView(
        icon: PhosphorIcons.calendarPlusLight,
        title: 'Your timetable is empty',
        message:
            'Add your first class to unlock your daily timeline, next-class countdown, and reminders.',
        actionLabel: 'Add first class',
        actionIcon: PhosphorIcons.plusBold,
        onAction: () => showClassFormSheet(context: context, initialDay: today),
      );
    }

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppDateUtils.greetingForHour(now.hour),
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 2),
              Text(
                AppDateUtils.formatDayHeader(now),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (countdown.status != CountdownStatus.empty)
          StaggerReveal(
            index: 1,
            child: CountdownCard(
              state: countdown,
              use24Hour: controller.settings.use24HourFormat,
              onTapSession: countdown.session != null
                  ? () => showClassDetailSheet(
                      context: context,
                      session: countdown.session!,
                    )
                  : null,
            ),
          ),
        if (todayClashes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          StaggerReveal(
            index: 2,
            child: ClashWarningBanner(
              title:
                  '${todayClashes.length} '
                  '${todayClashes.length == 1 ? 'clash' : 'clashes'} today',
              subtitle: todayClashes
                  .map((p) => '${p.first.subject} & ${p.second.subject}')
                  .take(2)
                  .join(' • '),
              onTap: () {
                controller.setSelectedTimetableDay(today);
                controller.setTabIndex(1);
              },
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        StaggerReveal(
          index: 3,
          child: Row(
            children: [
              Text("Today's Classes", style: theme.textTheme.titleMedium),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '${todayClasses.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => showClassFormSheet(
                  context: context,
                  initialDay: today,
                ),
                icon: const Icon(PhosphorIcons.plusBold, size: 16),
                label: const Text('Add'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (todayClasses.isEmpty)
          StaggerReveal(
            index: 4,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Icon(
                        PhosphorIcons.coffeeLight,
                        size: 24,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No classes scheduled today',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Enjoy your free ${today.fullName} or add a session anytime.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          for (var i = 0; i < todayClasses.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            StaggerReveal(
              index: 4 + i,
              child: ClassCard(
                session: todayClasses[i],
                use24Hour: controller.settings.use24HourFormat,
                hasClash: controller.clashReport.isSessionClashing(
                  todayClasses[i],
                ),
                isActive:
                    todayClasses[i].startMinutes <= nowMinutes &&
                    nowMinutes < todayClasses[i].endMinutes,
                remindersGloballyEnabled: controller.settings.remindersEnabled,
                onTap: () => showClassDetailSheet(
                  context: context,
                  session: todayClasses[i],
                ),
              ),
            ),
          ],
      ],
    );
  }
}
