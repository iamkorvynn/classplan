import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'motion_config.dart';

/// Horizontal shake micro-interaction triggered whenever [triggerCount] increments.
class ShakeWidget extends StatefulWidget {
  const ShakeWidget({
    super.key,
    required this.triggerCount,
    required this.child,
    this.offset = 7.0,
    this.duration = const Duration(milliseconds: 360),
  });

  final int triggerCount;
  final Widget child;
  final double offset;
  final Duration duration;

  @override
  State<ShakeWidget> createState() => _ShakeWidgetState();
}

class _ShakeWidgetState extends State<ShakeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didUpdateWidget(covariant ShakeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerCount != oldWidget.triggerCount &&
        !MotionConfig.reduceMotion(context)) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        final decay = 1.0 - t;
        final dx = math.sin(t * math.pi * 6) * widget.offset * decay;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}
