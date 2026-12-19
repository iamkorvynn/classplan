import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/animated_progress_bar.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/weekly_stats.dart';

/// Animated Morning / Afternoon / Evening time distribution card.
class DistributionCard extends StatelessWidget {
  const DistributionCard({super.key, required this.buckets});

  final List<TimeOfDayBucket> buckets;

  IconData _iconFor(String label) {
    return switch (label) {
      'Morning' => PhosphorIcons.sunHorizon,
      'Afternoon' => PhosphorIcons.sun,
      _ => PhosphorIcons.moonStars,
    };
  }

  Color _colorFor(String label, ColorScheme scheme) {
    return switch (label) {
      'Morning' => const Color(0xFFD18210),
      'Afternoon' => scheme.primary,
      _ => const Color(0xFF6B4CE6),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Time of Day', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < buckets.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm + 2),
              _BucketRow(
                bucket: buckets[i],
                icon: _iconFor(buckets[i].label),
                color: _colorFor(buckets[i].label, scheme),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BucketRow extends StatelessWidget {
  const _BucketRow({
    required this.bucket,
    required this.icon,
    required this.color,
  });

  final TimeOfDayBucket bucket;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pct = (bucket.fraction * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: AppSpacing.xs),
            Text(
              bucket.label,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(width: 6),
            Text(
              bucket.rangeLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            Text(
              '${bucket.classCount} • ${TimeUtils.formatDuration(bucket.totalMinutes)} ($pct%)',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AnimatedProgressBar(
          fraction: bucket.fraction,
          color: color,
          height: 9,
        ),
      ],
    );
  }
}
