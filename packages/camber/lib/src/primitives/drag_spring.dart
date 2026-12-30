import 'dart:async';

import 'package:camber/src/foundation/motion.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Settles a drag in logical pixels at its release speed.
extension DragSpring on AnimationController {
  /// Stops within a fraction of a pixel.
  void settleDrag(
    BuildContext context,
    double target,
    double speed, {
    VoidCallback? then,
  }) {
    if (MediaQuery.disableAnimationsOf(context) ||
        (value == target && speed == 0)) {
      value = target;
      then?.call();
      return;
    }
    final simulation = SpringSimulation(
      CSprings.smooth,
      value,
      target,
      speed,
      tolerance: const Tolerance(distance: .2, velocity: 4),
      snapToEnd: true,
    );
    unawaited(animateWith(simulation).then((_) => then?.call()));
  }
}
