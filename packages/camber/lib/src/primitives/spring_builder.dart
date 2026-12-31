import 'dart:async';

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// Rebuilds with a value that springs to [target] whenever it changes.
///
/// ```dart
/// CSpringBuilder(
///   target: open ? 1 : 0,
///   spring: const CSpring(ms: 500, bounce: .3),
///   builder: (context, value, child) =>
///       Transform.rotate(angle: value * math.pi, child: child),
///   child: chevron,
/// );
/// ```
///
/// Interrupting it keeps the current speed. With reduced motion it jumps.
class CSpringBuilder extends StatefulWidget {
  /// Creates a value that follows [target].
  const new({
    required this.target,
    required this.builder,
    this.spring = CSpring.press,
    this.child,
    super.key,
  });

  /// Where the value goes.
  final double target;

  /// Builds with the current value, which can overshoot [target].
  final ValueWidgetBuilder<double> builder;

  /// How it moves.
  final CSpring spring;

  /// A part of the result that doesn't depend on the value.
  final Widget? child;

  @override
  State<CSpringBuilder> createState() => _SpringBuilderState();
}

class _SpringBuilderState extends State<CSpringBuilder>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.target,
  );

  @override
  void didUpdateWidget(CSpringBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _controller.springTo(context, widget.target, spring: widget.spring);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) =>
        widget.builder(context, _controller.value, child),
    child: widget.child,
  );
}

/// Internal. Moves a controller the way the theme wants it.
extension SpringTo on AnimationController {
  /// Springs to [target], or jumps when the device asks for reduced motion.
  void springTo(
    BuildContext context,
    double target, {
    CSpring spring = CSpring.press,
    VoidCallback? then,
  }) {
    final movement = spring.resolve(motionOf(context));
    if (movement.ms == 0 ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      value = target;
      then?.call();
      return;
    }
    final simulation = movement.simulate(value, target, velocity: velocity);
    unawaited(animateWith(simulation).then((_) => then?.call()));
  }
}
