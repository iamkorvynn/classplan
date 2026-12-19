import 'package:classplan/core/icons/phosphor_icons.dart';
import 'package:classplan/core/motion/animated_counter.dart';
import 'package:classplan/core/motion/animated_progress_bar.dart';
import 'package:classplan/core/motion/animated_progress_ring.dart';
import 'package:classplan/core/motion/empty_state_view.dart';
import 'package:classplan/core/motion/page_transitions.dart';
import 'package:classplan/core/motion/pressable_scale.dart';
import 'package:classplan/core/motion/shake_widget.dart';
import 'package:classplan/core/motion/skeleton_shimmer.dart';
import 'package:classplan/core/motion/stagger_reveal.dart';
import 'package:classplan/core/motion/success_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('AnimatedCounter & AnimatedDecimalCounter', () {
    testWidgets('animates integer counter to target and settles', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(child: const AnimatedCounter(value: 14, suffix: ' cls')),
      );
      await tester.pumpAndSettle();
      expect(find.text('14 cls'), findsOneWidget);
    });

    testWidgets('renders immediately when reduced motion is enabled', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(
          disableAnimations: true,
          child: const AnimatedCounter(value: 7, prefix: '#'),
        ),
      );
      expect(find.text('#7'), findsOneWidget);
    });

    testWidgets('AnimatedDecimalCounter formats whole and fractional values', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(
          child: const Column(
            children: [
              AnimatedDecimalCounter(value: 6.0, suffix: 'h'),
              AnimatedDecimalCounter(value: 4.5, suffix: 'h'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('6h'), findsOneWidget);
      expect(find.text('4.5h'), findsOneWidget);
    });
  });

  group('AnimatedProgressBar & AnimatedProgressRing', () {
    testWidgets('progress bar animates and clamps out-of-range fractions', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(
          child: const Column(
            children: [
              AnimatedProgressBar(fraction: -0.5),
              AnimatedProgressBar(fraction: 0.65),
              AnimatedProgressBar(fraction: 1.5),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final boxes = tester.widgetList<FractionallySizedBox>(
        find.byType(FractionallySizedBox),
      ).toList();
      expect(boxes[0].widthFactor, 0.0);
      expect(boxes[1].widthFactor, closeTo(0.65, 0.01));
      expect(boxes[2].widthFactor, 1.0);
    });

    testWidgets('progress ring renders center child and handles reduced motion', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(
          disableAnimations: true,
          child: const AnimatedProgressRing(
            progress: 0.75,
            child: Text('75%'),
          ),
        ),
      );
      expect(find.text('75%'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });

  group('SkeletonShimmer & ClassListSkeleton', () {
    testWidgets('settles cleanly when ambient loops are disabled', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(
          allowAmbientLoops: false,
          child: const ClassListSkeleton(itemCount: 3),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SkeletonShimmer), findsNWidgets(5));
    });
  });

  group('EmptyStateView', () {
    testWidgets('fires action callback exactly once when CTA button tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrapTestApp(
          child: EmptyStateView(
            icon: PhosphorIcons.calendarBlankLight,
            title: 'Nothing here',
            message: 'Add your first item.',
            actionLabel: 'Add now',
            actionIcon: PhosphorIcons.plusBold,
            onAction: () => taps++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add now'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('Micro-interaction widgets', () {
    testWidgets('PressableScale invokes onTap and settles', (tester) async {
      var tapped = 0;
      await tester.pumpWidget(
        wrapTestApp(
          child: PressableScale(
            onTap: () => tapped++,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Tap me'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Tap me'));
      await tester.pumpAndSettle();
      expect(tapped, 1);
    });

    testWidgets('ShakeWidget shakes when triggerCount increments and settles', (tester) async {
      Widget build(int count) => wrapTestApp(
        child: ShakeWidget(triggerCount: count, child: const Text('Form')),
      );
      await tester.pumpWidget(build(0));
      await tester.pumpWidget(build(1));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Form'), findsOneWidget);
    });

    testWidgets('StaggerReveal renders child in both normal and reduced motion', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(child: const StaggerReveal(index: 2, child: Text('Item'))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Item'), findsOneWidget);

      await tester.pumpWidget(
        wrapTestApp(
          disableAnimations: true,
          child: const StaggerReveal(index: 2, child: Text('Fast')),
        ),
      );
      expect(find.text('Fast'), findsOneWidget);
    });

    testWidgets('FeedbackBadge shows success and error states', (tester) async {
      await tester.pumpWidget(wrapTestApp(child: const FeedbackBadge(isSuccess: true)));
      await tester.pumpAndSettle();
      expect(find.byIcon(PhosphorIcons.checkCircleFill), findsOneWidget);

      await tester.pumpWidget(wrapTestApp(child: const FeedbackBadge(isSuccess: false)));
      await tester.pumpAndSettle();
      expect(find.byIcon(PhosphorIcons.warningCircleFill), findsOneWidget);
    });

    testWidgets('buildFadeThroughRoute and showSpringDialog transition cleanly', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(
          child: Builder(
            builder: (ctx) => Column(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).push<void>(
                    buildFadeThroughRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Page 2')),
                        body: const Text('Second'),
                      ),
                    ),
                  ),
                  child: const Text('Push'),
                ),
                TextButton(
                  onPressed: () => showSpringDialog<void>(
                    context: ctx,
                    builder: (_) => const AlertDialog(title: Text('Spring')),
                  ),
                  child: const Text('Dialog'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Push'));
      await tester.pumpAndSettle();
      expect(find.text('Second'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Spring'), findsOneWidget);
    });
  });
}
