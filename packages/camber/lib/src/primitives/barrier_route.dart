import 'package:flutter/widgets.dart';

/// Closes only the top one of several overlays when the backdrop is tapped
/// twice quickly.
///
/// Flutter lets taps through to the route below as soon as the top one starts
/// to leave, so the second tap would close that one too.
mixin BarrierRoute<T> on ModalRoute<T> {
  Animation<double>? _leaving;

  @override
  void didPopNext(Route<dynamic> nextRoute) {
    super.didPopNext(nextRoute);
    _leaving = nextRoute is TransitionRoute ? nextRoute.animation : null;
    changedInternalState();
  }

  @override
  Widget buildModalBarrier() {
    final barrier = super.buildModalBarrier();
    final leaving = _leaving;
    if (leaving == null) return barrier;
    return AnimatedBuilder(
      animation: leaving,
      builder: (context, child) => AbsorbPointer(
        absorbing: leaving.status == AnimationStatus.reverse,
        child: child,
      ),
      child: barrier,
    );
  }
}
