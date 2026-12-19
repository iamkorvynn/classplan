import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'motion_config.dart';
import 'motion_curves.dart';

/// Fade-through + subtle vertical slide route transition (no hard cuts).
PageRouteBuilder<T> buildFadeThroughRoute<T>({
  required WidgetBuilder builder,
  Duration duration = const Duration(milliseconds: 300),
}) {
  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MotionConfig.reduceMotion(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: MotionCurves.emphasizedDecel,
        reverseCurve: MotionCurves.emphasizedAccel,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0.0, 0.035),
        end: Offset.zero,
      ).animate(curved);

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}

/// Presents a dialog with a springy scale + fade entrance.
Future<T?> showSpringDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reduced = MotionConfig.reduceMotion(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 340),
    pageBuilder: (ctx, animation, secondaryAnimation) => builder(ctx),
    transitionBuilder: (ctx, animation, secondaryAnimation, child) {
      if (reduced) return child;
      final scaleCurve = CurvedAnimation(
        parent: animation,
        curve: MotionCurves.snappySpring,
        reverseCurve: MotionCurves.emphasizedAccel,
      );
      final fadeCurve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      );
      return FadeTransition(
        opacity: fadeCurve,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(scaleCurve),
          child: child,
        ),
      );
    },
  );
}

/// Presents a modal bottom sheet with a smooth springy upward reveal.
Future<T?> showSpringModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool useSafeArea = true,
}) {
  final reduced = MotionConfig.reduceMotion(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    showDragHandle: true,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusXl),
      ),
    ),
    sheetAnimationStyle: reduced
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: Duration(milliseconds: 360),
            reverseDuration: Duration(milliseconds: 240),
            curve: MotionCurves.emphasizedDecel,
            reverseCurve: MotionCurves.emphasizedAccel,
          ),
    builder: builder,
  );
}
