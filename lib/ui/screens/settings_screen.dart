import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/page_transitions.dart';
import '../../core/motion/stagger_reveal.dart';
import '../../core/theme/accent_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_utils.dart';
import '../../state/app_scope.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/color_picker_row.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/settings_tiles.dart';

Future<void> openSettingsScreen(BuildContext context) {
  return Navigator.of(context).push<void>(
    buildFadeThroughRoute(builder: (_) => const SettingsScreen()),
  );
}

/// Persisted preferences screen: theme mode, accent colour, reminders,
/// lead time, time format, onboarding replay, and data reset.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClearAll(BuildContext context) async {
    final controller = AppScope.read(context);
    if (controller.sessions.isEmpty) {
      AppSnackbar.showInfo(context, 'Your timetable is already empty.');
      return;
    }
    final confirmed = await showConfirmDeleteDialog(
      context: context,
      title: 'Clear all classes?',
      message:
          'This permanently deletes all ${controller.sessions.length} scheduled '
          'classes and cancels their reminders.',
      confirmLabel: 'Clear all',
    );
    if (!confirmed || !context.mounted) return;
    await controller.clearAllClasses();
    if (!context.mounted) return;
    AppSnackbar.showSuccess(context, 'All classes removed.');
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final settings = controller.settings;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = AccentPalette.byIndex(settings.accentIndex);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(PhosphorIcons.arrowLeft),
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          0,
          AppSpacing.screenPadding,
          AppSpacing.xxl,
        ),
        children: [
          const SettingsSectionHeader(title: 'Appearance'),
          StaggerReveal(
            index: 0,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          PhosphorIcons.circleHalf,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text('Theme mode', style: theme.textTheme.titleSmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(PhosphorIcons.sun, size: 17),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(PhosphorIcons.moon, size: 17),
                            label: Text('Dark'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(PhosphorIcons.circleHalf, size: 17),
                            label: Text('System'),
                          ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (selection) =>
                            controller.updateThemeMode(selection.first),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Icon(
                          PhosphorIcons.palette,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text('Accent colour', style: theme.textTheme.titleSmall),
                        const Spacer(),
                        Text(
                          accent.name,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    AccentColorPicker(
                      selectedIndex: settings.accentIndex,
                      onSelected: controller.updateAccentIndex,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SettingsSectionHeader(title: 'Reminders'),
          StaggerReveal(
            index: 1,
            child: Card(
              child: Column(
                children: [
                  SettingsActionTile(
                    icon: settings.remindersEnabled
                        ? PhosphorIcons.bellRingingFill
                        : PhosphorIcons.bellSlash,
                    title: 'Class reminders',
                    subtitle: settings.remindersEnabled
                        ? 'Alert ${AppDateUtils.formatLeadTime(settings.reminderLeadMinutes).toLowerCase()}'
                        : 'Notifications paused for all classes',
                    trailing: Switch(
                      value: settings.remindersEnabled,
                      onChanged: (enabled) async {
                        final granted = await controller.updateRemindersEnabled(
                          enabled,
                        );
                        if (!context.mounted) return;
                        if (enabled && !granted) {
                          AppSnackbar.showError(
                            context,
                            'Notification permission denied in system settings.',
                          );
                        }
                      },
                    ),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reminder lead time',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs + 2),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final minutes
                                in AppConstants.reminderLeadTimeOptions)
                              ChoiceChip(
                                label: Text(
                                  minutes == 60 ? '1 hr' : '${minutes}m',
                                ),
                                selected:
                                    settings.reminderLeadMinutes == minutes,
                                onSelected: settings.remindersEnabled
                                    ? (_) => controller
                                          .updateReminderLeadMinutes(minutes)
                                    : null,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SettingsSectionHeader(title: 'Schedule'),
          StaggerReveal(
            index: 2,
            child: Card(
              child: SettingsActionTile(
                icon: PhosphorIcons.clock,
                title: '24-hour clock',
                subtitle: settings.use24HourFormat
                    ? 'Showing times like 14:30'
                    : 'Showing times like 2:30 PM',
                trailing: Switch(
                  value: settings.use24HourFormat,
                  onChanged: controller.updateUse24HourFormat,
                ),
              ),
            ),
          ),
          const SettingsSectionHeader(title: 'Data & Help'),
          StaggerReveal(
            index: 3,
            child: Card(
              child: Column(
                children: [
                  SettingsActionTile(
                    icon: PhosphorIcons.sparkle,
                    title: 'Replay onboarding',
                    subtitle: 'View the quick intro walkthrough again',
                    trailing: const Icon(PhosphorIcons.caretRight, size: 18),
                    onTap: () {
                      Navigator.of(context).pop();
                      controller.resetOnboarding();
                    },
                  ),
                  const Divider(),
                  SettingsActionTile(
                    icon: PhosphorIcons.trash,
                    title: 'Clear all classes',
                    subtitle: 'Permanently wipe local timetable data',
                    isDestructive: true,
                    onTap: () => _confirmClearAll(context),
                  ),
                ],
              ),
            ),
          ),
          const SettingsSectionHeader(title: 'About'),
          StaggerReveal(
            index: 4,
            child: Card(
              child: SettingsActionTile(
                icon: PhosphorIcons.graduationCapFill,
                title: '${AppConstants.appName} v${AppConstants.appVersion}',
                subtitle: 'Local SQLite storage • Material 3 • Phosphor icons',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
