import 'dart:async';

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/theme/theme.dart';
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
    final movement = CSpring.move.resolve(motionOf(context));
    if (movement.ms == 0 ||
        MediaQuery.disableAnimationsOf(context) ||
        (value == target && speed == 0)) {
      value = target;
      then?.call();
      return;
    }
    final simulation = movement.simulate(
      value,
      target,
      velocity: speed,
      tolerance: const Tolerance(distance: .2, velocity: 4),
    );
    unawaited(animateWith(simulation).then((_) => then?.call()));
  }
}
