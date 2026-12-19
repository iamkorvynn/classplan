import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/motion/motion_config.dart';
import 'core/motion/motion_curves.dart';
import 'core/theme/app_theme.dart';
import 'state/app_scope.dart';
import 'state/classplan_controller.dart';
import 'ui/screens/home_shell.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/splash_screen.dart';

/// Root ClassPlan widget managing splash transition, theme cross-fade,
/// onboarding gate, and main shell.
class ClassPlanApp extends StatefulWidget {
  const ClassPlanApp({
    super.key,
    required this.controller,
    this.splashDuration = const Duration(milliseconds: 950),
    this.allowAmbientLoops,
  });

  final ClassPlanController controller;
  final Duration splashDuration;
  final bool? allowAmbientLoops;

  @override
  State<ClassPlanApp> createState() => _ClassPlanAppState();
}

class _ClassPlanAppState extends State<ClassPlanApp> {
  late bool _showSplash;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _showSplash = widget.splashDuration > Duration.zero;
    if (_showSplash) {
      _splashTimer = Timer(widget.splashDuration, () {
        if (mounted) setState(() => _showSplash = false);
      });
    }
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: widget.controller,
      child: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final settings = widget.controller.settings;
          final app = MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            themeMode: settings.themeMode,
            theme: AppTheme.light(settings.accentIndex),
            darkTheme: AppTheme.dark(settings.accentIndex),
            themeAnimationDuration: AppTheme.themeTransitionDuration,
            themeAnimationCurve: Curves.easeInOutCubic,
            home: _buildRoot(context),
          );

          if (widget.allowAmbientLoops != null) {
            return MotionScope(
              allowAmbientLoops: widget.allowAmbientLoops!,
              child: app,
            );
          }
          return app;
        },
      ),
    );
  }

  Widget _buildRoot(BuildContext context) {
    final controller = widget.controller;
    final reduced = MotionConfig.reduceMotion(context);

    final Widget screen;
    if (_showSplash || !controller.initialized) {
      screen = const SplashScreen(key: ValueKey('splash'));
    } else if (!controller.settings.onboardingCompleted) {
      screen = OnboardingScreen(
        key: const ValueKey('onboarding'),
        onFinished: controller.completeOnboarding,
      );
    } else {
      screen = const HomeShell(key: ValueKey('home'));
    }

    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : MotionConfig.slow,
      switchInCurve: MotionCurves.emphasizedDecel,
      switchOutCurve: MotionCurves.emphasizedAccel,
      child: screen,
    );
  }
}
