// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// Moves a route in and out with a [CSpring].
mixin SpringRoute<T> on TransitionRoute<T> {
  CSpring get spring;

  Simulation? _simulation;

  /// The speed the route was let go with, in full transitions per second.
  double releaseVelocity = 0;

  /// The motion of the place that opened the route, which can have a theme of
  /// its own. The one around the navigator by default.
  CMotion? get motion => null;

  CSpring get resolvedSpring =>
      spring.resolve(motion ?? motionOf(navigator!.context));

  @override
  Simulation? createSimulation({required bool forward}) {
    final velocity = releaseVelocity;
    releaseVelocity = 0;
    var movement = resolvedSpring;
    // Bouncing on the way out only keeps people waiting.
    if (!forward && movement.bounce > 0) {
      movement = CSpring(ms: (movement.ms * .7).round());
    }
    return _simulation = movement.simulate(
      controller!.value,
      forward ? 1 : 0,
      velocity: velocity,
      // A pixel or less isn't worth waiting for.
      tolerance: const Tolerance(velocity: .01),
    );
  }

  double get _value {
    final elapsed = controller?.lastElapsedDuration;
    final simulation = _simulation;
    if (simulation == null ||
        elapsed == null ||
        controller!.status != AnimationStatus.forward ||
        controller!.value < 1) {
      return animation!.value;
    }
    return simulation.x(
      elapsed.inMicroseconds / Duration.microsecondsPerSecond,
    );
  }

  /// Like [animation], but it can bounce past 1. The controller of a route
  /// can't.
  late final Animation<double> springAnimation = _Unclamped(this);
}

class _Unclamped extends Animation<double>
    with AnimationWithParentMixin<double> {
  new(this.route);

  final SpringRoute<dynamic> route;

  @override
  Animation<double> get parent => route.animation!;

  @override
  double get value => route._value;
}
