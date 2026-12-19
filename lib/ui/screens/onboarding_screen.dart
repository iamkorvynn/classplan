import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/motion_config.dart';
import '../../core/motion/motion_curves.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/theme/app_spacing.dart';

/// 3-page skippable onboarding shown on first launch.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.secondaryIcon,
    required this.title,
    required this.subtitle,
    required this.accent,
  });

  final IconData icon;
  final IconData secondaryIcon;
  final String title;
  final String subtitle;
  final Color accent;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _pages = <_OnboardingPageData>[
    _OnboardingPageData(
      icon: PhosphorIcons.calendarDotsFill,
      secondaryIcon: PhosphorIcons.sparkleFill,
      title: 'Map out your week',
      subtitle:
          'Organize every lecture, lab, and seminar in a crisp Monday–Sunday grid with custom colours.',
      accent: Color(0xFF2E5BE0),
    ),
    _OnboardingPageData(
      icon: PhosphorIcons.warningFill,
      secondaryIcon: PhosphorIcons.clockCountdownFill,
      title: 'Catch clashes early',
      subtitle:
          'Automatic overlap detection warns you before double-booking, while Today tracks your next class.',
      accent: Color(0xFF0E7C7B),
    ),
    _OnboardingPageData(
      icon: PhosphorIcons.bellRingingFill,
      secondaryIcon: PhosphorIcons.chartBarFill,
      title: 'Arrive right on time',
      subtitle:
          'Get local reminders before class starts and explore your busiest days with clean weekly insights.',
      accent: Color(0xFF6B4CE6),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextOrFinish() {
    if (_currentPage >= _pages.length - 1) {
      widget.onFinished();
      return;
    }
    final reduced = MotionConfig.reduceMotion(context);
    if (reduced) {
      _pageController.jumpToPage(_currentPage + 1);
    } else {
      _pageController.nextPage(
        duration: MotionConfig.medium,
        curve: MotionCurves.emphasizedDecel,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduced = MotionConfig.reduceMotion(context);
    final isLast = _currentPage == _pages.length - 1;
    final activeAccent = _pages[_currentPage].accent;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              child: Row(
                children: [
                  Text(
                    'ClassPlan',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onFinished,
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  return _OnboardingSlide(
                    data: _pages[index],
                    reduced: reduced,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Row(
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: reduced ? Duration.zero : MotionConfig.fast,
                          curve: MotionCurves.emphasizedDecel,
                          margin: const EdgeInsets.only(right: 8),
                          height: 8,
                          width: i == _currentPage ? 28 : 8,
                          decoration: BoxDecoration(
                            color: i == _currentPage
                                ? activeAccent
                                : scheme.outlineVariant,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  PressableScale(
                    onTap: _nextOrFinish,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: activeAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _nextOrFinish,
                      icon: Icon(
                        isLast
                            ? PhosphorIcons.checkBold
                            : PhosphorIcons.arrowRightBold,
                        size: 18,
                      ),
                      label: Text(isLast ? 'Get started' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.data, required this.reduced});

  final _OnboardingPageData data;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final hero = SizedBox(
      width: 196,
      height: 196,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: data.accent.withValues(alpha: 0.12),
            ),
          ),
          Container(
            width: 118,
            height: 118,
            decoration: BoxDecoration(
              color: data.accent,
              borderRadius: BorderRadius.circular(36),
              boxShadow: [
                BoxShadow(
                  color: data.accent.withValues(alpha: 0.32),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(data.icon, size: 54, color: Colors.white),
          ),
          Positioned(
            top: 22,
            right: 22,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: data.accent.withValues(alpha: 0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(data.secondaryIcon, size: 22, color: data.accent),
            ),
          ),
        ],
      ),
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        hero,
        const SizedBox(height: AppSpacing.xl),
        Text(
          data.title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            data.subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ),
      ],
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: reduced
            ? content
            : content
                  .animate()
                  .fadeIn(
                    duration: MotionConfig.medium,
                    curve: MotionCurves.emphasizedDecel,
                  )
                  .slideY(begin: 0.08, end: 0),
      ),
    );
  }
}
