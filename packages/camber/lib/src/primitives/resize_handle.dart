// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The edge between two things, which can be dragged, or moved with the arrow
/// keys.
///
/// All distances are in reading direction: positive makes what comes first
/// larger. It fills the space it is given, all of which can be dragged.
class ResizeHandle extends StatefulWidget {
  const new({
    required this.axis,
    required this.enabled,
    required this.onStart,
    required this.onDrag,
    required this.onEnd,
    required this.onStep,
    required this.onLimit,
    required this.onReset,
    required this.label,
    required this.value,
    required this.larger,
    required this.smaller,
    required this.builder,
    super.key,
  });

  /// How far an arrow key moves it, and with Shift.
  static const step = 16.0;
  static const largeStep = 64.0;

  /// The direction it moves in.
  final Axis axis;
  final bool enabled;
  final VoidCallback onStart;

  /// The distance from where the drag started.
  final ValueChanged<double> onDrag;
  final VoidCallback onEnd;

  /// A move that is complete, by some pixels.
  final ValueChanged<double> onStep;

  /// To the end when true, to the start when false.
  final ValueChanged<bool> onLimit;
  final VoidCallback onReset;
  final String label;
  final String value;

  /// The value after a step, or null at the limit.
  final String? larger;
  final String? smaller;
  final Widget Function(BuildContext context, CPressState state) builder;

  @override
  State<ResizeHandle> createState() => _ResizeHandleState();
}

class _ResizeHandleState extends State<ResizeHandle> {
  bool _hovered = false;
  bool _dragged = false;
  bool _focused = false;
  double _moved = 0;

  bool get _horizontal => widget.axis == Axis.horizontal;

  double get _sign =>
      _horizontal && Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  @override
  void didUpdateWidget(ResizeHandle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _dragged = _hovered = false;
  }

  void _start(DragStartDetails _) {
    _moved = 0;
    setState(() => _dragged = true);
    widget.onStart();
  }

  void _update(DragUpdateDetails details) {
    if (!_dragged) return;
    _moved += details.primaryDelta! * _sign;
    widget.onDrag(_moved);
  }

  void _end() {
    if (!_dragged) return;
    setState(() => _dragged = false);
    widget.onEnd();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    final horizontal = _horizontal;
    final back = horizontal
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowUp;
    final forward = horizontal
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowDown;
    final sign = _sign;
    final states = {
      if (!enabled) WidgetState.disabled,
      if (_hovered) WidgetState.hovered,
      if (_dragged) WidgetState.pressed,
      if (_focused) WidgetState.focused,
    };
    // Only a keyboard needs to see where the focus is.
    final ring =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final look = CSpringBuilder(
      target: _hovered ? 1 : 0,
      builder: (context, hover, _) => CSpringBuilder(
        target: _dragged ? 1 : 0,
        builder: (context, press, _) => CSpringBuilder(
          target: ring ? 1 : 0,
          builder: (context, focus, _) => widget.builder(
            context,
            CPressState(
              states: states,
              hover: hover,
              press: press,
              focus: focus,
            ),
          ),
        ),
      ),
    );
    if (!enabled) return ExcludeSemantics(child: look);
    return Semantics(
      container: true,
      slider: true,
      label: widget.label,
      value: widget.value,
      increasedValue: widget.larger,
      decreasedValue: widget.smaller,
      onIncrease: widget.larger == null
          ? null
          : () => widget.onStep(ResizeHandle.step),
      onDecrease: widget.smaller == null
          ? null
          : () => widget.onStep(-ResizeHandle.step),
      child: CallbackShortcuts(
        bindings: {
          for (final (key, way) in [(back, -sign), (forward, sign)]) ...{
            SingleActivator(key): () => widget.onStep(way * ResizeHandle.step),
            SingleActivator(key, shift: true): () =>
                widget.onStep(way * ResizeHandle.largeStep),
          },
          const SingleActivator(LogicalKeyboardKey.home): () =>
              widget.onLimit(false),
          const SingleActivator(LogicalKeyboardKey.end): () =>
              widget.onLimit(true),
        },
        child: Focus(
          onFocusChange: (value) => setState(() => _focused = value),
          child: MouseRegion(
            cursor: horizontal
                ? SystemMouseCursors.resizeColumn
                : SystemMouseCursors.resizeRow,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onDoubleTap: widget.onReset,
              onHorizontalDragStart: horizontal ? _start : null,
              onHorizontalDragUpdate: horizontal ? _update : null,
              onHorizontalDragEnd: horizontal ? (_) => _end() : null,
              onHorizontalDragCancel: horizontal ? _end : null,
              onVerticalDragStart: horizontal ? null : _start,
              onVerticalDragUpdate: horizontal ? null : _update,
              onVerticalDragEnd: horizontal ? null : (_) => _end(),
              onVerticalDragCancel: horizontal ? null : _end,
              child: look,
            ),
          ),
        ),
      ),
    );
  }
}
