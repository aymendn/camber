import 'package:camber/src/foundation/transition.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shows and hides [child] with a transition.
///
/// ```dart
/// CReveal(
///   visible: hasChanges,
///   transition: const CTransition(opacity: 0, scale: .8, spring: .pop),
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
    this.keepSpace = false,
    super.key,
  });

  /// Whether the child is there.
  final bool visible;

  /// How it arrives and leaves.
  final CTransition transition;

  /// Whether the child leaves a gap behind instead of closing it.
  final bool keepSpace;

  /// What to show. While it leaves, a null child keeps showing the last one.
  final Widget? child;

  @override
  State<CReveal> createState() => _CRevealState();
}

class _CRevealState extends State<CReveal> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.visible ? 1 : 0,
  );
  late Widget? _child = widget.child;

  @override
  void didUpdateWidget(CReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    _child = widget.child ?? _child;
    if (oldWidget.visible == widget.visible) return;
    _controller.springTo(
      context,
      widget.visible ? 1 : 0,
      spring: widget.transition.spring,
      then: () {
        if (mounted && !widget.visible) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = _child;
    final gone = !widget.visible && !_controller.isAnimating;
    if (child == null || gone && !widget.keepSpace) {
      return const SizedBox.shrink();
    }
    final drawn = IgnorePointer(
      ignoring: !widget.visible,
      child: ExcludeFocus(
        excluding: !widget.visible,
        child: ExcludeSemantics(
          excluding: !widget.visible,
          child: Visibility.maintain(
            visible: !gone,
            child: widget.transition.build(context, _controller, child),
          ),
        ),
      ),
    );
    if (widget.keepSpace) return drawn;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) =>
          _Room(factor: _controller.value.clamp(0, 1), child: child),
      child: drawn,
    );
  }
}

/// Takes a part of the height of its child. Doesn't clip, which would cut off
/// shadows.
class _Room extends SingleChildRenderObjectWidget {
  const new({required this.factor, super.child});

  final double factor;

  @override
  _RenderRoom createRenderObject(BuildContext context) => _RenderRoom(factor);

  @override
  void updateRenderObject(BuildContext context, _RenderRoom renderObject) =>
      renderObject.factor = factor;
}

class _RenderRoom extends RenderProxyBox {
  new(this._factor);

  double _factor;
  // ignore: avoid_setters_without_getters, only the widget sets it.
  set factor(double value) {
    if (_factor == value) return;
    _factor = value;
    markNeedsLayout();
  }

  Size _part(Size child) => Size(child.width, child.height * _factor);

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width) * _factor;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width) * _factor;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _part(child?.getDryLayout(constraints.copyWith(minHeight: 0)) ?? Size.zero),
  );

  @override
  void performLayout() {
    child!.layout(constraints.copyWith(minHeight: 0), parentUsesSize: true);
    size = constraints.constrain(_part(child!.size));
  }
}
