import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

/// Springs from one status to the next.
class StatusSwitcher extends StatelessWidget {
  /// Switches whenever the type or key of [child] changes.
  const new({required this.child, this.scale = .6, super.key});

  /// The current status.
  final Widget child;

  /// How small it is before it arrives.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final spring = CSpring.pop.resolve(CTheme.of(context).motion);
    return AnimatedSwitcher(
      duration: Duration(milliseconds: still ? 0 : spring.ms),
      switchInCurve: spring.ms == 0 ? Curves.linear : _SpringCurve(spring),
      switchOutCurve: const Interval(.5, 1),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: animation.drive(Tween(begin: scale, end: 1)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// A spring for widgets that only take a curve.
class _SpringCurve extends Curve {
  new(CSpring spring)
    : _simulation = spring.simulate(0, 1),
      _seconds = spring.ms / 1000;

  final Simulation _simulation;
  final double _seconds;

  @override
  double transformInternal(double t) {
    // Lands exactly on 1, which the spring only comes close to in this time.
    final rest = 1 - _simulation.x(_seconds);
    return _simulation.x(t * _seconds) + rest * t;
  }
}

/// Text that fades into the next one.
class StatusText extends StatelessWidget {
  /// Switches whenever [text] changes.
  const new(this.text, {this.style, super.key});

  /// The current text.
  final String text;

  /// Its look.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    // The new one, from the start.
    label: text,
    excludeSemantics: true,
    child: AnimatedSwitcher(
      duration: Duration(
        milliseconds: MediaQuery.maybeDisableAnimationsOf(context) ?? false
            ? 0
            : CSpring.move.resolve(CTheme.of(context).motion).ms,
      ),
      // One leaves before the other arrives, as text on text is hard to read.
      switchInCurve: const Interval(.4, 1, curve: Curves.easeOutCubic),
      switchOutCurve: const Interval(.6, 1),
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: animation.drive(
            Tween(begin: const Offset(0, .3), end: Offset.zero),
          ),
          child: child,
        ),
      ),
      child: Text(text, key: ValueKey(text), style: style),
    ),
  );
}
