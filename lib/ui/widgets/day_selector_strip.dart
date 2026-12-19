import 'package:material_ui/material_ui.dart';

import '../../core/constants/day_of_week.dart';
import '../../core/motion/motion_config.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/theme/app_spacing.dart';

/// Animated Mon–Sun weekday strip with class-count and clash indicator dots.
class DaySelectorStrip extends StatelessWidget {
  const DaySelectorStrip({
    super.key,
    required this.selectedDay,
    required this.onSelect,
    this.classCounts = const {},
    this.clashingDays = const {},
    this.today,
  });

  final DayOfWeek selectedDay;
  final ValueChanged<DayOfWeek> onSelect;
  final Map<DayOfWeek, int> classCounts;
  final Set<DayOfWeek> clashingDays;
  final DayOfWeek? today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduced = MotionConfig.reduceMotion(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clashColor = isDark
        ? const Color(0xFFFFB74D)
        : const Color(0xFFB45309);

    return Row(
      children: [
        for (final day in DayOfWeek.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: PressableScale(
                pressedScale: 0.92,
                onTap: () => onSelect(day),
                child: AnimatedContainer(
                  duration: reduced ? Duration.zero : MotionConfig.fast,
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: day == selectedDay
                        ? scheme.primary
                        : (day == today
                              ? scheme.primaryContainer.withValues(alpha: 0.6)
                              : Colors.transparent),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: day == selectedDay
                          ? scheme.primary
                          : (day == today
                                ? scheme.primary.withValues(alpha: 0.35)
                                : Colors.transparent),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        day.shortName.substring(0, 2),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: day == selectedDay || day == today
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: day == selectedDay
                              ? scheme.onPrimary
                              : (day == today
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(height: 5),
                      AnimatedContainer(
                        duration: reduced ? Duration.zero : MotionConfig.fast,
                        width: (classCounts[day] ?? 0) > 0 ? 6 : 4,
                        height: (classCounts[day] ?? 0) > 0 ? 6 : 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: clashingDays.contains(day)
                              ? (day == selectedDay
                                    ? scheme.onPrimary
                                    : clashColor)
                              : (classCounts[day] ?? 0) > 0
                              ? (day == selectedDay
                                    ? scheme.onPrimary
                                    : scheme.primary)
                              : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
