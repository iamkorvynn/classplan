import 'package:material_ui/material_ui.dart';

import 'motion_config.dart';
import 'motion_curves.dart';

/// Animates an integer counter smoothly from its previous value to [value].
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = MotionConfig.counter,
  });

  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = MotionConfig.duration(context, duration);
    if (effectiveDuration == Duration.zero) {
      return Text('$prefix$value$suffix', style: style);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: effectiveDuration,
      curve: MotionCurves.emphasizedDecel,
      builder: (context, animatedValue, _) {
        return Text('$prefix${animatedValue.round()}$suffix', style: style);
      },
    );
  }
}

/// Animates a decimal number (such as weekly hours) smoothly to [value].
class AnimatedDecimalCounter extends StatelessWidget {
  const AnimatedDecimalCounter({
    super.key,
    required this.value,
    this.style,
    this.suffix = '',
    this.decimals = 1,
    this.duration = MotionConfig.counter,
  });

  final double value;
  final TextStyle? style;
  final String suffix;
  final int decimals;
  final Duration duration;

  String _format(double v) {
    if (v == v.roundToDouble()) return '${v.round()}$suffix';
    final formatted = v.toStringAsFixed(decimals);
    return formatted.endsWith('.0')
        ? '${v.round()}$suffix'
        : '$formatted$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = MotionConfig.duration(context, duration);
    if (effectiveDuration == Duration.zero) {
      return Text(_format(value), style: style);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: effectiveDuration,
      curve: MotionCurves.emphasizedDecel,
      builder: (context, animatedValue, _) =>
          Text(_format(animatedValue), style: style),
    );
  }
}
