// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Smoothly springs its height whenever its child's laid-out height changes.
///
/// The child is laid out at its natural height and clipped only while the
/// container is animating or shorter than the child. Follows [CMotion] from
/// the theme and jumps when animations are disabled.
class SpringHeight extends StatefulWidget {
  const new({required this.child, this.spring = CSpring.move, super.key});

  final Widget child;
  final CSpring spring;

  @override
  State<SpringHeight> createState() => _SpringHeightState();
}

class _SpringHeightState extends State<SpringHeight>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController.unbounded(vsync: this);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final resolved = widget.spring.resolve(CTheme.of(context).motion);
    // Keep layout room critically damped so surrounding siblings glide without
    // jittering or clamping at zero when the theme's motion bounces.
    final spring = resolved.bounce == 0 ? resolved : CSpring(ms: resolved.ms);
    return _SpringHeightBox(
      controller: _controller,
      spring: spring,
      disabled: disabled,
      child: widget.child,
    );
  }
}

class _SpringHeightBox extends SingleChildRenderObjectWidget {
  const new({
    required this.controller,
    required this.spring,
    required this.disabled,
    super.child,
  });

  final AnimationController controller;
  final CSpring spring;
  final bool disabled;

  @override
  _RenderSpringHeight createRenderObject(BuildContext context) =>
      _RenderSpringHeight(controller, spring, disabled: disabled);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSpringHeight renderObject,
  ) => renderObject.update(spring: spring, disabled: disabled);
}

class _RenderSpringHeight extends RenderProxyBox {
  new(this._controller, this._spring, {required this.disabled});

  static const _tolerance = Tolerance(distance: 0.05, velocity: 0.5);

  final AnimationController _controller;
  CSpring _spring;
  bool disabled;
  bool _hasSize = false;
  bool _inLayout = false;
  double _target = 0;
  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  bool get _still => disabled || _spring.ms == 0;

  void update({required CSpring spring, required bool disabled}) {
    final wasStill = _still;
    _spring = spring;
    this.disabled = disabled;
    if (_still && !wasStill && _hasSize && _controller.isAnimating) {
      _controller.value = _target;
      markNeedsLayout();
    }
  }

  void _onTick() {
    if (!_inLayout) markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _controller.addListener(_onTick);
  }

  @override
  void detach() {
    _controller.removeListener(_onTick);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  double computeMinIntrinsicHeight(double width) => _hasSize
      ? math.max(0, _controller.value)
      : super.computeMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _hasSize
      ? math.max(0, _controller.value)
      : super.computeMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final childSize = child.getDryLayout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
    );
    final height = _hasSize
        ? math.max<double>(0, _controller.value)
        : childSize.height;
    return constraints.constrain(Size(childSize.width, height));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      _hasSize = false;
      size = constraints.smallest;
      return;
    }
    child.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    final measured = child.size.height;
    if (!_hasSize) {
      _hasSize = true;
      _target = measured;
      _inLayout = true;
      _controller.value = measured;
      _inLayout = false;
    } else if ((measured - _target).abs() > 0.01) {
      _target = measured;
      _inLayout = true;
      if (_still) {
        _controller.value = measured;
      } else {
        final simulation = _spring.simulate(
          _controller.value,
          measured,
          velocity: _controller.velocity,
          tolerance: _tolerance,
        );
        _controller.animateWith(simulation);
      }
      _inLayout = false;
    }
    final height = math.max<double>(0, _controller.value);
    size = constraints.constrain(Size(child.size.width, height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    return super.hitTestChildren(result, position: position);
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _controller.isAnimating ||
          (this.child != null && this.child!.size.height > size.height + 0.01)
      ? Offset.zero & size
      : null;

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null || size.height <= 0) return;
    if (_controller.isAnimating || child.size.height > size.height + 0.01) {
      _clip.layer = context.pushClipRect(
        needsCompositing,
        offset,
        Offset.zero & size,
        super.paint,
        oldLayer: _clip.layer,
      );
    } else {
      _clip.layer = null;
      super.paint(context, offset);
    }
  }
}

typedef _MessageId = ({String text, bool isError});

class _MessageEntry {
  new({required this.id, required this.controller, required this.replacing});

  final _MessageId id;
  final AnimationController controller;
  bool replacing;
  int generation = 0;
}

/// Animates a field's below-input message (error or description) as it appears,
/// disappears, or transitions to another message.
///
/// Pair with [SpringHeight] so surrounding form layout shifts dynamically to
/// match the message's actual measured height.
class FieldMessage extends StatefulWidget {
  const new({
    required this.text,
    required this.isError,
    this.padding = EdgeInsets.zero,
    this.spring = CSpring.move,
    super.key,
  });

  final String? text;
  final bool isError;
  final EdgeInsetsGeometry padding;
  final CSpring spring;

  @override
  State<FieldMessage> createState() => _FieldMessageState();
}

class _FieldMessageState extends State<FieldMessage>
    with TickerProviderStateMixin {
  _MessageEntry? _current;
  final List<_MessageEntry> _exiting = [];

  _MessageId? get _widgetId => switch (widget.text) {
    final text? => (text: text, isError: widget.isError),
    null => null,
  };

  bool get _still =>
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
      widget.spring.resolve(motionOf(context)).ms == 0;

  @override
  void initState() {
    super.initState();
    if (_widgetId case final id?) {
      _current = _MessageEntry(
        id: id,
        controller: AnimationController.unbounded(vsync: this, value: 1),
        replacing: false,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still) {
      if (_current case final current? when current.controller.isAnimating) {
        current.controller.value = 1;
      }
      for (final entry in _exiting) {
        entry.controller.dispose();
      }
      _exiting.clear();
    }
  }

  @override
  void didUpdateWidget(FieldMessage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _widgetId;
    if (next == _current?.id) return;

    if (_still) {
      _current?.controller.dispose();
      for (final entry in _exiting) {
        entry.controller.dispose();
      }
      _exiting.clear();
      _current = next == null
          ? null
          : _MessageEntry(
              id: next,
              controller: AnimationController.unbounded(vsync: this, value: 1),
              replacing: false,
            );
      return;
    }

    if (_current case final outgoing?) {
      outgoing.replacing = next != null;
      final gen = ++outgoing.generation;
      _exiting.add(outgoing);
      _current = null;
      final base = widget.spring.resolve(motionOf(context));
      final exitSpring = base.bounce == 0
          ? widget.spring
          : CSpring(ms: math.max(1, (base.ms * .75).round()));
      outgoing.controller.springTo(
        context,
        0,
        spring: exitSpring,
        then: () => _finishExit(outgoing, gen),
      );
    }

    if (next != null) {
      final index = _exiting.indexWhere((entry) => entry.id == next);
      final incoming = index >= 0
          ? (_exiting.removeAt(index)..replacing = false)
          : _MessageEntry(
              id: next,
              controller: AnimationController.unbounded(vsync: this),
              replacing: false,
            );
      incoming.generation++;
      _current = incoming;
      incoming.controller.springTo(context, 1, spring: widget.spring);
    }
  }

  void _finishExit(_MessageEntry entry, int generation) {
    if (!mounted ||
        entry.generation != generation ||
        identical(entry, _current)) {
      return;
    }
    if (_exiting.remove(entry)) {
      entry.controller.dispose();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _current?.controller.dispose();
    for (final entry in _exiting) {
      entry.controller.dispose();
    }
    super.dispose();
  }

  Widget _buildEntry(
    BuildContext context,
    _MessageEntry entry, {
    required bool active,
  }) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final danger = colors.tone(CColor.danger).softForeground;
    final text = Text(
      entry.id.text,
      style: theme.text.sm.copyWith(
        color: entry.id.isError ? danger : colors.muted,
      ),
    );
    var content = active
        ? Semantics(liveRegion: entry.id.isError, child: text)
        : text;
    if (widget.padding != EdgeInsets.zero) {
      content = Padding(padding: widget.padding, child: content);
    }
    final animated = AnimatedBuilder(
      animation: entry.controller,
      builder: (context, child) {
        final v = entry.controller.value;
        final clamped = v.clamp(0.0, 1.0);
        final opacity = active ? clamped : Curves.easeIn.transform(clamped);
        final dy = active || !entry.replacing
            ? -6.0 * (1.0 - v)
            : 4.0 * (1.0 - v);
        return Opacity(
          opacity: opacity,
          child: dy == 0
              ? child
              : Transform.translate(offset: Offset(0, dy), child: child),
        );
      },
      child: content,
    );
    if (active) return KeyedSubtree(key: ObjectKey(entry), child: animated);
    return KeyedSubtree(
      key: ObjectKey(entry),
      child: IgnorePointer(
        child: ExcludeFocus(child: ExcludeSemantics(child: animated)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    if (current == null && _exiting.isEmpty) return const SizedBox.shrink();
    if (current != null && _exiting.isEmpty) {
      return _buildEntry(context, current, active: true);
    }
    return _CrossStack(
      hasCurrent: current != null,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      children: [
        for (final entry in _exiting)
          _buildEntry(context, entry, active: false),
        if (current != null) _buildEntry(context, current, active: true),
      ],
    );
  }
}

/// Sizes itself to its active (last) child when [hasCurrent] is true, or to
/// zero height (keeping the exiting width for alignment) while collapsing.
///
/// All children receive the same width constraints so a shorter incoming
/// message never squeezes and re-wraps an exiting message.
class _CrossStack extends MultiChildRenderObjectWidget {
  const new({
    required this.hasCurrent,
    required this.textDirection,
    required super.children,
  });

  final bool hasCurrent;
  final TextDirection textDirection;

  @override
  _RenderCrossStack createRenderObject(BuildContext context) =>
      _RenderCrossStack(hasCurrent: hasCurrent, textDirection: textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCrossStack renderObject,
  ) =>
      renderObject.update(hasCurrent: hasCurrent, textDirection: textDirection);
}

class _CrossStackParentData extends ContainerBoxParentData<RenderBox>;

class _RenderCrossStack extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CrossStackParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CrossStackParentData> {
  new({required this.hasCurrent, required this.textDirection});

  bool hasCurrent;
  TextDirection textDirection;

  void update({
    required bool hasCurrent,
    required TextDirection textDirection,
  }) {
    if (this.hasCurrent == hasCurrent && this.textDirection == textDirection) {
      return;
    }
    this.hasCurrent = hasCurrent;
    this.textDirection = textDirection;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CrossStackParentData) {
      child.parentData = _CrossStackParentData();
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final childConstraints = constraints.copyWith(
      minHeight: 0,
      maxHeight: double.infinity,
    );
    if (hasCurrent && lastChild != null) {
      return constraints.constrain(lastChild!.getDryLayout(childConstraints));
    }
    var width = 0.0;
    var child = firstChild;
    while (child != null) {
      width = math.max(width, child.getDryLayout(childConstraints).width);
      child = childAfter(child);
    }
    return constraints.constrain(Size(width, 0));
  }

  @override
  void performLayout() {
    final childConstraints = constraints.copyWith(
      minHeight: 0,
      maxHeight: double.infinity,
    );
    var maxWidth = 0.0;
    var child = firstChild;
    while (child != null) {
      child.layout(childConstraints, parentUsesSize: true);
      maxWidth = math.max(maxWidth, child.size.width);
      child = childAfter(child);
    }
    if (hasCurrent && lastChild != null) {
      size = constraints.constrain(lastChild!.size);
    } else {
      size = constraints.constrain(Size(maxWidth, 0));
    }
    final rtl = textDirection == TextDirection.rtl;
    child = firstChild;
    while (child != null) {
      final data = (child.parentData! as _CrossStackParentData)
        ..offset = rtl ? Offset(size.width - child.size.width, 0) : Offset.zero;
      child = data.nextSibling;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (!hasCurrent || lastChild == null) return false;
    final current = lastChild!;
    final data = current.parentData! as _CrossStackParentData;
    return result.addWithPaintOffset(
      offset: data.offset,
      position: position,
      hitTest: (result, transformed) =>
          current.hitTest(result, position: transformed),
    );
  }
}
