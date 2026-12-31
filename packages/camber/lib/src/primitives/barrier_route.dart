import 'package:flutter/widgets.dart';

/// Internal. What dialogs, drawers and sheets have in common.
///
/// Closes only the top one of several overlays when the backdrop is tapped
/// twice quickly. Flutter lets taps through to the route below as soon as the
/// top one starts to leave, so the second tap would close that one too.
mixin BarrierRoute<T> on ModalRoute<T> {
  Animation<double>? _leaving;

  /// Whether the user can close it with the backdrop, a drag or Back.
  bool get dismissible => barrierDismissible;

  @override
  RoutePopDisposition get popDisposition =>
      dismissible || willHandlePopInternally
      ? super.popDisposition
      : RoutePopDisposition.doNotPop;

  /// Closes it for a button or a drag. Returns false if a [PopScope] inside
  /// keeps it open, after telling that one.
  bool close() {
    if (!isActive) return true;
    if (super.popDisposition == RoutePopDisposition.doNotPop) {
      onPopInvokedWithResult(false, null);
      return false;
    }
    isCurrent ? navigator!.pop() : navigator!.removeRoute(this);
    return true;
  }

  @override
  void didPopNext(Route<dynamic> nextRoute) {
    super.didPopNext(nextRoute);
    _leaving = nextRoute is TransitionRoute ? nextRoute.animation : null;
    changedInternalState();
  }

  @override
  Widget buildModalBarrier() => guardBarrier(super.buildModalBarrier());

  /// Ignores taps on [barrier] while the route on top is leaving. Call it when
  /// overriding [buildModalBarrier].
  Widget guardBarrier(Widget barrier) {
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

/// Internal. Closes the dialog, drawer or sheet around [context].
void closeModal(BuildContext context) {
  final route = ModalRoute.of(context);
  if (route is BarrierRoute<dynamic>) {
    route.close();
  } else {
    Navigator.maybePop(context);
  }
}
