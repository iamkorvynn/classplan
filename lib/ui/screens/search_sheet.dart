import 'package:material_ui/material_ui.dart';

import '../../core/constants/day_of_week.dart';
import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/empty_state_view.dart';
import '../../core/motion/page_transitions.dart';
import '../../core/motion/stagger_reveal.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/subject_summary.dart';
import '../../data/services/class_filter_sorter.dart';
import '../../state/app_scope.dart';
import '../widgets/class_card.dart';
import 'class_detail_sheet.dart';

/// Opens the full Search Classes screen with fade-through transition.
Future<void> openSearchScreen(BuildContext context) {
  return Navigator.of(context).push<void>(
    buildFadeThroughRoute(builder: (_) => const SearchClassesScreen()),
  );
}

class SearchClassesScreen extends StatefulWidget {
  const SearchClassesScreen({super.key});

  @override
  State<SearchClassesScreen> createState() => _SearchClassesScreenState();
}

class _SearchClassesScreenState extends State<SearchClassesScreen> {
  final TextEditingController _queryController = TextEditingController();
  String _query = '';
  DayOfWeek? _dayFilter;
  bool _onlyClashes = false;
  ClassSortOption _sort = ClassSortOption.dayAndTime;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final results = ClassFilterSorter.filterAndSort(
      controller.sessions,
      query: _query,
      dayFilter: _dayFilter,
      onlyClashes: _onlyClashes,
      clashReport: controller.clashReport,
      sort: _sort,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(PhosphorIcons.arrowLeft),
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.md),
          child: TextField(
            controller: _queryController,
            autofocus: false,
            textInputAction: TextInputAction.search,
            onChanged: (val) => setState(() => _query = val),
            decoration: InputDecoration(
              hintText: 'Search subject, teacher, room...',
              prefixIcon: const Icon(PhosphorIcons.magnifyingGlass, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(PhosphorIcons.x, size: 18),
                      onPressed: () {
                        _queryController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Clashes only'),
                  avatar: Icon(
                    PhosphorIcons.warning,
                    size: 15,
                    color: _onlyClashes ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  selected: _onlyClashes,
                  onSelected: (v) => setState(() => _onlyClashes = v),
                ),
                const SizedBox(width: AppSpacing.xs),
                for (final day in DayOfWeek.values) ...[
                  FilterChip(
                    label: Text(day.shortName),
                    selected: _dayFilter == day,
                    onSelected: (selected) {
                      setState(() => _dayFilter = selected ? day : null);
                    },
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 6,
            ),
            child: Row(
              children: [
                Text(
                  '${results.length} ${results.length == 1 ? 'result' : 'results'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                PopupMenuButton<ClassSortOption>(
                  initialValue: _sort,
                  onSelected: (opt) => setState(() => _sort = opt),
                  itemBuilder: (ctx) => [
                    for (final opt in ClassSortOption.values)
                      PopupMenuItem(
                        value: opt,
                        child: Text(opt.label),
                      ),
                  ],
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        PhosphorIcons.arrowsDownUp,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _sort.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: results.isEmpty
                ? EmptyStateView(
                    icon: PhosphorIcons.magnifyingGlassLight,
                    title: controller.sessions.isEmpty
                        ? 'No classes yet'
                        : 'No matching classes',
                    message: controller.sessions.isEmpty
                        ? 'Add classes to your timetable and they will be searchable here.'
                        : 'Try clearing a filter or searching by subject, room, or teacher.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: results.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final session = results[index];
                      return StaggerReveal(
                        index: index,
                        child: ClassCard(
                          session: session,
                          showDay: true,
                          use24Hour: controller.settings.use24HourFormat,
                          hasClash: controller.clashReport.isSessionClashing(
                            session,
                          ),
                          remindersGloballyEnabled:
                              controller.settings.remindersEnabled,
                          onTap: () => showClassDetailSheet(
                            context: context,
                            session: session,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
