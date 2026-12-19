import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/motion_config.dart';
import '../../core/motion/motion_curves.dart';
import '../../core/motion/pressable_scale.dart';
import '../../state/app_scope.dart';
import 'class_form_sheet.dart';
import 'search_sheet.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'subjects_screen.dart';
import 'timetable_screen.dart';
import 'today_screen.dart';

/// Main 4-tab shell with animated fade-through tab switching, Phosphor icons,
/// AppBar Search & Settings actions, and tactile FAB micro-interaction.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const List<String> _titles = [
    'Today',
    'Timetable',
    'Subjects',
    'Stats',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final index = controller.selectedTabIndex.clamp(0, 3);
    final reduced = MotionConfig.reduceMotion(context);

    final pages = const <Widget>[
      TodayScreen(key: ValueKey('tab_today')),
      TimetableScreen(key: ValueKey('tab_timetable')),
      SubjectsScreen(key: ValueKey('tab_subjects')),
      StatsScreen(key: ValueKey('tab_stats')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: reduced ? Duration.zero : MotionConfig.fast,
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          child: Text(
            _titles[index],
            key: ValueKey(_titles[index]),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Search classes',
            onPressed: () => openSearchScreen(context),
            icon: const Icon(PhosphorIcons.magnifyingGlass),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => openSettingsScreen(context),
            icon: const Icon(PhosphorIcons.gearSix),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AnimatedSwitcher(
        duration: reduced ? Duration.zero : MotionConfig.medium,
        switchInCurve: MotionCurves.emphasizedDecel,
        switchOutCurve: MotionCurves.emphasizedAccel,
        transitionBuilder: (child, animation) {
          if (reduced) return child;
          final slide = Tween<Offset>(
            begin: const Offset(0.0, 0.025),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: pages[index],
      ),
      floatingActionButton: PressableScale(
        pressedScale: 0.90,
        child: FloatingActionButton(
          tooltip: 'Add class',
          onPressed: () => showClassFormSheet(
            context: context,
            initialDay: index == 1
                ? controller.selectedTimetableDay
                : controller.currentDay,
          ),
          child: const Icon(PhosphorIcons.plusBold),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        animationDuration: reduced
            ? Duration.zero
            : const Duration(milliseconds: 300),
        onDestinationSelected: controller.setTabIndex,
        destinations: const [
          NavigationDestination(
            icon: Icon(PhosphorIcons.house),
            selectedIcon: Icon(PhosphorIcons.houseFill),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIcons.calendarDots),
            selectedIcon: Icon(PhosphorIcons.calendarDotsFill),
            label: 'Week',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIcons.books),
            selectedIcon: Icon(PhosphorIcons.booksFill),
            label: 'Subjects',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIcons.chartBar),
            selectedIcon: Icon(PhosphorIcons.chartBarFill),
            label: 'Stats',
          ),
        ],
      ),
    );
  }
}
