import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/page_transitions.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/class_colors.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/class_session.dart';
import '../../state/app_scope.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/clash_warning_banner.dart';
import '../widgets/confirm_delete_dialog.dart';
import 'class_form_sheet.dart';

/// Opens a spring-physics detail sheet for inspecting, editing, or deleting a class.
Future<void> showClassDetailSheet({
  required BuildContext context,
  required ClassSession session,
}) {
  return showSpringModalSheet<void>(
    context: context,
    builder: (ctx) => ClassDetailSheet(session: session),
  );
}

class ClassDetailSheet extends StatelessWidget {
  const ClassDetailSheet({super.key, required this.session});

  final ClassSession session;

  Future<void> _delete(BuildContext context) async {
    final controller = AppScope.read(context);
    final confirmed = await showConfirmDeleteDialog(
      context: context,
      title: 'Delete class?',
      message:
          'Remove ${session.subject} on ${session.dayOfWeek.fullName} '
          'from your timetable?',
    );
    if (!confirmed || !context.mounted) return;
    final id = session.id;
    Navigator.of(context).pop();
    if (id == null) return;
    final removed = await controller.deleteClass(id);
    if (removed == null || !context.mounted) return;
    AppSnackbar.showSuccess(
      context,
      'Deleted ${removed.subject}',
      actionLabel: 'Undo',
      onAction: () => controller.restoreClass(removed),
    );
  }

  Future<void> _edit(BuildContext context) async {
    Navigator.of(context).pop();
    await showClassFormSheet(context: context, existing: session);
  }

  Future<void> _duplicate(BuildContext context) async {
    Navigator.of(context).pop();
    await showClassFormSheet(
      context: context,
      initialDay: session.dayOfWeek.next,
      initialStartMinutes: session.startMinutes,
      initialEndMinutes: session.endMinutes,
      initialSubject: session.subject,
      initialColorIndex: session.colorIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final use24Hour = controller.settings.use24HourFormat;
    final accent = ClassColors.byIndex(session.colorIndex).swatch;
    final conflicts = controller.clashReport.conflictsWith(session);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  PhosphorIcons.bookOpenText,
                  color: accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.subject,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${session.dayOfWeek.fullName} • '
                      '${TimeUtils.formatRange(session.startMinutes, session.endMinutes, use24Hour: use24Hour)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (conflicts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ClashWarningBanner.forConflicts(
              conflicts: conflicts,
              use24Hour: use24Hour,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          _DetailRow(
            icon: PhosphorIcons.timer,
            label: 'Duration',
            value: session.formattedDuration,
          ),
          if (session.room.trim().isNotEmpty)
            _DetailRow(
              icon: PhosphorIcons.door,
              label: 'Room',
              value: session.room.trim(),
            ),
          if (session.teacher.trim().isNotEmpty)
            _DetailRow(
              icon: PhosphorIcons.chalkboardTeacher,
              label: 'Teacher',
              value: session.teacher.trim(),
            ),
          _DetailRow(
            icon: session.reminderEnabled && controller.settings.remindersEnabled
                ? PhosphorIcons.bellRinging
                : PhosphorIcons.bellSlash,
            label: 'Reminder',
            value: !controller.settings.remindersEnabled
                ? 'Disabled globally'
                : (session.reminderEnabled
                      ? '${controller.settings.reminderLeadMinutes} min before class'
                      : 'Off for this class'),
          ),
          if (session.notes.trim().isNotEmpty)
            _DetailRow(
              icon: PhosphorIcons.note,
              label: 'Notes',
              value: session.notes.trim(),
            ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _edit(context),
                  icon: const Icon(PhosphorIcons.pencilSimple, size: 18),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton.filledTonal(
                tooltip: 'Duplicate to next day',
                onPressed: () => _duplicate(context),
                icon: const Icon(PhosphorIcons.copy, size: 20),
              ),
              const SizedBox(width: AppSpacing.xs),
              IconButton.filledTonal(
                tooltip: 'Delete class',
                style: IconButton.styleFrom(
                  backgroundColor: scheme.errorContainer,
                  foregroundColor: scheme.error,
                ),
                onPressed: () => _delete(context),
                icon: const Icon(PhosphorIcons.trash, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
