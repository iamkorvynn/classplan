import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'motion_config.dart';

/// Shimmer placeholder block that gracefully stops repeating when reduced
/// motion is active or ambient loops are disabled in widget tests.
class SkeletonShimmer extends StatefulWidget {
  const SkeletonShimmer({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.radius = AppSpacing.radiusMd,
  });

  final double height;
  final double width;
  final double radius;

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final allowLoops = MotionConfig.allowAmbientLoops(context);
    if (allowLoops && !_started) {
      _started = true;
      _controller.repeat();
    } else if (!allowLoops && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0.5;
      _started = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF1F2532) : const Color(0xFFE7ECF4);
    final highlight = isDark
        ? const Color(0xFF2B3344)
        : const Color(0xFFF3F6FB);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.4 + t * 2.8, 0),
              end: Alignment(-0.2 + t * 2.8, 0),
              colors: [base, highlight, base],
            ),
          ),
        );
      },
    );
  }
}

/// Reusable loading skeleton layout mirroring a vertical list of class cards.
class ClassListSkeleton extends StatelessWidget {
  const ClassListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonShimmer(height: 112, radius: AppSpacing.radiusLg),
          const SizedBox(height: AppSpacing.lg),
          const SkeletonShimmer(height: 20, width: 140, radius: 8),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < itemCount; i++) ...[
            const SkeletonShimmer(height: 78, radius: AppSpacing.radiusLg),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
