import 'package:classplan/core/motion/motion_config.dart';
import 'package:classplan/core/motion/motion_curves.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(() {
    MotionConfig.ambientLoopsOverride = null;
  });

  group('MotionConfig', () {
    testWidgets('reduceMotion reads MediaQuery.disableAnimations', (tester) async {
      bool? reduced;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (ctx) {
              reduced = MotionConfig.reduceMotion(ctx);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(reduced, isTrue);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: false),
          child: Builder(
            builder: (ctx) {
              reduced = MotionConfig.reduceMotion(ctx);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(reduced, isFalse);
    });

    testWidgets('allowAmbientLoops respects disableAnimations over MotionScope', (tester) async {
      bool? allowed;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MotionScope(
            allowAmbientLoops: true,
            child: Builder(
              builder: (ctx) {
                allowed = MotionConfig.allowAmbientLoops(ctx);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(allowed, isFalse);
    });

    testWidgets('allowAmbientLoops honors MotionScope when motion enabled', (tester) async {
      bool? allowed;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: false),
          child: MotionScope(
            allowAmbientLoops: false,
            child: Builder(
              builder: (ctx) {
                allowed = MotionConfig.allowAmbientLoops(ctx);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(allowed, isFalse);
    });

    testWidgets('allowAmbientLoops falls back to ambientLoopsOverride', (tester) async {
      MotionConfig.ambientLoopsOverride = false;
      bool? allowed;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: false),
          child: Builder(
            builder: (ctx) {
              allowed = MotionConfig.allowAmbientLoops(ctx);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(allowed, isFalse);
    });

    testWidgets('duration collapses to zero when reduced motion is enabled', (tester) async {
      Duration? result;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (ctx) {
              result = MotionConfig.duration(ctx, MotionConfig.medium);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(result, Duration.zero);
    });

    test('MotionScope.updateShouldNotify compares allowAmbientLoops', () {
      const a = MotionScope(allowAmbientLoops: true, child: SizedBox.shrink());
      const b = MotionScope(allowAmbientLoops: true, child: SizedBox.shrink());
      const c = MotionScope(allowAmbientLoops: false, child: SizedBox.shrink());
      expect(b.updateShouldNotify(a), isFalse);
      expect(c.updateShouldNotify(a), isTrue);
    });
  });

  group('MotionCurves', () {
    test('shared easing curves map 0->0 and 1->1 cleanly', () {
      for (final curve in [
        MotionCurves.emphasizedDecel,
        MotionCurves.emphasizedAccel,
        MotionCurves.snappySpring,
        MotionCurves.gentleSettle,
      ]) {
        expect(curve.transform(0.0), closeTo(0.0, 0.001));
        expect(curve.transform(1.0), closeTo(1.0, 0.001));
      }
    });
  });
}
