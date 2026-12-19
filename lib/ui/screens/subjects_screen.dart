import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/empty_state_view.dart';
import '../../core/motion/page_transitions.dart';
import '../../core/motion/skeleton_shimmer.dart';
import '../../core/motion/stagger_reveal.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/subject_summary.dart';
import '../../data/services/subject_aggregator.dart';
import '../../state/app_scope.dart';
import '../widgets/subject_tile.dart';
import 'class_form_sheet.dart';
import 'subject_detail_screen.dart';

/// Derived subjects directory with per-subject class counts, search, filter, and sort.
class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _onlyWithClashes = false;
  SubjectSortOption _sort = SubjectSortOption.nameAsc;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (controller.isLoading) {
      return const ClassListSkeleton(itemCount: 4);
    }

    if (controller.subjects.isEmpty) {
      return EmptyStateView(
        icon: PhosphorIcons.booksLight,
        title: 'No subjects yet',
        message:
            'Subjects appear automatically as you add classes, along with weekly session counts and hours.',
        actionLabel: 'Add class',
        actionIcon: PhosphorIcons.plusBold,
        onAction: () => showClassFormSheet(context: context),
      );
    }

    final filtered = SubjectAggregator.filterAndSort(
      controller.subjects,
      query: _query,
      onlyWithClashes: _onlyWithClashes,
      sort: _sort,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.xs,
            AppSpacing.screenPadding,
            AppSpacing.xs,
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Filter subjects, teachers, rooms...',
              prefixIcon: const Icon(PhosphorIcons.magnifyingGlass, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear filter',
                      icon: const Icon(PhosphorIcons.x, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: 4,
          ),
          child: Row(
            children: [
              FilterChip(
                label: const Text('With clashes'),
                avatar: Icon(
                  PhosphorIcons.warning,
                  size: 15,
                  color: _onlyWithClashes
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                ),
                selected: _onlyWithClashes,
                onSelected: (v) => setState(() => _onlyWithClashes = v),
              ),
              const Spacer(),
              PopupMenuButton<SubjectSortOption>(
                initialValue: _sort,
                onSelected: (opt) => setState(() => _sort = opt),
                itemBuilder: (_) => [
                  for (final opt in SubjectSortOption.values)
                    PopupMenuItem(value: opt, child: Text(opt.label)),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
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
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateView(
                  icon: PhosphorIcons.magnifyingGlassLight,
                  title: 'No matching subjects',
                  message: 'Try a different keyword or turn off the clash filter.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.xs,
                    AppSpacing.screenPadding,
                    104,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final subject = filtered[index];
                    return StaggerReveal(
                      index: index,
                      child: SubjectTile(
                        summary: subject,
                        onTap: () {
                          Navigator.of(context).push<void>(
                            buildFadeThroughRoute(
                              builder: (_) => SubjectDetailScreen(
                                subjectKey: subject.key,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
