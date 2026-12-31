import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/primitives/drag_spring.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CRefresh].
@immutable
class CRefreshStyle extends CStyle<CRefreshStyle> {
  /// Creates a partial style.
  const new({this.color, this.track});

  /// The moving arc.
  final CColor? color;

  /// The circle behind the arc.
  final CColor? track;

  @override
  CRefreshStyle merge(CRefreshStyle closer) =>
      CRefreshStyle(color: closer.color ?? color, track: closer.track ?? track);

  @override
  List<Object?> get props => [color, track];
}

/// Lets a button trigger the same refresh as a pull.
class CRefreshController {
  _CRefreshState? _state;

  /// Joins a refresh already in progress. Does nothing while detached.
  Future<void> refresh() => _state?._refresh() ?? Future<void>.value();
}

/// Pull down at the top of a vertical scroll view to reload its contents.
///
/// ```dart
/// CRefresh(controller: inbox, onRefresh: loadMail, child: messages)
/// ```
/// Wire a button to [CRefreshController.refresh] for mouse and keyboard users.
class CRefresh extends StatefulWidget {
  /// Creates a pull-to-refresh control.
  const new({
    required this.onRefresh,
    required this.child,
    this.controller,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The scroll view, which may have less than a screen of content.
  final Widget child;

  /// Holds the indicator open until this completes.
  final Future<void> Function() onRefresh;

  /// An optional way to start a refresh without pulling.
  final CRefreshController? controller;

  /// The name of the screen reader action.
  final String? semanticLabel;

  /// Changes the look of this indicator only.
  final CRefreshStyle? style;

  @override
  State<CRefresh> createState() => _CRefreshState();
}

class _CRefreshState extends State<CRefresh> with TickerProviderStateMixin {
  static const _extent = 56.0;
  late final _gap = AnimationController.unbounded(vsync: this);
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  Future<void>? _pending;
  VelocityTracker? _velocity;
  // How far the list itself has bounced away from the edge.
  final _bounce = ValueNotifier<double>(0);
  ScrollBehavior? _outer;
  late ScrollBehavior _behavior;
  bool _pulling = false;
  bool _clamped = false;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    assert(
      widget.controller?._state == null,
      'Use one controller per CRefresh.',
    );
    widget.controller?._state = this;
  }

  @override
  void didUpdateWidget(CRefresh oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?._state = null;
      _attach();
    }
  }

  @override
  void dispose() {
    widget.controller?._state = null;
    _bounce.dispose();
    _gap.dispose();
    _turn.dispose();
    super.dispose();
  }

  Future<void> _refresh([double speed = 0]) {
    final pending = _pending;
    if (pending != null) return pending;
    _pulling = false;
    _gap.settleDrag(context, _extent, speed);
    if (!MediaQuery.disableAnimationsOf(context)) _turn.repeat();
    final result = Completer<void>();
    _pending = result.future;
    result.complete(
      Future<void>.sync(widget.onRefresh).whenComplete(() {
        if (!mounted) return;
        _pending = null;
        _turn.stop();
        _gap.settleDrag(context, 0, _gap.velocity);
      }),
    );
    return result.future;
  }

  void _release({bool cancel = false}) {
    if (!_pulling) return;
    _pulling = false;
    final speed = ((_velocity?.getVelocity().pixelsPerSecond.dy ?? 0) * .5)
        .clamp(-600.0, 600.0);
    if (!cancel && _gap.value >= _extent) {
      _request(speed);
    } else {
      _gap.settleDrag(context, 0, speed);
    }
  }

  void _request([double speed = 0]) {
    unawaited(
      _refresh(speed).catchError((Object error, StackTrace stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            context: ErrorDescription('while refreshing a scroll view'),
          ),
        );
      }),
    );
  }

  void _pull(double gap) {
    if (_gap.value < _extent && gap >= _extent) {
      CTheme.of(context).haptics.play(CHaptic.selection);
    }
    _pulling = gap > 0;
    _gap.value = gap;
  }

  // A clamped list would start scrolling immediately when the finger
  // reverses. Spend that movement closing the gap first.
  double _consume(double delta) {
    if (!_pulling || !_clamped || delta >= 0) return delta;
    final rest = _gap.value / .55 + delta;
    _pull(math.max(0, rest * .55));
    return math.min(0, rest);
  }

  bool _scroll(ScrollNotification event) {
    final metrics = event.metrics;
    if (event.depth != 0 || metrics.axis != Axis.vertical) return false;
    final down = metrics.axisDirection == AxisDirection.down;
    final bounce = math.max<double>(
      0,
      down
          ? metrics.minScrollExtent - metrics.pixels
          : metrics.pixels - metrics.maxScrollExtent,
    );
    if (event is ScrollUpdateNotification) {
      final wasBouncing = _bounce.value > 0;
      _bounce.value = bounce;
      if (_pending == null &&
          event.dragDetails != null &&
          (bounce > 0 || _pulling)) {
        _clamped = false;
        // Fast desktop bouncing physics can move only a quarter of the
        // finger distance. Add just the travel missing from the native bounce.
        final delta = event.dragDetails!.delta.dy;
        final travel = wasBouncing ? _gap.value + delta * .55 : bounce;
        _pull(bounce == 0 ? 0 : math.max(bounce, travel));
      }
    }
    if (event is OverscrollNotification &&
        event.dragDetails != null &&
        _pending == null) {
      final amount = down ? -event.overscroll : event.overscroll;
      if (amount > 0) {
        _clamped = true;
        _pull(_gap.value + amount * .55);
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      const CRefreshStyle(color: .accent, track: .separator),
      widget.style,
    );
    final outer = ScrollConfiguration.of(context);
    if (outer != _outer) {
      // Kept between builds: a new one makes the list set itself up again.
      _outer = outer;
      _behavior = outer.copyWith(
        overscroll: false,
        physics: _PullPhysics(
          _consume,
          parent: outer.getScrollPhysics(context),
        ),
      );
    }
    return Semantics(
      container: true,
      customSemanticsActions: {
        CustomSemanticsAction(
          label: widget.semanticLabel ?? CLabels.of(context).refresh,
        ): _request,
      },
      child: Listener(
        onPointerDown: (event) =>
            _velocity = VelocityTracker.withKind(event.kind)
              ..addPosition(event.timeStamp, event.position),
        onPointerMove: (event) =>
            _velocity?.addPosition(event.timeStamp, event.position),
        onPointerUp: (event) {
          _velocity?.addPosition(event.timeStamp, event.position);
          _release();
        },
        onPointerPanZoomEnd: (_) => _release(),
        onPointerCancel: (_) => _release(cancel: true),
        child: NotificationListener<ScrollNotification>(
          onNotification: _scroll,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: Listenable.merge([_gap, _bounce]),
              child: ScrollConfiguration(
                behavior: _behavior,
                child: widget.child,
              ),
              builder: (context, child) {
                final gap = math.max(_bounce.value, _gap.value);
                final progress = (gap / _extent).clamp(0.0, 1.0);
                return Stack(
                  fit: StackFit.passthrough,
                  children: [
                    Transform.translate(
                      offset: Offset(0, gap - _bounce.value),
                      child: child,
                    ),
                    if (gap > 0)
                      Positioned(
                        // Below the bar of the page, not behind it.
                        top: MediaQuery.paddingOf(context).top,
                        left: 0,
                        right: 0,
                        height: gap,
                        child: IgnorePointer(
                          child: Center(
                            child: RotationTransition(
                              turns: _turn,
                              child: CustomPaint(
                                size: const Size.square(24),
                                painter: _Arc(
                                  progress,
                                  color: style.color!.of(context),
                                  track: style.track!.of(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PullPhysics extends AlwaysScrollableScrollPhysics {
  const new(this.consume, {super.parent});

  final double Function(double) consume;

  @override
  _PullPhysics applyTo(ScrollPhysics? ancestor) =>
      _PullPhysics(consume, parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      super.applyPhysicsToUserOffset(
        position,
        position.axisDirection == AxisDirection.down ? consume(offset) : offset,
      );
}

class _Arc extends CustomPainter {
  const new(this.progress, {required this.color, required this.track});

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2);
    const start = -math.pi / 2;
    final sweep = math.pi * 1.7 * progress;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas
      ..drawOval(rect, paint)
      ..drawArc(rect, start, sweep, false, paint..color = color)
      ..drawCircle(
        rect.center + Offset.fromDirection(start + sweep, rect.width / 2),
        1.25 + progress,
        paint..style = PaintingStyle.fill,
      );
  }

  @override
  bool shouldRepaint(_Arc oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.track != track;
}
