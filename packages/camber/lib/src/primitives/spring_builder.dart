// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:camber/src/foundation/motion.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Rebuilds with a value that springs to [target] whenever it changes.
///
/// Interrupting it keeps the current speed. With reduced motion it jumps.
class SpringBuilder extends StatefulWidget {
  const new({
    required this.target,
    required this.builder,
    this.spring,
    this.child,
    super.key,
  });

  final double target;
  final ValueWidgetBuilder<double> builder;
  final SpringDescription? spring;
  final Widget? child;

  @override
  State<SpringBuilder> createState() => _SpringBuilderState();
}

class _SpringBuilderState extends State<SpringBuilder>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.target,
  );

  @override
  void didUpdateWidget(SpringBuilder oldWidget) {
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

extension SpringTo on AnimationController {
  /// Springs to [target], or jumps when the device asks for reduced motion.
  void springTo(
    BuildContext context,
    double target, {
    SpringDescription? spring,
    VoidCallback? then,
  }) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      value = target;
      then?.call();
      return;
    }
    final simulation = SpringSimulation(
      spring ?? CSprings.snappy,
      value,
      target,
      velocity,
      snapToEnd: true,
    );
    unawaited(animateWith(simulation).then((_) => then?.call()));
  }
}
