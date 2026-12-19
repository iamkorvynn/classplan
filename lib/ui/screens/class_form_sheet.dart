import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/day_of_week.dart';
import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/page_transitions.dart';
import '../../core/motion/shake_widget.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/class_session.dart';
import '../../data/services/clash_detector.dart';
import '../../data/services/class_validator.dart';
import '../../state/app_scope.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/clash_warning_banner.dart';
import '../widgets/color_picker_row.dart';
import '../widgets/day_selector_strip.dart';
import '../widgets/time_range_field.dart';

/// Opens the spring-animated Add / Edit Class modal sheet.
Future<ClassSession?> showClassFormSheet({
  required BuildContext context,
  ClassSession? existing,
  DayOfWeek? initialDay,
  int? initialStartMinutes,
  int? initialEndMinutes,
  String? initialSubject,
  int? initialColorIndex,
}) {
  return showSpringModalSheet<ClassSession>(
    context: context,
    builder: (ctx) => ClassFormSheet(
      existing: existing,
      initialDay: initialDay,
      initialStartMinutes: initialStartMinutes,
      initialEndMinutes: initialEndMinutes,
      initialSubject: initialSubject,
      initialColorIndex: initialColorIndex,
    ),
  );
}

/// Add/Edit Class form sheet.
/// NOTE: Uses `SingleChildScrollView` + `Column` inside `Form` (never ListView).
class ClassFormSheet extends StatefulWidget {
  const ClassFormSheet({
    super.key,
    this.existing,
    this.initialDay,
    this.initialStartMinutes,
    this.initialEndMinutes,
    this.initialSubject,
    this.initialColorIndex,
  });

  final ClassSession? existing;
  final DayOfWeek? initialDay;
  final int? initialStartMinutes;
  final int? initialEndMinutes;
  final String? initialSubject;
  final int? initialColorIndex;

  @override
  State<ClassFormSheet> createState() => _ClassFormSheetState();
}

class _ClassFormSheetState extends State<ClassFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _subjectController;
  late final TextEditingController _teacherController;
  late final TextEditingController _roomController;
  late final TextEditingController _notesController;

  late DayOfWeek _day;
  late int _startMinutes;
  late int _endMinutes;
  late int _colorIndex;
  late bool _reminderEnabled;

  String? _timeError;
  int _shakeTrigger = 0;
  bool _saving = false;
  bool _initializedDefaults = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _subjectController = TextEditingController(
      text: e?.subject ?? widget.initialSubject ?? '',
    );
    _teacherController = TextEditingController(text: e?.teacher ?? '');
    _roomController = TextEditingController(text: e?.room ?? '');
    _notesController = TextEditingController(text: e?.notes ?? '');

    _day = e?.dayOfWeek ?? widget.initialDay ?? DayOfWeek.monday;
    _startMinutes =
        e?.startMinutes ??
        widget.initialStartMinutes ??
        AppConstants.defaultClassStartMinutes;
    _endMinutes =
        e?.endMinutes ??
        widget.initialEndMinutes ??
        (_startMinutes + AppConstants.defaultClassDurationMinutes).clamp(
          15,
          1440,
        );
    _colorIndex =
        e?.colorIndex ??
        widget.initialColorIndex ??
        AppConstants.defaultClassColorIndex;
    _reminderEnabled = e?.reminderEnabled ?? true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedDefaults) {
      _initializedDefaults = true;
      if (widget.existing == null && widget.initialDay == null) {
        _day = AppScope.read(context).selectedTimetableDay;
      }
      if (widget.existing == null && widget.initialColorIndex == null) {
        final count = AppScope.read(context).sessions.length;
        _colorIndex = count % 12;
      }
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _teacherController.dispose();
    _roomController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeUtils.fromMinutes(_startMinutes),
    );
    if (picked == null || !mounted) return;
    final nextStart = TimeUtils.toMinutes(picked);
    setState(() {
      final duration = (_endMinutes - _startMinutes).clamp(
        AppConstants.minClassDurationMinutes,
        AppConstants.maxClassDurationMinutes,
      );
      _startMinutes = nextStart;
      if (_endMinutes <= _startMinutes) {
        _endMinutes = (_startMinutes + duration).clamp(0, 1440);
      }
      _timeError = ClassValidator.validateTimeRange(_startMinutes, _endMinutes);
    });
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeUtils.fromMinutes(_endMinutes.clamp(0, 1439)),
    );
    if (picked == null || !mounted) return;
    final nextEnd = TimeUtils.toMinutes(picked);
    setState(() {
      _endMinutes = nextEnd;
      _timeError = ClassValidator.validateTimeRange(_startMinutes, _endMinutes);
    });
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    final timeErr = ClassValidator.validateTimeRange(
      _startMinutes,
      _endMinutes,
    );
    setState(() => _timeError = timeErr);

    if (!formValid || timeErr != null) {
      setState(() => _shakeTrigger++);
      return;
    }

    setState(() => _saving = true);
    final controller = AppScope.read(context);
    final draft = ClassSession(
      id: widget.existing?.id,
      subject: _subjectController.text.trim(),
      teacher: _teacherController.text.trim(),
      room: _roomController.text.trim(),
      dayOfWeek: _day,
      startMinutes: _startMinutes,
      endMinutes: _endMinutes,
      colorIndex: _colorIndex,
      notes: _notesController.text.trim(),
      reminderEnabled: _reminderEnabled,
    );

    try {
      ClassSession saved;
      if (_isEditing) {
        await controller.updateClass(draft);
        saved = draft;
      } else {
        saved = await controller.addClass(draft);
      }
      if (!mounted) return;
      Navigator.of(context).pop(saved);
      AppSnackbar.showSuccess(
        context,
        _isEditing ? 'Updated ${saved.subject}' : 'Added ${saved.subject}',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _shakeTrigger++;
      });
      AppSnackbar.showError(context, 'Could not save class. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final use24Hour = controller.settings.use24HourFormat;

    final liveConflicts = ClassValidator.validateTimeRange(
              _startMinutes,
              _endMinutes,
            ) ==
            null
        ? ClashDetector.findConflicts(
            existing: controller.sessions,
            dayOfWeek: _day,
            startMinutes: _startMinutes,
            endMinutes: _endMinutes,
            ignoreId: widget.existing?.id,
          )
        : const <ClassSession>[];

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: ShakeWidget(
          triggerCount: _shakeTrigger,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      _isEditing ? 'Edit Class' : 'Add Class',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(PhosphorIcons.x),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _subjectController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  maxLength: AppConstants.maxSubjectLength,
                  decoration: const InputDecoration(
                    labelText: 'Subject *',
                    hintText: 'e.g. Organic Chemistry',
                    prefixIcon: Icon(PhosphorIcons.bookOpenText),
                    counterText: '',
                  ),
                  validator: ClassValidator.validateSubject,
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _roomController,
                        textInputAction: TextInputAction.next,
                        maxLength: AppConstants.maxRoomLength,
                        decoration: const InputDecoration(
                          labelText: 'Room',
                          hintText: 'Hall B2',
                          prefixIcon: Icon(PhosphorIcons.door),
                          counterText: '',
                        ),
                        validator: ClassValidator.validateRoom,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TextFormField(
                        controller: _teacherController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        maxLength: AppConstants.maxTeacherLength,
                        decoration: const InputDecoration(
                          labelText: 'Teacher',
                          hintText: 'Dr. Patel',
                          prefixIcon: Icon(PhosphorIcons.chalkboardTeacher),
                          counterText: '',
                        ),
                        validator: ClassValidator.validateTeacher,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Day', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                DaySelectorStrip(
                  selectedDay: _day,
                  onSelect: (day) => setState(() => _day = day),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Time', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                TimeRangeField(
                  startMinutes: _startMinutes,
                  endMinutes: _endMinutes,
                  use24Hour: use24Hour,
                  errorText: _timeError,
                  onPickStart: _pickStartTime,
                  onPickEnd: _pickEndTime,
                ),
                if (liveConflicts.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm + 2),
                  ClashWarningBanner.forConflicts(
                    conflicts: liveConflicts,
                    use24Hour: use24Hour,
                    compact: true,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text('Colour', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs + 2),
                ClassColorPicker(
                  selectedIndex: _colorIndex,
                  onSelected: (index) => setState(() => _colorIndex = index),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  decoration: BoxDecoration(
                    color: theme.brightness == Brightness.dark
                        ? const Color(0xFF1E2330)
                        : const Color(0xFFEEF1F7),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: SwitchListTile(
                    value: _reminderEnabled,
                    onChanged: (val) => setState(() => _reminderEnabled = val),
                    secondary: Icon(
                      _reminderEnabled
                          ? PhosphorIcons.bellRinging
                          : PhosphorIcons.bellSlash,
                      color: _reminderEnabled
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                    title: const Text('Class reminder'),
                    subtitle: Text(
                      controller.settings.remindersEnabled
                          ? '${controller.settings.reminderLeadMinutes} min before start'
                          : 'Global reminders are turned off in Settings',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  maxLength: AppConstants.maxNotesLength,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Bring lab coat, textbook chapter 4...',
                    prefixIcon: Icon(PhosphorIcons.notePencil),
                  ),
                  validator: ClassValidator.validateNotes,
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: Icon(
                    _isEditing ? PhosphorIcons.checkBold : PhosphorIcons.plusBold,
                    size: 18,
                  ),
                  label: Text(
                    liveConflicts.isNotEmpty
                        ? (_isEditing ? 'Save with clash' : 'Add with clash')
                        : (_isEditing ? 'Save changes' : 'Add to timetable'),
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
