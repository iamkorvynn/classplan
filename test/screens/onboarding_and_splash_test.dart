import 'package:classplan/ui/screens/onboarding_screen.dart';
import 'package:classplan/ui/screens/splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('SplashScreen', () {
    testWidgets('renders brand name and tagline cleanly', (tester) async {
      await tester.pumpWidget(wrapTestApp(child: const SplashScreen()));
      await tester.pumpAndSettle();
      expect(find.text('ClassPlan'), findsOneWidget);
      expect(find.text('Your week, clearly scheduled.'), findsOneWidget);
    });

    testWidgets('renders immediately under reduced motion', (tester) async {
      await tester.pumpWidget(
        wrapTestApp(disableAnimations: true, child: const SplashScreen()),
      );
      expect(find.text('ClassPlan'), findsOneWidget);
    });
  });

  group('OnboardingScreen', () {
    testWidgets('steps through all 3 pages and finishes once', (tester) async {
      var finished = 0;
      await tester.pumpWidget(
        wrapTestApp(child: OnboardingScreen(onFinished: () => finished++)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Map out your week'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Catch clashes early'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Arrive right on time'), findsOneWidget);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(finished, 1);
    });

    testWidgets('Skip invokes onFinished immediately', (tester) async {
      var finished = 0;
      await tester.pumpWidget(
        wrapTestApp(child: OnboardingScreen(onFinished: () => finished++)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(finished, 1);
    });
  });
}
