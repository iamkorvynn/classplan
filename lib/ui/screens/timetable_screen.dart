import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/day_of_week.dart';
import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/empty_state_view.dart';
import '../../core/motion/motion_config.dart';
import '../../core/motion/motion_curves.dart';
import '../../core/motion/skeleton_shimmer.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/class_colors.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/class_session.dart';
import '../../data/services/clash_detector.dart';
import '../../state/app_scope.dart';
import '../widgets/clash_warning_banner.dart';
import '../widgets/day_selector_strip.dart';
import 'class_detail_sheet.dart';
import 'class_form_sheet.dart';

enum _TimetableMode { week, day }

/// Weekly Mon–Sun timetable grid with compact Week matrix and focused Day view.
class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  _TimetableMode _mode = _TimetableMode.week;

  (int startHour, int endHour) _hourBounds(List<ClassSession> sessions) {
    if (sessions.isEmpty) {
      return (AppConstants.defaultStartHour, AppConstants.defaultEndHour);
    }
    var minH = AppConstants.defaultStartHour;
    var maxH = AppConstants.defaultEndHour;
    for (final s in sessions) {
      minH = math.min(minH, s.startMinutes ~/ 60);
      maxH = math.max(maxH, (s.endMinutes / 60).ceil());
    }
    return (minH.clamp(0, 22), maxH.clamp(minH + 2, 24));
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final reduced = MotionConfig.reduceMotion(context);

    if (controller.isLoading) {
      return const ClassListSkeleton(itemCount: 4);
    }

    if (controller.sessions.isEmpty) {
      return EmptyStateView(
        icon: PhosphorIcons.calendarBlankLight,
        title: 'Build your weekly grid',
        message:
            'Add classes across Monday to Sunday to see your full week at a glance and spot clashes instantly.',
        actionLabel: 'Add class',
        actionIcon: PhosphorIcons.plusBold,
        onAction: () => showClassFormSheet(
          context: context,
          initialDay: controller.selectedTimetableDay,
        ),
      );
    }

    final counts = {
      for (final d in DayOfWeek.values)
        d: controller.sessions.where((s) => s.dayOfWeek == d).length,
    };
    final bounds = _hourBounds(controller.sessions);
    final clashCount = controller.clashReport.clashCount;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.xs,
            AppSpacing.screenPadding,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              SegmentedButton<_TimetableMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: _TimetableMode.week,
                    icon: Icon(PhosphorIcons.squaresFour, size: 17),
                    label: Text('Week'),
                  ),
                  ButtonSegment(
                    value: _TimetableMode.day,
                    icon: Icon(PhosphorIcons.rows, size: 17),
                    label: Text('Day'),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (sel) => setState(() => _mode = sel.first),
              ),
              const Spacer(),
              if (clashCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: (theme.brightness == Brightness.dark
                            ? const Color(0xFFFFB74D)
                            : const Color(0xFFB45309))
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        PhosphorIcons.warningFill,
                        size: 14,
                        color: theme.brightness == Brightness.dark
                            ? const Color(0xFFFFB74D)
                            : const Color(0xFFB45309),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$clashCount ${clashCount == 1 ? 'clash' : 'clashes'}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: theme.brightness == Brightness.dark
                              ? const Color(0xFFFFB74D)
                              : const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (_mode == _TimetableMode.day)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: AppSpacing.xs,
            ),
            child: DaySelectorStrip(
              selectedDay: controller.selectedTimetableDay,
              today: controller.currentDay,
              classCounts: counts,
              clashingDays: controller.clashReport.clashingDays,
              onSelect: controller.setSelectedTimetableDay,
            ),
          ),
        Expanded(
          child: AnimatedSwitcher(
            duration: reduced ? Duration.zero : MotionConfig.medium,
            switchInCurve: MotionCurves.emphasizedDecel,
            switchOutCurve: MotionCurves.emphasizedAccel,
            child: _mode == _TimetableMode.week
                ? _WeekGridView(
                    key: const ValueKey('week_grid'),
                    startHour: bounds.$1,
                    endHour: bounds.$2,
                    sessions: controller.sessions,
                    use24Hour: controller.settings.use24HourFormat,
                    today: controller.currentDay,
                    nowMinutes: TimeUtils.fromDateTime(controller.now),
                    isClashing: controller.clashReport.isSessionClashing,
                    onTapSession: (s) => showClassDetailSheet(
                      context: context,
                      session: s,
                    ),
                    onTapDayHeader: (d) {
                      controller.setSelectedTimetableDay(d);
                      setState(() => _mode = _TimetableMode.day);
                    },
                    onTapEmptySlot: (day, startMin) => showClassFormSheet(
                      context: context,
                      initialDay: day,
                      initialStartMinutes: startMin,
                      initialEndMinutes: (startMin + 60).clamp(15, 1440),
                    ),
                  )
                : _DayTimelineView(
                    key: ValueKey(
                      'day_${controller.selectedTimetableDay.isoValue}',
                    ),
                    day: controller.selectedTimetableDay,
                    startHour: bounds.$1,
                    endHour: bounds.$2,
                    sessions: controller.sessionsForDay(
                      controller.selectedTimetableDay,
                    ),
                    clashes: controller.clashReport.clashesForDay(
                      controller.selectedTimetableDay,
                    ),
                    use24Hour: controller.settings.use24HourFormat,
                    isToday:
                        controller.selectedTimetableDay == controller.currentDay,
                    nowMinutes: TimeUtils.fromDateTime(controller.now),
                    isClashing: controller.clashReport.isSessionClashing,
                    onTapSession: (s) => showClassDetailSheet(
                      context: context,
                      session: s,
                    ),
                    onTapEmptySlot: (startMin) => showClassFormSheet(
                      context: context,
                      initialDay: controller.selectedTimetableDay,
                      initialStartMinutes: startMin,
                      initialEndMinutes: (startMin + 60).clamp(15, 1440),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _WeekGridView extends StatelessWidget {
  const _WeekGridView({
    super.key,
    required this.startHour,
    required this.endHour,
    required this.sessions,
    required this.use24Hour,
    required this.today,
    required this.nowMinutes,
    required this.isClashing,
    required this.onTapSession,
    required this.onTapDayHeader,
    required this.onTapEmptySlot,
  });

  final int startHour;
  final int endHour;
  final List<ClassSession> sessions;
  final bool use24Hour;
  final DayOfWeek today;
  final int nowMinutes;
  final bool Function(ClassSession) isClashing;
  final ValueChanged<ClassSession> onTapSession;
  final ValueChanged<DayOfWeek> onTapDayHeader;
  final void Function(DayOfWeek day, int startMinutes) onTapEmptySlot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hourHeight = AppConstants.compactWeekHourHeight;
    final totalHours = endHour - startHour;
    final gridHeight = totalHours * hourHeight;
    final axisWidth = use24Hour ? 46.0 : 44.0;
    final dayWidth = 76.0;
    final totalWidth = axisWidth + dayWidth * 7;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: 92),
      child: SizedBox(
        width: totalWidth,
        child: Column(
          children: [
            // Sticky Mon-Sun header row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                border: Border(
                  bottom: BorderSide(color: theme.dividerColor),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(width: axisWidth),
                  for (final day in DayOfWeek.values)
                    GestureDetector(
                      onTap: () => onTapDayHeader(day),
                      child: SizedBox(
                        width: dayWidth,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: day == today
                                    ? scheme.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                              ),
                              child: Text(
                                day.shortName,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: day == today
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: day == today
                                      ? scheme.onPrimary
                                      : scheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: SizedBox(
                  height: gridHeight,
                  width: totalWidth,
                  child: Stack(
                    children: [
                      // Horizontal hour lines & axis labels
                      for (var h = 0; h < totalHours; h++)
                        Positioned(
                          top: h * hourHeight,
                          left: 0,
                          right: 0,
                          height: hourHeight,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: axisWidth,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    right: 6,
                                    top: 2,
                                  ),
                                  child: Text(
                                    TimeUtils.formatHourAxis(
                                      startHour + h,
                                      use24Hour: use24Hour,
                                    ),
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: theme.dividerColor.withValues(
                                          alpha: 0.7,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      // Day columns with tap-empty-slot and class blocks
                      for (var dIdx = 0; dIdx < 7; dIdx++)
                        Positioned(
                          top: 0,
                          bottom: 0,
                          left: axisWidth + dIdx * dayWidth,
                          width: dayWidth,
                          child: _WeekDayColumn(
                            day: DayOfWeek.values[dIdx],
                            startHour: startHour,
                            endHour: endHour,
                            hourHeight: hourHeight,
                            dayWidth: dayWidth,
                            isToday: DayOfWeek.values[dIdx] == today,
                            nowMinutes: nowMinutes,
                            sessions: sessions
                                .where(
                                  (s) => s.dayOfWeek == DayOfWeek.values[dIdx],
                                )
                                .toList(),
                            isClashing: isClashing,
                            onTapSession: onTapSession,
                            onTapEmptySlot: (min) =>
                                onTapEmptySlot(DayOfWeek.values[dIdx], min),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekDayColumn extends StatelessWidget {
  const _WeekDayColumn({
    required this.day,
    required this.startHour,
    required this.endHour,
    required this.hourHeight,
    required this.dayWidth,
    required this.isToday,
    required this.nowMinutes,
    required this.sessions,
    required this.isClashing,
    required this.onTapSession,
    required this.onTapEmptySlot,
  });

  final DayOfWeek day;
  final int startHour;
  final int endHour;
  final double hourHeight;
  final double dayWidth;
  final bool isToday;
  final int nowMinutes;
  final List<ClassSession> sessions;
  final bool Function(ClassSession) isClashing;
  final ValueChanged<ClassSession> onTapSession;
  final ValueChanged<int> onTapEmptySlot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lanes = ClashDetector.assignColumns(sessions);
    final startMin = startHour * 60;
    final endMin = endHour * 60;
    final showNowLine = isToday && nowMinutes >= startMin && nowMinutes <= endMin;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapUp: (details) {
        final tappedHour = startHour + (details.localPosition.dy ~/ hourHeight);
        onTapEmptySlot((tappedHour * 60).clamp(0, 1425));
      },
      child: Container(
        decoration: BoxDecoration(
          color: isToday
              ? scheme.primary.withValues(alpha: 0.04)
              : Colors.transparent,
          border: Border(
            left: BorderSide(color: theme.dividerColor.withValues(alpha: 0.6)),
          ),
        ),
        child: Stack(
          children: [
            for (final session in sessions)
              _buildBlock(context, session, lanes[session] ?? (0, 1)),
            if (showNowLine)
              Positioned(
                top: ((nowMinutes - startMin) / 60.0) * hourHeight,
                left: 0,
                right: 0,
                child: Container(height: 2, color: scheme.error),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlock(
    BuildContext context,
    ClassSession session,
    (int col, int total) lane,
  ) {
    final brightness = Theme.of(context).brightness;
    final colorOption = ClassColors.byIndex(session.colorIndex);
    final clash = isClashing(session);
    final top = ((session.startMinutes - startHour * 60) / 60.0) * hourHeight;
    final height = math.max(
      AppConstants.minCardHeight,
      (session.durationMinutes / 60.0) * hourHeight - 2,
    );
    final colWidth = (dayWidth - 4) / lane.$2;
    final left = 2.0 + lane.$1 * colWidth;

    return Positioned(
      top: top + 1,
      left: left,
      width: math.max(20.0, colWidth - 1.5),
      height: height,
      child: GestureDetector(
        onTap: () => onTapSession(session),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          decoration: BoxDecoration(
            color: colorOption.containerFor(brightness),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: clash
                  ? const Color(0xFFD97706)
                  : colorOption.borderFor(brightness),
              width: clash ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      session.subject,
                      maxLines: height > 44 ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                        color: colorOption.textFor(brightness),
                      ),
                    ),
                  ),
                  if (clash)
                    const Icon(
                      PhosphorIcons.warningFill,
                      size: 11,
                      color: Color(0xFFD97706),
                    ),
                ],
              ),
              if (height >= 42 && session.room.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(
                    session.room.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      color: colorOption
                          .textFor(brightness)
                          .withValues(alpha: 0.78),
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

class _DayTimelineView extends StatelessWidget {
  const _DayTimelineView({
    super.key,
    required this.day,
    required this.startHour,
    required this.endHour,
    required this.sessions,
    required this.clashes,
    required this.use24Hour,
    required this.isToday,
    required this.nowMinutes,
    required this.isClashing,
    required this.onTapSession,
    required this.onTapEmptySlot,
  });

  final DayOfWeek day;
  final int startHour;
  final int endHour;
  final List<ClassSession> sessions;
  final List<dynamic> clashes;
  final bool use24Hour;
  final bool isToday;
  final int nowMinutes;
  final bool Function(ClassSession) isClashing;
  final ValueChanged<ClassSession> onTapSession;
  final ValueChanged<int> onTapEmptySlot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hourHeight = AppConstants.timetableHourHeight;
    final totalHours = endHour - startHour;
    final lanes = ClashDetector.assignColumns(sessions);
    final startMin = startHour * 60;
    final endMin = endHour * 60;
    final showNowLine = isToday && nowMinutes >= startMin && nowMinutes <= endMin;

    return Column(
      children: [
        if (clashes.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.xs,
            ),
            child: ClashWarningBanner(
              title:
                  '${clashes.length} overlapping '
                  '${clashes.length == 1 ? 'pair' : 'pairs'} on ${day.fullName}',
              subtitle: 'Tap any highlighted class block to adjust its time.',
              compact: true,
            ),
          ),
        Expanded(
          child: sessions.isEmpty
              ? EmptyStateView(
                  icon: PhosphorIcons.coffeeLight,
                  title: 'Free ${day.fullName}',
                  message: 'No classes scheduled on ${day.fullName}. Tap below to add one.',
                  actionLabel: 'Add class',
                  actionIcon: PhosphorIcons.plusBold,
                  onAction: () => onTapEmptySlot(9 * 60),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.xs,
                    AppSpacing.screenPadding,
                    104,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const axisWidth = 54.0;
                      final laneAreaWidth = constraints.maxWidth - axisWidth;
                      return SizedBox(
                        height: totalHours * hourHeight,
                        child: Stack(
                          children: [
                            for (var h = 0; h < totalHours; h++)
                              Positioned(
                                top: h * hourHeight,
                                left: 0,
                                right: 0,
                                height: hourHeight,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => onTapEmptySlot(
                                    ((startHour + h) * 60).clamp(0, 1425),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: axisWidth,
                                        child: Padding(
                                          padding: const EdgeInsets.only(right: 8),
                                          child: Text(
                                            TimeUtils.formatHourAxis(
                                              startHour + h,
                                              use24Hour: use24Hour,
                                            ),
                                            textAlign: TextAlign.right,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border(
                                              top: BorderSide(
                                                color: theme.dividerColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            for (final session in sessions)
                              _buildDayBlock(
                                context,
                                session,
                                lanes[session] ?? (0, 1),
                                axisWidth,
                                laneAreaWidth,
                                hourHeight,
                              ),
                            if (showNowLine)
                              Positioned(
                                top:
                                    ((nowMinutes - startMin) / 60.0) *
                                    hourHeight,
                                left: axisWidth - 5,
                                right: 0,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: scheme.error,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 2,
                                        color: scheme.error,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildDayBlock(
    BuildContext context,
    ClassSession session,
    (int col, int total) lane,
    double axisWidth,
    double laneAreaWidth,
    double hourHeight,
  ) {
    final brightness = Theme.of(context).brightness;
    final colorOption = ClassColors.byIndex(session.colorIndex);
    final clash = isClashing(session);
    final colWidth = laneAreaWidth / lane.$2;
    final top = ((session.startMinutes - startHour * 60) / 60.0) * hourHeight;
    final height = math.max(
      36.0,
      (session.durationMinutes / 60.0) * hourHeight - 3,
    );

    return Positioned(
      top: top + 1.5,
      left: axisWidth + lane.$1 * colWidth + 2,
      width: math.max(40.0, colWidth - 4),
      height: height,
      child: Material(
        color: colorOption.containerFor(brightness),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: () => onTapSession(session),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: clash
                    ? const Color(0xFFD97706)
                    : colorOption.borderFor(brightness),
                width: clash ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(width: 4, color: colorOption.swatch),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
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
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: colorOption.textFor(brightness),
                                ),
                              ),
                            ),
                            if (clash)
                              const Icon(
                                PhosphorIcons.warningFill,
                                size: 14,
                                color: Color(0xFFD97706),
                              ),
                          ],
                        ),
                        if (height >= 46)
                          Text(
                            [
                              TimeUtils.formatRange(
                                session.startMinutes,
                                session.endMinutes,
                                use24Hour: use24Hour,
                              ),
                              if (session.room.trim().isNotEmpty)
                                session.room.trim(),
                            ].join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: colorOption
                                  .textFor(brightness)
                                  .withValues(alpha: 0.8),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
