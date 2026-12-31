import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/transition.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shows and hides [child] with a transition.
///
/// ```dart
/// CReveal(
///   visible: hasChanges,
///   transition: CTransition.reveal,
///   child: CButton('Save', onPressed: save),
/// )
/// ```
///
/// While hidden, the child takes no space, can't be tapped and is invisible to
/// screen readers. The things around it move to make room.
class CReveal extends StatefulWidget {
  /// Creates a reveal.
  const new({
    required this.visible,
    required this.child,
    this.transition = CTransition.fade,
    this.exit,
    this.axis = Axis.vertical,
    this.alignment,
    this.keepSpace = false,
    this.animateOnMount = false,
    this.delay = Duration.zero,
    super.key,
  });

  /// Whether the child is there.
  final bool visible;

  /// Animate an initially visible child on its first appearance.
  final bool animateOnMount;

  /// Wait before showing the child. Hiding is always immediate.
  final Duration delay;

  /// How it arrives, and how it leaves unless [exit] is set.
  final CTransition transition;

  /// How it leaves. Defaults to a crisp, non-bouncing reverse of [transition].
  final CTransition? exit;

  /// Which dimension opens and closes when [keepSpace] is false.
  final Axis axis;

  /// Where the child sits inside the space as it opens and closes.
  ///
  /// Defaults to [AlignmentDirectional.topCenter] vertically, and
  /// [AlignmentDirectional.centerStart] horizontally.
  final AlignmentGeometry? alignment;

  /// Whether the child leaves a gap behind instead of closing it.
  final bool keepSpace;

  /// What to show. While it leaves, a null child keeps showing the last one.
  final Widget? child;

  @override
  State<CReveal> createState() => _CRevealState();
}

class _CRevealState extends State<CReveal> with TickerProviderStateMixin {
  late final double _initial = widget.visible && !widget.animateOnMount ? 1 : 0;
  late final _visual = AnimationController.unbounded(
    vsync: this,
    value: _initial,
  );
  late final _room = AnimationController.unbounded(
    vsync: this,
    value: _initial,
  );
  late Widget? _child = widget.child;

  Timer? _timer;
  bool _first = true;
  bool _leaving = false;

  CTransition get _active =>
      _leaving ? (widget.exit ?? widget.transition) : widget.transition;

  bool get _animating =>
      _visual.isAnimating || (!widget.keepSpace && _room.isAnimating);

  bool get _still =>
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
      _active.spring.resolve(motionOf(context)).ms == 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_first) {
      _first = false;
      if (widget.visible && widget.animateOnMount) _show();
    } else if (_timer != null && _still) {
      _timer?.cancel();
      _timer = null;
      _visual.value = 1;
      _room.value = 1;
    }
  }

  void _show() {
    _leaving = false;
    if (_visual.value == 0 &&
        _room.value == 0 &&
        !_animating &&
        widget.delay > Duration.zero &&
        !_still) {
      _timer = Timer(widget.delay, () {
        setState(() => _timer = null);
        _move();
      });
    } else {
      _move();
    }
  }

  @override
  void didUpdateWidget(CReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    _child = widget.child ?? _child;
    if (oldWidget.keepSpace != widget.keepSpace && widget.keepSpace) {
      _room.value = widget.visible ? 1 : 0;
    }
    if (oldWidget.visible == widget.visible &&
        (_timer == null || oldWidget.delay == widget.delay)) {
      return;
    }
    _timer?.cancel();
    _timer = null;
    if (widget.visible) {
      _show();
    } else if (_visual.value != 0 || _room.value != 0 || _animating) {
      _move();
    }
  }

  void _move() {
    final show = widget.visible;
    _leaving = !show;
    final motion = motionOf(context);
    final target = show ? 1.0 : 0.0;
    final base = _active.spring.resolve(motion);
    final disabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    if (disabled || base.ms == 0) {
      _visual.value = target;
      _room.value = target;
      if (!show && mounted) setState(() {});
      return;
    }

    // Keep the theme's full spring (including bounce) for the arriving visual,
    // while keeping room changes critically damped so surrounding siblings
    // glide smoothly without jitter. On exit, fade/transform out crisply
    // ahead of the room closing and never bounce back into view.
    final CSpring visualSpring;
    final CSpring roomSpring;
    if (show) {
      visualSpring = base;
      roomSpring = base.bounce != 0
          ? CSpring(ms: math.max(1, (base.ms * .85).round()))
          : base;
    } else {
      final customExit = widget.exit != null;
      visualSpring = customExit && base.bounce == 0
          ? base
          : CSpring(
              ms: math.max(1, (base.ms * (customExit ? 1.0 : .68)).round()),
            );
      roomSpring = CSpring(
        ms: math.max(1, (base.ms * (customExit ? 1.0 : .82)).round()),
      );
    }

    void settle() {
      if (mounted && !widget.visible && !_animating) setState(() {});
    }

    _visual.springTo(context, target, spring: visualSpring, then: settle);
    if (widget.keepSpace) {
      _room.value = target;
    } else {
      _room.springTo(context, target, spring: roomSpring, then: settle);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _visual.dispose();
    _room.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = _child;
    final gone = _timer != null || !widget.visible && !_animating;
    if (child == null || gone && !widget.keepSpace) {
      return const SizedBox.shrink();
    }
    final drawn = IgnorePointer(
      ignoring: gone || !widget.visible,
      child: ExcludeFocus(
        excluding: gone || !widget.visible,
        child: ExcludeSemantics(
          excluding: gone || !widget.visible,
          child: Visibility.maintain(
            visible: !gone,
            child: _active.build(context, _visual, child),
          ),
        ),
      ),
    );
    if (widget.keepSpace) return drawn;
    final alignment =
        (widget.alignment ??
                (widget.axis == Axis.vertical
                    ? AlignmentDirectional.topCenter
                    : AlignmentDirectional.centerStart))
            .resolve(Directionality.maybeOf(context));
    return AnimatedBuilder(
      animation: _room,
      builder: (context, child) {
        final factor = _room.value.clamp(0.0, 1.0);
        return _Room(
          factor: factor,
          axis: widget.axis,
          alignment: alignment,
          clip: factor < 1,
          child: child,
        );
      },
      child: drawn,
    );
  }
}

/// Takes a fraction of its child's extent along [axis].
///
/// Clips along the collapsing axis while animating so adjacent siblings never
/// overlap, with cross-axis bleed so shadows stay intact. Stops clipping once
/// fully open.
class _Room extends SingleChildRenderObjectWidget {
  const new({
    required this.factor,
    required this.axis,
    required this.alignment,
    required this.clip,
    super.child,
  });

  final double factor;
  final Axis axis;
  final Alignment alignment;
  final bool clip;

  @override
  _RenderRoom createRenderObject(BuildContext context) =>
      _RenderRoom(factor, axis, alignment, clip: clip);

  @override
  void updateRenderObject(BuildContext context, _RenderRoom renderObject) =>
      renderObject.update(factor, axis, alignment, clip: clip);
}

class _RenderRoom extends RenderShiftedBox {
  new(this._factor, this._axis, this._alignment, {required this.clip})
    : super(null);

  static const _bleed = 64.0;
  static const _hairline = 4.0;

  double _factor;
  Axis _axis;
  Alignment _alignment;
  bool clip;
  final _clipLayer = LayerHandle<ClipRectLayer>();

  void update(
    double factor,
    Axis axis,
    Alignment alignment, {
    required bool clip,
  }) {
    final layoutChanged =
        _factor != factor || _axis != axis || _alignment != alignment;
    final clipChanged = this.clip != clip;
    if (!layoutChanged && !clipChanged) return;
    _factor = factor;
    _axis = axis;
    _alignment = alignment;
    this.clip = clip;
    if (layoutChanged) markNeedsLayout();
    if (clipChanged || layoutChanged) markNeedsPaint();
  }

  Size _part(Size child) => _axis == Axis.vertical
      ? Size(child.width, child.height * _factor)
      : Size(child.width * _factor, child.height);

  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      _axis == Axis.vertical
      ? constraints.copyWith(minHeight: 0)
      : constraints.copyWith(minWidth: 0);

  @override
  double computeMinIntrinsicWidth(double height) => _axis == Axis.horizontal
      ? super.computeMinIntrinsicWidth(height) * _factor
      : super.computeMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) => _axis == Axis.horizontal
      ? super.computeMaxIntrinsicWidth(height) * _factor
      : super.computeMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => _axis == Axis.vertical
      ? super.computeMinIntrinsicHeight(width) * _factor
      : super.computeMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _axis == Axis.vertical
      ? super.computeMaxIntrinsicHeight(width) * _factor
      : super.computeMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      _part(child.getDryLayout(_childConstraints(constraints))),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    size = constraints.constrain(_part(child.size));
    (child.parentData! as BoxParentData).offset = _alignment.alongOffset(
      Offset(size.width - child.size.width, size.height - child.size.height),
    );
  }

  Rect get _clipRect {
    if (_axis == Axis.vertical) {
      final top = _alignment.y < 0 ? -_hairline * _factor : 0.0;
      final bottom = _alignment.y > 0
          ? size.height + _hairline * _factor
          : size.height;
      return Rect.fromLTRB(-_bleed, top, size.width + _bleed, bottom);
    }
    final left = _alignment.x < 0 ? -_hairline * _factor : 0.0;
    final right = _alignment.x > 0
        ? size.width + _hairline * _factor
        : size.width;
    return Rect.fromLTRB(left, -_bleed, right, size.height + _bleed);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (!clip) {
      _clipLayer.layer = null;
      super.paint(context, offset);
      return;
    }
    _clipLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      _clipRect,
      super.paint,
      oldLayer: _clipLayer.layer,
    );
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      clip ? _clipRect : null;

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }
}
