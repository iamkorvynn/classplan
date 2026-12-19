import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/animated_counter.dart';
import '../../core/motion/empty_state_view.dart';
import '../../core/motion/stagger_reveal.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/class_colors.dart';
import '../../state/app_scope.dart';
import '../widgets/class_card.dart';
import 'class_detail_sheet.dart';
import 'class_form_sheet.dart';

/// Shows all scheduled sessions belonging to a single subject.
class SubjectDetailScreen extends StatelessWidget {
  const SubjectDetailScreen({super.key, required this.subjectKey});

  final String subjectKey;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final summary = controller.subjects
        .where((s) => s.key == subjectKey)
        .firstOrNull;

    if (summary == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(PhosphorIcons.arrowLeft),
          ),
        ),
        body: const EmptyStateView(
          icon: PhosphorIcons.booksLight,
          title: 'Subject removed',
          message: 'All classes for this subject have been deleted.',
        ),
      );
    }

    final color = ClassColors.byIndex(summary.colorIndex).swatch;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(PhosphorIcons.arrowLeft),
        ),
        title: Text(summary.displayName),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showClassFormSheet(
          context: context,
          initialSubject: summary.displayName,
          initialColorIndex: summary.colorIndex,
        ),
        icon: const Icon(PhosphorIcons.plusBold, size: 18),
        label: const Text('Add session'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.xs,
          AppSpacing.screenPadding,
          104,
        ),
        children: [
          StaggerReveal(
            index: 0,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      child: Icon(
                        PhosphorIcons.bookOpenText,
                        color: color,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniStat(
                              label: 'Classes/wk',
                              child: AnimatedCounter(
                                value: summary.classCount,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: color,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: _MiniStat(
                              label: 'Hours/wk',
                              child: AnimatedDecimalCounter(
                                value: summary.weeklyHours,
                                suffix: 'h',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (summary.teachers.isNotEmpty || summary.rooms.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            StaggerReveal(
              index: 1,
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final teacher in summary.teachers)
                    Chip(
                      avatar: const Icon(
                        PhosphorIcons.chalkboardTeacher,
                        size: 16,
                      ),
                      label: Text(teacher),
                    ),
                  for (final room in summary.rooms)
                    Chip(
                      avatar: const Icon(PhosphorIcons.door, size: 16),
                      label: Text(room),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text('Scheduled Sessions', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < summary.sessions.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            StaggerReveal(
              index: 2 + i,
              child: ClassCard(
                session: summary.sessions[i],
                showDay: true,
                use24Hour: controller.settings.use24HourFormat,
                hasClash: controller.clashReport.isSessionClashing(
                  summary.sessions[i],
                ),
                remindersGloballyEnabled: controller.settings.remindersEnabled,
                onTap: () => showClassDetailSheet(
                  context: context,
                  session: summary.sessions[i],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        child,
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
