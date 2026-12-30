import 'dart:math' as math;

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// How a page comes in and leaves.
enum CPageTransition {
  /// [slide] on iOS, [rise] on Android, and [fade] everywhere else.
  adaptive,

  /// Slides in from the side and pushes the previous page back. Swiping from
  /// the edge of the screen goes back.
  slide,

  /// Fades in while moving up a little. Follows the back gesture of Android.
  rise,

  /// Only fades.
  fade,
}

/// A page that comes in the way users of each platform expect.
///
/// ```dart
/// Navigator.push(context, CPageRoute(builder: (context) => const Details()));
/// ```
///
/// To use it for named routes and the home page as well, pass [CPageRoute.from]
/// to your app:
///
/// ```dart
/// WidgetsApp(pageRouteBuilder: CPageRoute.from);
/// ```
///
/// For routers with a list of pages, such as go_router, use [CPage].
class CPageRoute<T> extends PageRoute<T> with _CPageRouteMixin<T> {
  /// Creates a route.
  new({
    required this.builder,
    this.transition = CPageTransition.adaptive,
    this.maintainState = true,
    super.settings,
    super.fullscreenDialog,
  });

  /// Matches [WidgetsApp.pageRouteBuilder].
  static PageRoute<T> from<T>(RouteSettings settings, WidgetBuilder builder) =>
      CPageRoute<T>(settings: settings, builder: builder);

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final CPageTransition transition;

  @override
  final bool maintainState;

  @override
  Widget buildContent(BuildContext context) => builder(context);
}

/// The [Page] version of [CPageRoute], for [Navigator.pages] and routers.
class CPage<T> extends Page<T> {
  /// Creates a page.
  const new({
    required this.child,
    this.transition = CPageTransition.adaptive,
    this.maintainState = true,
    this.fullscreenDialog = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
    super.canPop,
    super.onPopInvoked,
  });

  /// The content.
  final Widget child;

  /// How the page comes in and leaves.
  final CPageTransition transition;

  /// See [ModalRoute.maintainState].
  final bool maintainState;

  /// See [PageRoute.fullscreenDialog].
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) => _PageBasedRoute<T>(this);
}

class _PageBasedRoute<T> extends PageRoute<T> with _CPageRouteMixin<T> {
  new(CPage<T> page) : super(settings: page);

  CPage<T> get _page => settings as CPage<T>;

  @override
  CPageTransition get transition => _page.transition;

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;

  @override
  Widget buildContent(BuildContext context) => _page.child;
}

mixin _CPageRouteMixin<T> on PageRoute<T> {
  CPageTransition get transition;

  Widget buildContent(BuildContext context);

  /// The speed the page was let go with, in screen widths per second.
  double _velocity = 0;

  bool get _still =>
      MediaQuery.maybeDisableAnimationsOf(navigator!.context) ?? false;

  CPageTransition get _transition => switch (transition) {
    _ when _still => CPageTransition.fade,
    CPageTransition.adaptive => switch (defaultTargetPlatform) {
      TargetPlatform.iOS => CPageTransition.slide,
      TargetPlatform.android => CPageTransition.rise,
      _ => CPageTransition.fade,
    },
    final transition => transition,
  };

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 220);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 180);

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is _CPageRouteMixin && !nextRoute.fullscreenDialog;

  @override
  Simulation? createSimulation({required bool forward}) {
    if (_transition != CPageTransition.slide) return null;
    final velocity = _velocity;
    _velocity = 0;
    return SpringSimulation(
      CSprings.smooth,
      controller!.value,
      forward ? 1 : 0,
      velocity,
      // A pixel or less isn't worth waiting for.
      tolerance: const Tolerance(velocity: .01),
      snapToEnd: true,
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: buildContent(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = switch (_transition) {
      CPageTransition.slide => _SlideTransition(
        animation: animation,
        vertical: fullscreenDialog,
        child: fullscreenDialog ? child : _EdgeSwipe(route: this, child: child),
      ),
      CPageTransition.rise => _RiseTransition(route: this, child: child),
      _ => FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
        child: child,
      ),
    };
    // How this page makes room is up to the one that covers it.
    return _Covered(animation: secondaryAnimation, route: this, child: page);
  }

  void _startSwipe() => navigator!.didStartUserGesture();

  void _swipe(double delta) => controller!.value -= delta;

  void _endSwipe(double velocity) {
    final navigator = this.navigator!;
    final controller = this.controller!;
    // Something else may have closed or covered the page in the meantime.
    final stays = !isCurrent
        ? isActive
        : velocity.abs() > 1
        ? velocity < 0
        : controller.value > .5;
    _velocity = -velocity;
    if (stays) {
      controller.animateWith(createSimulation(forward: true)!);
    } else if (isCurrent) {
      navigator.pop();
    }
    if (!controller.isAnimating) return navigator.didStopUserGesture();
    void stopped(AnimationStatus status) {
      if (status.isAnimating) return;
      controller.removeStatusListener(stopped);
      navigator.didStopUserGesture();
    }

    controller.addStatusListener(stopped);
  }
}

/// Moves a page in from the side, or from below.
class _SlideTransition extends StatelessWidget {
  const new({
    required this.animation,
    required this.vertical,
    required this.child,
  });

  final Animation<double> animation;
  final bool vertical;
  final Widget child;

  @override
  Widget build(BuildContext context) => SlideTransition(
    position: animation.drive(
      Tween(
        begin: vertical ? const Offset(0, 1) : const Offset(1, 0),
        end: Offset.zero,
      ),
    ),
    textDirection: Directionality.of(context),
    child: DecoratedBoxTransition(
      decoration: animation.drive(
        DecorationTween(
          begin: const BoxDecoration(
            boxShadow: [BoxShadow(color: Color(0x00000000), blurRadius: 24)],
          ),
          end: const BoxDecoration(
            boxShadow: [BoxShadow(color: Color(0x1F000000), blurRadius: 24)],
          ),
        ),
      ),
      child: child,
    ),
  );
}

/// Moves a page back while another one slides over it.
class _Covered extends StatelessWidget {
  const new({
    required this.animation,
    required this.route,
    required this.child,
  });

  final Animation<double> animation;
  final _CPageRouteMixin<dynamic> route;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (route._transition != CPageTransition.slide) return child;
    final colors = CTheme.of(context).colors;
    return SlideTransition(
      position: animation.drive(
        Tween(begin: Offset.zero, end: const Offset(-.3, 0)),
      ),
      textDirection: Directionality.of(context),
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            color: colors.backdrop.withValues(
              alpha: colors.backdrop.a * .6 * animation.value,
            ),
          ),
          child: child,
        ),
        child: child,
      ),
    );
  }
}

/// Goes back when dragged from the edge where the page came in.
class _EdgeSwipe extends StatefulWidget {
  const new({required this.route, required this.child});

  final _CPageRouteMixin<dynamic> route;
  final Widget child;

  @override
  State<_EdgeSwipe> createState() => _EdgeSwipeState();
}

class _EdgeSwipeState extends State<_EdgeSwipe> {
  late final _drag = HorizontalDragGestureRecognizer(debugOwner: this)
    ..onStart = _start
    ..onUpdate = _update
    ..onEnd = ((details) => _end(details.primaryVelocity ?? 0))
    ..onCancel = () => _end(0);
  bool _dragging = false;

  /// Turns pixels into screen widths, positive for going back.
  double _toWidths(double pixels) =>
      pixels /
      context.size!.width *
      (Directionality.of(context) == TextDirection.rtl ? -1 : 1);

  void _start(DragStartDetails _) {
    _dragging = true;
    widget.route._startSwipe();
  }

  void _update(DragUpdateDetails details) =>
      widget.route._swipe(_toWidths(details.primaryDelta!));

  void _end(double velocity) {
    // Also called for a touch that never became a drag.
    if (!_dragging) return;
    _dragging = false;
    widget.route._endSwipe(_toWidths(velocity));
  }

  @override
  void dispose() {
    _drag.dispose();
    final navigator = widget.route.navigator;
    if (_dragging && navigator != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator.mounted) navigator.didStopUserGesture();
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          // Reaches past a notch on that side.
          width: math.max(rtl ? padding.right : padding.left, 20),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (event) {
              if (widget.route.popGestureEnabled) _drag.addPointer(event);
            },
          ),
        ),
      ],
    );
  }
}

/// Fades and rises. Shrinks along with the back gesture of Android.
class _RiseTransition extends StatefulWidget {
  const new({required this.route, required this.child});

  final _CPageRouteMixin<dynamic> route;
  final Widget child;

  @override
  State<_RiseTransition> createState() => _RiseTransitionState();
}

class _RiseTransitionState extends State<_RiseTransition>
    with WidgetsBindingObserver {
  /// From 0 to 1 while the user is swiping, and until the page is gone.
  double? _back;
  SwipeEdge _edge = SwipeEdge.left;

  _CPageRouteMixin<dynamic> get _route => widget.route;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    if (backEvent.isButtonEvent ||
        !_route.isCurrent ||
        !_route.popGestureEnabled) {
      return false;
    }
    setState(() {
      _back = backEvent.progress;
      _edge = backEvent.swipeEdge;
    });
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) =>
      setState(() => _back = backEvent.progress);

  @override
  void handleCancelBackGesture() => setState(() => _back = null);

  @override
  void handleCommitBackGesture() {
    if (_route.isCurrent) _route.navigator!.pop();
  }

  @override
  Widget build(BuildContext context) {
    final animation = _route.animation!;
    final back = Curves.easeOut.transform(_back ?? 0);
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
      child: SlideTransition(
        position: animation.drive(
          Tween(
            begin: Offset(0, _back == null ? .04 : 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        // Goes back by itself when the gesture is cancelled.
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: back),
          duration: Duration(milliseconds: _back == null ? 180 : 0),
          builder: (context, back, child) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.translationValues(
              24 * back * (_edge == SwipeEdge.left ? 1 : -1),
              0,
              0,
            )..scaleByDouble(1 - .1 * back, 1 - .1 * back, 1, 1),
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(32 * back),
              clipBehavior: back == 0 ? Clip.none : Clip.antiAlias,
              child: child,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
