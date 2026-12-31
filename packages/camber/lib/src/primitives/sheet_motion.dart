// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/foundation/motion.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Where a sheet is, and everything that moves it.
///
/// Positions are the visible height of the sheet, in pixels: 0 when it is off
/// screen. Velocities are positive while it grows.
class SheetMotion extends ChangeNotifier {
  new({
    required TickerProvider vsync,
    required this.detent,
    required this.dismissible,
    required this.draggable,
    required this.still,
    required this.spring,
    required this.onDetentChanged,
    required this.onDismiss,
  }) : _driver = AnimationController.unbounded(vsync: vsync) {
    _driver.addListener(() => _moveTo(_driver.value));
  }

  /// Slower than this counts as letting go, not as a flick.
  static const _flick = 400.0;

  final bool dismissible;
  final bool draggable;

  /// Whether the device asks for reduced motion.
  final bool still;

  /// How it moves, already resolved.
  final CSpring spring;

  final ValueChanged<int>? onDetentChanged;

  /// Closes the sheet, or returns false if it has to stay open.
  final bool Function(double velocity) onDismiss;

  final AnimationController _driver;

  /// The detent the sheet rests at, or is heading to.
  int detent;

  /// The visible height.
  double extent = 0;

  /// The height at each detent, smallest first. Empty until the first layout.
  List<double> extents = const [];

  /// The part of the content that a peeking sheet leaves out. Set in layout.
  double bodyHeight = 0;

  bool _dragging = false;
  bool _closing = false;
  bool _disposed = false;

  /// Where the finger wants the sheet, before any resistance.
  double _wanted = 0;

  /// Active layout height bounds while morphing between content heights.
  double? _resizeMin;
  double? _resizeMax;
  int _settleGeneration = 0;

  /// Whether the sheet is currently animating a content-driven height change.
  bool get isResizing => _resizeMin != null;

  /// The height to lay the sheet out at, anchored to the bottom while resizing
  /// between detents or content heights and kept intact while sliding off
  /// screen or over-dragging.
  double get layoutExtent {
    if (extents.isEmpty) return 0;
    final low = _resizeMin ?? extents.first;
    final high = _resizeMax ?? extents.last;
    return extent.clamp(low, high);
  }

  /// How open the sheet is: 1 at the smallest detent and above.
  double get progress {
    if (extents.isEmpty) return 0;
    final base = _resizeMin ?? extents.first;
    // Content without a height yet.
    if (base <= 0) return _closing ? 0 : 1;
    return (extent / base).clamp(0, 1);
  }

  /// The detent as a continuous value, -1 when off screen.
  double get position {
    if (extents.isEmpty || extent <= 0) return -1;
    var below = 0.0;
    for (final (index, height) in extents.indexed) {
      if (extent < height) {
        return index - 1 + (extent - below) / (height - below);
      }
      below = height;
    }
    return extents.length - 1;
  }

  /// How far the sheet can still grow.
  double get room =>
      extents.isEmpty ? 0 : extents.last - (_dragging ? _wanted : extent);

  @override
  void dispose() {
    _disposed = true;
    _driver.dispose();
    super.dispose();
  }

  void _moveTo(double value) {
    extent = math.max(0, value);
    notifyListeners();
  }

  void _clearResize() {
    _resizeMin = null;
    _resizeMax = null;
  }

  /// Takes new detent heights from layout.
  ///
  /// With [jump], a resting sheet moves along in this very frame. That keeps it
  /// glued to the keyboard. Otherwise it springs to its new height.
  void applyExtents(List<double> next, {required bool jump}) {
    if (_closing || listEquals(next, extents)) return;
    final opened = extents.isNotEmpty;
    final currentLayout = opened ? layoutExtent : 0.0;
    extents = next;
    if (_dragging) {
      _clearResize();
      return;
    }
    // Listeners can't be told during layout.
    if (opened && jump && !_driver.isAnimating) {
      _clearResize();
      extent = next[detent];
      _afterLayout(notifyListeners);
    } else if (opened && !still) {
      _resizeMin = math.min(currentLayout, next.first);
      _resizeMax = math.max(currentLayout, next.last);
      _afterLayout(
        () => settle(detent, velocity: _driver.velocity, resize: true),
      );
    } else {
      _clearResize();
      _afterLayout(() => settle(detent, velocity: _driver.velocity));
    }
  }

  void _afterLayout(VoidCallback action) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed && !_closing && !_dragging) action();
      });

  /// Springs to a detent.
  void settle(int index, {double velocity = 0, bool resize = false}) {
    if (_closing) return;
    _dragging = false;
    if (!resize) _clearResize();
    if (index != detent) {
      detent = index;
      onDetentChanged?.call(index);
    }
    if (extents.isEmpty) return;
    if (still) {
      _clearResize();
      _driver.stop();
      _moveTo(extents[index]);
      return;
    }
    final generation = ++_settleGeneration;
    // Keep content-driven height morphs critically damped so bottom-pinned
    // actions never dip below the screen edge under bouncy motion presets.
    final movement = resize && spring.bounce != 0
        ? CSpring(ms: spring.ms)
        : spring;
    unawaited(
      _driver
          .animateWith(
            movement.simulate(
              extent,
              extents[index],
              velocity: velocity,
              // Skip the slow final fraction of a pixel.
              tolerance: const Tolerance(distance: .1, velocity: 2),
            ),
          )
          .whenComplete(() {
            if (_settleGeneration == generation && _resizeMin != null) {
              _clearResize();
              if (!_disposed) notifyListeners();
            }
          }),
    );
  }

  /// Moves with the finger. Past its limits, the sheet resists.
  void dragBy(double delta) {
    if (_closing || extents.isEmpty) return;
    if (!_dragging) {
      _dragging = true;
      _settleGeneration++;
      _clearResize();
      _driver.stop();
      _wanted = extent;
    }
    _wanted += delta;
    final lowest = dismissible ? 0.0 : extents.first;
    _moveTo(
      _wanted > extents.last
          ? extents.last + _resist(_wanted - extents.last)
          : _wanted < lowest
          ? lowest - _resist(lowest - _wanted)
          : _wanted,
    );
  }

  static double _resist(double distance) =>
      80 * (1 - 1 / (distance * .4 / 80 + 1));

  /// Lets go: moves on to the detent the finger was aiming for, or closes.
  void endDrag(double velocity) {
    if (!_dragging) return;
    // Where the sheet would coast to if nothing held it.
    final aim = extent + velocity * .2;
    final flick = velocity.abs() > _flick;
    // From -1, which closes the sheet.
    var best = detent;
    var distance = double.infinity;
    for (var index = dismissible ? -1 : 0; index < extents.length; index++) {
      final height = index < 0 ? 0.0 : extents[index];
      // A flick always moves on, however small it was.
      if (flick && (height - extent) * velocity < 0) continue;
      if ((height - aim).abs() < distance) {
        distance = (height - aim).abs();
        best = index;
      }
    }
    // Flicked further past the last detent it can move to.
    if (distance.isInfinite) best = velocity > 0 ? extents.length - 1 : 0;
    _dragging = false;
    if (best >= 0) return settle(best, velocity: velocity);
    if (!onDismiss(velocity)) settle(0, velocity: velocity);
  }

  /// Moves off screen. The returned simulation ends when the sheet is gone.
  Simulation close(double velocity) {
    final exit = _ExitSimulation(
      spring,
      extent,
      velocity == 0 ? _driver.velocity : velocity,
    );
    _dragging = false;
    _closing = true;
    _settleGeneration++;
    _clearResize();
    _driver.animateWith(exit);
    return exit;
  }
}

/// A spring that ends at 0 without slowing down first, since nobody sees the
/// sheet come to rest below the screen.
class _ExitSimulation extends Simulation {
  new(CSpring spring, double from, double velocity)
    : _spring = spring.simulate(from, -from * .15 - 20, velocity: velocity);

  final Simulation _spring;

  @override
  double dx(double time) => _spring.dx(time);

  @override
  double x(double time) => math.max(0, _spring.x(time));

  @override
  bool isDone(double time) => _spring.x(time) <= 0;
}

/// Lets one drag move the sheet and scroll the list in it, without lifting the
/// finger: up grows the sheet first, down scrolls back to the top first.
class SheetScrollController extends ScrollController {
  new(this.motion);

  final SheetMotion motion;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SheetScrollPosition(
    motion: motion,
    // Keeps the drag alive if everything fits once the sheet has grown.
    physics: physics.applyTo(const AlwaysScrollableScrollPhysics()),
    context: context,
    oldPosition: oldPosition,
  );
}

class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  new({
    required this.motion,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  final SheetMotion motion;

  /// Whether the current drag has moved the sheet.
  bool _movesSheet = false;

  /// Two fingers on a trackpad only ever scroll, as on any desktop.
  bool _trackpad = false;

  @override
  void absorb(ScrollPosition other) {
    super.absorb(other);
    if (other is! _SheetScrollPosition) return;
    _movesSheet = other._movesSheet;
    _trackpad = other._trackpad;
    other._movesSheet = false;
  }

  @override
  void dispose() {
    if (_movesSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) => motion.endDrag(0));
    }
    super.dispose();
  }

  @override
  Drag drag(DragStartDetails details, VoidCallback dragCancelCallback) {
    _trackpad = details.kind == PointerDeviceKind.trackpad;
    return super.drag(details, dragCancelCallback);
  }

  void _moveSheet(double delta) {
    _movesSheet = true;
    motion.dragBy(delta);
  }

  @override
  void applyUserOffset(double delta) {
    if (_trackpad || !motion.draggable) return super.applyUserOffset(delta);
    var scroll = delta;
    if (delta > 0) {
      scroll = (pixels - minScrollExtent).clamp(0, delta);
      if (scroll < delta) _moveSheet(scroll - delta);
    } else if (pixels <= minScrollExtent) {
      final sheet = maxScrollExtent <= minScrollExtent
          ? -delta
          : motion.room.clamp(0, -delta).toDouble();
      if (sheet > 0) _moveSheet(sheet);
      scroll = delta + sheet;
    }
    if (scroll != 0) super.applyUserOffset(scroll);
  }

  @override
  void goBallistic(double velocity) {
    if (!_movesSheet) return super.goBallistic(velocity);
    _movesSheet = false;
    // Scrolling took over again before the finger was lifted.
    final scrolling = pixels > minScrollExtent;
    motion.endDrag(scrolling ? 0 : velocity);
    super.goBallistic(scrolling ? velocity : 0);
  }
}

/// Drags the sheet by anything in it that doesn't scroll.
class SheetDragRecognizer extends VerticalDragGestureRecognizer {
  new()
    : super(
        supportedDevices: PointerDeviceKind.values.toSet()
          ..remove(PointerDeviceKind.trackpad),
      );

  /// A mouse has almost no slop by default, which would take every text
  /// selection away from the fields in the sheet.
  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) => pointerDeviceKind == PointerDeviceKind.mouse
      ? globalDistanceMoved.abs() > 8
      : super.hasSufficientGlobalDistanceToAccept(
          pointerDeviceKind,
          deviceTouchSlop,
        );
}
