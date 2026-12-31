// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Where one toast is, and where it is going.
class ToastMotion {
  new({required TickerProvider vsync, required this.maxWidth})
    : _presence = AnimationController.unbounded(vsync: vsync),
      _depth = AnimationController.unbounded(vsync: vsync),
      _drag = AnimationController.unbounded(vsync: vsync);

  final double maxWidth;
  final AnimationController _presence;
  final AnimationController _depth;
  final AnimationController _drag;
  double _pulled = 0;

  late final Listenable listenable = Listenable.merge([
    _presence,
    _depth,
    _drag,
  ]);

  /// From 0 when off screen to 1.
  double get presence => _presence.value;

  /// How many toasts are in front of it.
  double get depth => math.max(0, _depth.value);

  /// The distance it is dragged, in pixels. Positive is towards the edge.
  double get drag => _drag.value;

  void show(BuildContext context) =>
      _presence.springTo(context, 1, spring: CSpring.move);

  void hide(BuildContext context, double velocity, VoidCallback then) {
    if (velocity > 0) {
      _drag.animateWith(FrictionSimulation(.2, _drag.value, velocity));
    }
    _presence.springTo(context, 0, then: then);
  }

  void moveTo(BuildContext context, int depth) {
    // A new toast is in front from the start.
    if (_presence.value == 0) {
      _depth.value = depth.toDouble();
    } else {
      _depth.springTo(context, depth.toDouble(), spring: CSpring.move);
    }
  }

  void dragBy(double delta) {
    _pulled += delta;
    // Hardly moves away from the edge.
    _drag.value = _pulled > 0 ? _pulled : -20 * (1 - math.exp(_pulled / 120));
  }

  void dragBack(BuildContext context) {
    _pulled = 0;
    _drag.springTo(context, 0);
  }

  bool shouldClose(double velocity) =>
      _drag.value > 0 && (velocity > 500 || _drag.value > 40 && velocity > -50);

  void dispose() {
    _presence.dispose();
    _depth.dispose();
    _drag.dispose();
  }
}

void expandToasts(
  BuildContext context,
  AnimationController expanded,
  double target,
) => expanded.springTo(context, target, spring: CSpring.move);

/// Lays out toasts behind each other, or next to each other when expanded.
class ToastStack extends StatelessWidget {
  const new({
    required this.expanded,
    required this.motions,
    required this.top,
    required this.align,
    required this.insets,
    required this.children,
    super.key,
  });

  final AnimationController expanded;

  /// One for each of the [children], from the oldest to the newest.
  final List<ToastMotion> motions;
  final bool top;

  /// From -1 at the left to 1 at the right.
  final double align;
  final EdgeInsets insets;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final all = Listenable.merge([
      expanded,
      for (final motion in motions) motion.listenable,
    ]);
    return _ToastLayout(
      expanded: expanded,
      motions: motions,
      listenable: all,
      top: top,
      align: align,
      insets: insets,
      children: [
        for (final (index, child) in children.indexed)
          _ToastItem(
            key: child.key,
            motion: motions[index],
            motions: motions,
            expanded: expanded,
            listenable: all,
            child: child,
          ),
      ],
    );
  }
}

class _ToastItem extends StatelessWidget {
  const new({
    required this.motion,
    required this.motions,
    required this.expanded,
    required this.listenable,
    required this.child,
    super.key,
  });

  final ToastMotion motion;
  final List<ToastMotion> motions;
  final AnimationController expanded;
  final Listenable listenable;
  final Widget child;

  double _opacity() {
    final spread = expanded.value.clamp(0.0, 1.0);
    // Three when stacked, twice as many when expanded.
    final visible = (3 + 3 * spread - motion.depth).clamp(0.0, 1.0);
    return visible * (motion.presence * 3).clamp(0.0, 1.0);
  }

  double _contentOpacity() {
    // The next toast becomes readable while the one in front is dragged off.
    var pulled = 0.0;
    if (motion.depth <= 1) {
      for (final other in motions) {
        if (other != motion && other.depth < .5) {
          pulled = math.max(pulled, other.drag / 60);
        }
      }
    }
    return math
        .max(math.max(1 - motion.depth, expanded.value), pulled)
        .clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) => _ContentOpacity(
    listenable: listenable,
    opacity: _contentOpacity,
    child: ListenableBuilder(
      listenable: listenable,
      builder: (context, child) => Opacity(opacity: _opacity(), child: child),
      child: child,
    ),
  );
}

class _ContentOpacity extends InheritedWidget {
  const new({
    required this.listenable,
    required this.opacity,
    required super.child,
  });

  final Listenable listenable;
  final double Function() opacity;

  @override
  bool updateShouldNotify(_ContentOpacity oldWidget) =>
      listenable != oldWidget.listenable;
}

/// Hides what is in a toast while it is behind another one.
class ToastContent extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_ContentOpacity>();
    if (scope == null) return child;
    return ListenableBuilder(
      listenable: scope.listenable,
      builder: (context, child) =>
          Opacity(opacity: scope.opacity(), child: child),
      child: child,
    );
  }
}

class _ToastLayout extends MultiChildRenderObjectWidget {
  const new({
    required this.expanded,
    required this.motions,
    required this.listenable,
    required this.top,
    required this.align,
    required this.insets,
    required super.children,
  });

  final AnimationController expanded;
  final List<ToastMotion> motions;
  final Listenable listenable;
  final bool top;

  /// From -1 at the left to 1 at the right.
  final double align;
  final EdgeInsets insets;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderToastLayout(this);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderToastLayout renderObject,
  ) => renderObject.update(this);
}

class _ToastParentData extends ContainerBoxParentData<RenderBox> {
  double scale = 1;
}

class _RenderToastLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ToastParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ToastParentData> {
  new(this._config);

  _ToastLayout _config;

  void update(_ToastLayout config) {
    if (attached) {
      _config.listenable.removeListener(markNeedsLayout);
      config.listenable.addListener(markNeedsLayout);
    }
    _config = config;
    markNeedsLayout();
  }

  static const _gap = 10.0;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ToastParentData) {
      child.parentData = _ToastParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _config.listenable.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _config.listenable.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    final insets = _config.insets;
    final motions = _config.motions;
    final spread = _config.expanded.value.clamp(0.0, 1.0);
    final room = math.max<double>(0, size.width - insets.horizontal);
    final children = getChildrenAsList();

    // The height of the toast in front, blending over when that changes.
    var weights = 0.0;
    var front = 0.0;
    final heights = <double>[];
    for (final (index, child) in children.indexed) {
      final motion = motions[index];
      child.layout(
        BoxConstraints.tightFor(width: math.min(motion.maxWidth, room)),
        parentUsesSize: true,
      );
      final height = child.size.height;
      heights.add(height);
      final weight =
          math.max(0, 1 - motion.depth) * motion.presence.clamp(.001, 1);
      weights += weight;
      front += weight * height;
    }
    front = weights == 0 ? 0 : front / weights;

    var stacked = 0.0;
    for (var i = children.length - 1; i >= 0; i--) {
      final child = children[i];
      final motion = motions[i];
      final depth = motion.depth;
      final presence = motion.presence;
      final width = math.min(motion.maxWidth, room);
      final covered = math.min(depth, 1) * (1 - spread);
      final height = heights[i] + (front - heights[i]) * covered;
      if (covered > 0) {
        child.layout(
          BoxConstraints.tightFor(width: width, height: height),
          parentUsesSize: true,
        );
      }
      final edge =
          _gap * depth * (1 - spread) +
          stacked * spread -
          (1 - presence) * (height + 60) -
          motion.drag;
      stacked += (heights[i] + _gap) * presence.clamp(0, 1);

      (child.parentData! as _ToastParentData)
        ..scale = 1 - .04 * depth * (1 - spread)
        ..offset = Offset(
          insets.left + (room - width) * (1 + _config.align) / 2,
          _config.top
              ? insets.top + edge
              : size.height - insets.bottom - height - edge,
        );
    }
  }

  Matrix4 _transform(RenderBox child) {
    final data = child.parentData! as _ToastParentData;
    // Shrinks towards the side that peeks out.
    final origin = Offset(
      child.size.width / 2,
      _config.top ? child.size.height : 0,
    );
    return Matrix4.translationValues(origin.dx, origin.dy, 0)
      ..scaleByDouble(data.scale, data.scale, 1, 1)
      ..translateByDouble(-origin.dx, -origin.dy, 0, 1);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final offset = (child.parentData! as _ToastParentData).offset;
    transform
      ..translateByDouble(offset.dx, offset.dy, 0, 1)
      ..multiply(_transform(child));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    var child = firstChild;
    while (child != null) {
      final data = child.parentData! as _ToastParentData;
      final current = child;
      if (data.scale == 1) {
        context.paintChild(child, offset + data.offset);
      } else {
        context.pushTransform(
          needsCompositing,
          offset + data.offset,
          _transform(child),
          (context, offset) => context.paintChild(current, offset),
        );
      }
      child = data.nextSibling;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var child = lastChild;
    while (child != null) {
      final current = child;
      final transform = Matrix4.identity();
      applyPaintTransform(child, transform);
      if (result.addWithPaintTransform(
        transform: transform,
        position: position,
        hitTest: (result, position) =>
            current.hitTest(result, position: position),
      )) {
        return true;
      }
      child = childBefore(child);
    }
    return false;
  }
}
