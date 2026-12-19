import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Shared easing curves and spring physics descriptions for ClassPlan.
abstract final class MotionCurves {
  static const Curve emphasizedDecel = Cubic(0.05, 0.7, 0.1, 1.0);
  static const Curve emphasizedAccel = Cubic(0.3, 0.0, 0.8, 0.15);
  static const Curve standard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve snappySpring = Curves.easeOutBack;
  static const Curve gentleSettle = Curves.easeOutCubic;

  /// Soft spring used for sheets, dialogs, and popping badges.
  static const SpringDescription dialogSpring = SpringDescription(
    mass: 1.0,
    stiffness: 340.0,
    damping: 26.0,
  );

  /// Snappier spring used for micro-interactions and active pills.
  static const SpringDescription buttonSpring = SpringDescription(
    mass: 0.8,
    stiffness: 480.0,
    damping: 30.0,
  );
}
