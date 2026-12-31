import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/drag_spring.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// The indicator of a [CRefresh].
enum CRefreshVariant {
  /// A circle that fills up while pulling, and turns while loading.
  arc,

  /// The spinner of the theme.
  spinner,

  /// A capsule that says what happens.
  pill,
}

/// What a [CRefresh] is doing.
enum CRefreshPhase {
  /// The list is pulled, but not far enough to refresh.
  pulling,

  /// Letting go refreshes.
  armed,

  /// New content is loading.
  refreshing,

  /// The list goes back to its place.
  settling,
}

/// Builds the indicator of a [CRefresh]. [progress] goes from 0 to 1, where the
/// list is pulled far enough.
typedef CRefreshIndicatorBuilder = Widget Function(
  BuildContext context,
  CRefreshPhase phase,
  double progress,
);

/// The look of a [CRefresh].
@immutable
class CRefreshStyle extends CStyle<CRefreshStyle> {
  /// Creates a partial style.
  const new({
    this.variant,
    this.color,
    this.track,
    this.background,
    this.extent,
    this.indicatorSize,
    this.strokeWidth,
    this.period,
    this.text,
  });

  /// The indicator.
  final CRefreshVariant? variant;

  /// The moving arc.
  final CColor? color;

  /// The circle behind the arc.
  final CColor? track;

  /// The fill of a [CRefreshVariant.pill], or a disc behind the others.
  final CColor? background;

  /// How far to pull, and the space that stays open while loading.
  final double? extent;

  /// The width and height of the arc or spinner.
  final double? indicatorSize;

  /// The width of the arc.
  final double? strokeWidth;

  /// How long one turn takes while loading.
  final Duration? period;

  /// The font of a [CRefreshVariant.pill].
  final TextStyle? text;

  @override
  CRefreshStyle merge(CRefreshStyle closer) => CRefreshStyle(
    variant: closer.variant ?? variant,
    color: closer.color ?? color,
    track: closer.track ?? track,
    background: closer.background ?? background,
    extent: closer.extent ?? extent,
    indicatorSize: closer.indicatorSize ?? indicatorSize,
    strokeWidth: closer.strokeWidth ?? strokeWidth,
    period: closer.period ?? period,
    text: text?.merge(closer.text) ?? closer.text,
  );

  @override
  List<Object?> get props => [
    variant,
    color,
    track,
    background,
    extent,
    indicatorSize,
    strokeWidth,
    period,
    text,
  ];
}

/// Lets a button trigger the same refresh as a pull.
class CRefreshController {
  _CRefreshState? _state;
  final _refreshing = ValueNotifier<bool>(false);

  /// Whether new content is loading, such as for a button that waits.
  ValueListenable<bool> get isRefreshing => _refreshing;

  /// Joins a refresh already in progress. Does nothing while detached.
  Future<void> refresh() => _state?._refresh() ?? Future<void>.value();

  /// Follows the state. Widgets can't be told while others are being built.
  void _sync() {
    void update() => _refreshing.value = _state?._pending != null;
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) => update());
    } else {
      update();
    }
  }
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
    this.enabled = true,
    this.variant,
    this.indicatorBuilder,
    this.edgeOffset = 0,
    this.notificationPredicate = defaultScrollNotificationPredicate,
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

  /// Whether the list can be pulled. The [controller] always works.
  final bool enabled;

  /// The indicator. The theme decides by default, or else it is an arc.
  final CRefreshVariant? variant;

  /// Replaces the indicator. It is in the middle of the space that opens above
  /// the list.
  final CRefreshIndicatorBuilder? indicatorBuilder;

  /// Moves the indicator down, such as below a bar that covers the start of the
  /// list. `CScaffold.onRefresh` does this by itself.
  final double edgeOffset;

  /// Which scroll views can be pulled. Only the closest one by default.
  final ScrollNotificationPredicate notificationPredicate;

  /// The name of the screen reader action.
  final String? semanticLabel;

  /// Changes the look of this indicator only.
  final CRefreshStyle? style;

  @override
  State<CRefresh> createState() => _CRefreshState();
}

class _CRefreshState extends State<CRefresh> with TickerProviderStateMixin {
  /// How much slower than the finger the list moves.
  static const _drag = .55;

  late final _gap = AnimationController.unbounded(vsync: this);
  late final _turn = AnimationController(vsync: this);
  Future<void>? _pending;

  /// Every finger that is down.
  final _velocities = <int, VelocityTracker>{};
  // How far the list itself has bounced away from the edge.
  final _bounce = ValueNotifier<double>(0);
  ScrollBehavior? _outer;
  late ScrollBehavior _behavior;
  double _extent = 56;
  Duration _period = const Duration(milliseconds: 850);
  bool _pulling = false;
  bool _clamped = false;

  @override
  void initState() {
    super.initState();
    _gap.addListener(_rewind);
    _attach();
  }

  void _attach() {
    assert(
      widget.controller?._state == null,
      'Use one controller per CRefresh.',
    );
    widget.controller?._state = this;
  }

  /// The next pull starts with an upright arc.
  void _rewind() {
    if (_gap.value <= 0 && _pending == null) _turn.value = 0;
  }

  @override
  void didUpdateWidget(CRefresh oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?._state = null;
      oldWidget.controller?._sync();
      _attach();
      widget.controller?._sync();
    }
    if (widget.enabled != oldWidget.enabled) {
      _outer = null;
      _release(cancel: true);
    }
  }

  @override
  void dispose() {
    final controller = widget.controller;
    if (controller != null && controller._state == this) {
      controller
        .._state = null
        .._sync();
    }
    _bounce.dispose();
    _gap.dispose();
    _turn.dispose();
    super.dispose();
  }

  Future<void> _refresh([double speed = 0]) {
    final pending = _pending;
    if (pending != null) return pending;
    _pulling = false;
    final result = Completer<void>();
    _pending = result.future;
    widget.controller?._sync();
    _gap.settleDrag(context, _extent, speed);
    if (!stillOf(context)) _turn.repeat(period: _period);
    result.complete(
      Future<void>.sync(widget.onRefresh).whenComplete(() {
        if (!mounted) return;
        _pending = null;
        widget.controller?._sync();
        _turn.stop();
        _gap.settleDrag(context, 0, math.min(0, _gap.velocity));
      }),
    );
    return result.future;
  }

  void _up(PointerEvent event, {bool cancel = false}) {
    final velocity = _velocities.remove(event.pointer);
    // Another finger still holds the list.
    if (_velocities.isNotEmpty) return;
    _release(
      speed: velocity?.getVelocity().pixelsPerSecond.dy ?? 0,
      cancel: cancel,
    );
  }

  void _release({double speed = 0, bool cancel = false}) {
    if (!_pulling) return;
    _pulling = false;
    final slowed = (speed * _drag).clamp(-600.0, 600.0);
    if (!cancel && _gap.value >= _extent) {
      _request(slowed);
    } else {
      // Never further down, away from where it goes.
      _gap.settleDrag(context, 0, math.min(0, slowed));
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
    final rest = _gap.value / _drag + delta;
    _pull(math.max(0, rest * _drag));
    return math.min(0, rest);
  }

  bool _scroll(ScrollNotification event) {
    final metrics = event.metrics;
    if (!widget.enabled ||
        metrics.axis != Axis.vertical ||
        !widget.notificationPredicate(event)) {
      return false;
    }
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
        final travel = wasBouncing ? _gap.value + delta * _drag : bounce;
        _pull(bounce == 0 ? 0 : math.max(bounce, travel));
      }
    }
    if (event is OverscrollNotification &&
        event.dragDetails != null &&
        _pending == null) {
      final amount = down ? -event.overscroll : event.overscroll;
      if (amount > 0) {
        _clamped = true;
        _pull(_gap.value + amount * _drag);
      }
    }
    return false;
  }

  /// Kept between builds: a new one makes the list set itself up again.
  void _updateBehavior() {
    final outer = ScrollConfiguration.of(context);
    if (outer == _outer) return;
    _outer = outer;
    _behavior = !widget.enabled
        ? outer
        : outer.copyWith(
            overscroll: false,
            // There is no other way to pull with a mouse.
            dragDevices: {...outer.dragDevices, PointerDeviceKind.mouse},
            physics: _PullPhysics(
              _consume,
              parent: outer.getScrollPhysics(context),
            ),
          );
  }

  CRefreshPhase get _phase => _pending != null
      ? .refreshing
      : !_pulling
      ? .settling
      : _gap.value >= _extent
      ? .armed
      : .pulling;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CRefreshStyle(
        variant: .arc,
        color: .accent,
        track: .separator,
        extent: 56,
        indicatorSize: 24,
        strokeWidth: 2.5,
        period: const Duration(milliseconds: 850),
        text: theme.text.sm.medium,
      ),
      widget.style,
      const [],
      CRefreshStyle(variant: widget.variant),
    );
    _extent = style.extent!;
    _period = style.period!;
    _updateBehavior();
    return Semantics(
      container: true,
      customSemanticsActions: {
        if (widget.enabled)
          CustomSemanticsAction(
            label: widget.semanticLabel ?? CLabels.of(context).refresh,
          ): _request,
      },
      child: Listener(
        onPointerDown: (event) =>
            _velocities[event.pointer] = VelocityTracker.withKind(event.kind)
              ..addPosition(event.timeStamp, event.position),
        onPointerMove: (event) => _velocities[event.pointer]?.addPosition(
          event.timeStamp,
          event.position,
        ),
        onPointerUp: _up,
        onPointerCancel: (event) => _up(event, cancel: true),
        onPointerPanZoomStart: (event) =>
            _velocities[event.pointer] = VelocityTracker.withKind(event.kind)
              ..addPosition(event.timeStamp, event.position),
        onPointerPanZoomUpdate: (event) => _velocities[event.pointer]
            ?.addPosition(event.timeStamp, event.position + event.pan),
        onPointerPanZoomEnd: _up,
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
                return Stack(
                  fit: StackFit.passthrough,
                  children: [
                    Transform.translate(
                      offset: Offset(0, gap - _bounce.value),
                      child: child,
                    ),
                    if (gap > 0)
                      Positioned(
                        top: widget.edgeOffset,
                        left: 0,
                        right: 0,
                        height: gap,
                        child: IgnorePointer(
                          // Keeps its size while there is no room for it yet.
                          child: OverflowBox(
                            minHeight: 0,
                            maxHeight: math.max(gap, _extent),
                            child: Center(
                              child: _indicator(
                                context,
                                style,
                                (gap / _extent).clamp(0.0, 1.0),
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

  Widget _indicator(
    BuildContext context,
    CRefreshStyle style,
    double progress,
  ) {
    final labels = CLabels.of(context);
    final phase = _phase;
    final refreshing = phase == .refreshing;
    final Widget child;
    if (widget.indicatorBuilder case final builder?) {
      child = builder(context, phase, progress);
    } else {
      final size = style.indicatorSize!;
      final spinner = style.variant == .spinner;
      final pill = style.variant == .pill;
      final mark = spinner
          ? TickerMode(
              enabled: refreshing,
              child: CSpinner(
                color: style.color,
                style: CSpinnerStyle(
                  size: size,
                  strokeWidth: style.strokeWidth,
                  duration: style.period,
                ),
              ),
            )
          : RotationTransition(
              turns: _turn,
              child: CustomPaint(
                size: Size.square(pill ? size * .7 : size),
                painter: _Arc(
                  progress,
                  width: pill ? style.strokeWidth! * .8 : style.strokeWidth!,
                  color: style.color!.or(.accent).of(context),
                  track: style.track!.or(.neutral).of(context),
                ),
              ),
            );
      final background = style.background;
      child = Opacity(
        // Mostly there before it is far enough.
        opacity: (progress * 1.5).clamp(0, 1),
        child: pill
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: CSurface(
                    style: CPartStyle(
                      background: background ?? .surface,
                      foreground: .foreground,
                      shadow: .surface,
                      radius: .full,
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        10,
                        8,
                        14,
                        8,
                      ),
                      text: style.text,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        mark,
                        Text(switch (phase) {
                          .pulling || .settling => labels.pullToRefresh,
                          .armed => labels.releaseToRefresh,
                          .refreshing => labels.refreshing,
                        }),
                      ],
                    ),
                  ),
                ),
              )
            : background == null
            ? mark
            : CSurface(
                style: CPartStyle(
                  background: background,
                  shadow: .surface,
                  radius: .full,
                  padding: const EdgeInsets.all(6),
                ),
                child: mark,
              ),
      );
    }
    return Semantics(
      container: true,
      liveRegion: true,
      label: refreshing ? labels.refreshing : null,
      excludeSemantics: widget.indicatorBuilder == null,
      child: child,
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
        // Offsets of a reversed list count the other way around.
        position.axisDirection == AxisDirection.down
            ? consume(offset)
            : -consume(-offset),
      );
}

class _Arc extends CustomPainter {
  const new(
    this.progress, {
    required this.width,
    required this.color,
    required this.track,
  });

  final double progress;
  final double width;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas
      ..drawOval(rect, paint)
      ..drawArc(
        rect,
        -math.pi / 2,
        math.pi * 1.7 * progress,
        false,
        paint..color = color,
      );
  }

  @override
  bool shouldRepaint(_Arc oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.width != width ||
      oldDelegate.color != color ||
      oldDelegate.track != track;
}
