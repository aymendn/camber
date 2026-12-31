import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/drag_spring.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CSwipeActions] row.
@immutable
class CSwipeActionsStyle extends CStyle<CSwipeActionsStyle> {
  /// Creates a partial style.
  const new({this.actionWidth, this.label});

  /// Preferred width of each open button.
  final double? actionWidth;

  /// The caption below each icon.
  final TextStyle? label;

  @override
  CSwipeActionsStyle merge(CSwipeActionsStyle closer) => CSwipeActionsStyle(
    actionWidth: closer.actionWidth ?? actionWidth,
    label: label?.merge(closer.label) ?? closer.label,
  );

  @override
  List<Object?> get props => [actionWidth, label];
}

/// One button revealed by a [CSwipeActions] row.
@immutable
class CSwipeAction {
  /// Creates a swipe action.
  const new(
    this.label, {
    required this.icon,
    required this.onPressed,
    this.color = CColor.accent,
    this.dismisses = false,
  });

  /// Shown above the caption.
  final Widget icon;

  /// The caption and screen reader action.
  final String label;

  /// Called on activation, after the exit animation if [dismisses] is true.
  final VoidCallback onPressed;

  /// The button fill and its contrasting foreground.
  final CColor color;

  /// Slide out and collapse the row. Remove it in [onPressed].
  final bool dismisses;
}

/// Reveals buttons behind a row. A full swipe activates the first on that side.
///
/// ```dart
/// CSwipeActions(
///   key: ValueKey(message.id),
///   end: [
///     CSwipeAction('Delete', icon: trash, color: .danger, dismisses: true,
///       onPressed: removeMessage),
///   ],
///   child: messageRow,
/// )
/// ```
/// Use stable keys for removable rows. With the row focused, press Left or
/// Right to move it, Tab to reach its buttons and Escape to close.
class CSwipeActions extends StatefulWidget {
  /// Creates a swipeable row.
  const new({
    required this.child,
    this.start = const [],
    this.end = const [],
    this.style,
    super.key,
  });

  /// The row at rest.
  final Widget child;

  /// Buttons at the reading start, outermost first.
  final List<CSwipeAction> start;

  /// Buttons at the reading end, outermost first.
  final List<CSwipeAction> end;

  /// Changes the look of these buttons only.
  final CSwipeActionsStyle? style;

  @override
  State<CSwipeActions> createState() => _CSwipeActionsState();
}

class _CSwipeActionsState extends State<CSwipeActions>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => _exiting;
  static final _open = Expando<_CSwipeActionsState>();
  final _focus = FocusNode();
  late final _offset = AnimationController.unbounded(vsync: this);
  late final _height = AnimationController.unbounded(vsync: this, value: 1);
  ScrollPosition? _position;
  bool _focused = false;
  bool _armed = false;
  bool _dragging = false;
  bool _exiting = false;
  late double _direction;
  late double _width;
  late CSwipeActionsStyle _style;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (_position != position) {
      _unregister();
      _position = position;
    }
    _direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
  }

  @override
  void dispose() {
    _unregister();
    _offset.dispose();
    _height.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _register() {
    final position = _position;
    if (position == null || _open[position] == this) return;
    _open[position]?._close();
    _open[position] = this;
    position.addListener(_close);
  }

  void _unregister() {
    final position = _position;
    if (position != null && _open[position] == this) {
      position.removeListener(_close);
      _open[position] = null;
    }
  }

  List<CSwipeAction> _actions(double side) =>
      side > 0 ? widget.start : widget.end;

  double _extent(double side) {
    final count = _actions(side).length;
    return math.min(
      _width * .72,
      math.max<double>(44, _style.actionWidth!) * count,
    );
  }

  void _settle(double side, [double? speed]) {
    if (_exiting) return;
    _dragging = false;
    _armed = false;
    final target = side * _extent(side);
    if (target == 0) {
      _unregister();
    } else {
      _register();
    }
    // A fast inward fling should never expose the opposite buttons.
    final velocity = speed ?? _offset.velocity;
    final limit = _offset.value.abs() * 14;
    _offset.settleDrag(
      context,
      target,
      target == 0 ? velocity.clamp(-limit, limit) : velocity,
    );
  }

  void _close() => _settle(0);

  void _activate(CSwipeAction action, double side, [double speed = 0]) {
    if (_exiting) return;
    if (!action.dismisses) {
      _settle(0, speed);
      action.onPressed();
      return;
    }
    _unregister();
    setState(() {
      _exiting = true;
      _armed = action == _actions(side).first;
    });
    updateKeepAlive();
    _offset.settleDrag(
      context,
      side * _width,
      speed,
      then: () {
        if (!mounted) return;
        _height.springTo(
          context,
          0,
          then: () {
            if (mounted) action.onPressed();
          },
        );
      },
    );
  }

  void _start(DragStartDetails details) {
    if (_exiting) return;
    _register();
    _offset.stop();
    _dragging = true;
  }

  void _move(DragUpdateDetails details) {
    if (!_dragging) return;
    final next = (_offset.value + details.primaryDelta! * _direction).clamp(
      widget.end.isEmpty ? 0.0 : -_width,
      widget.start.isEmpty ? 0.0 : _width,
    );
    final threshold = math.max(_width * .65, _extent(next) + _width * .12);
    final armed = next.abs() >= threshold;
    if (armed && !_armed) CTheme.of(context).haptics.play(CHaptic.medium);
    _armed = armed;
    _offset.value = next;
  }

  void _end(DragEndDetails details) {
    if (!_dragging) return;
    _dragging = false;
    final side = _offset.value.sign;
    final speed = (details.primaryVelocity! * _direction).clamp(
      -2000.0,
      2000.0,
    );
    if (_armed) {
      _activate(_actions(side).first, side, speed);
      return;
    }
    final projected = _offset.value.abs() + speed * side * .12;
    _settle(projected > _extent(side) / 2 ? side : 0, speed);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = CTheme.of(context);
    _style = theme.style(
      CSwipeActionsStyle(actionWidth: 80, label: theme.text.xs.medium),
      widget.style,
    );
    if (widget.start.isEmpty && widget.end.isEmpty) return widget.child;
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;
        return SizeTransition(
          sizeFactor: _height,
          child: TapRegion(
            onTapOutside: (_) {
              if (_offset.value != 0 || _dragging) _close();
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              dragStartBehavior: DragStartBehavior.down,
              onHorizontalDragStart: _start,
              onHorizontalDragUpdate: _move,
              onHorizontalDragEnd: _end,
              onHorizontalDragCancel: () {
                if (_dragging) _close();
              },
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                      _settle(-_direction),
                  const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                      _settle(_direction),
                  const SingleActivator(LogicalKeyboardKey.escape): () {
                    _close();
                    _focus.requestFocus();
                  },
                },
                child: FocusableActionDetector(
                  focusNode: _focus,
                  onShowFocusHighlight: (value) =>
                      setState(() => _focused = value),
                  child: FocusRing(
                    visible: _focused ? 1 : 0,
                    radius: theme.corner(CRadius.sm),
                    gap: -4,
                    child: AnimatedBuilder(
                      animation: _offset,
                      builder: _row,
                      child: Semantics(
                        container: true,
                        customSemanticsActions: {
                          for (final side in [1.0, -1.0])
                            for (final action in _actions(side))
                              CustomSemanticsAction(label: action.label): () =>
                                  _activate(action, side),
                        },
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _row(BuildContext context, Widget? child) {
    final dx = _offset.value.clamp(-_width, _width);
    final side = dx.sign;
    final actions = _actions(side);
    return ClipRect(
      child: Stack(
        children: [
          Transform.translate(
            offset: Offset(dx * _direction, 0),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: dx == 0 ? null : _close,
              child: AbsorbPointer(
                absorbing: dx != 0,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: _width, minHeight: 44),
                  child: child,
                ),
              ),
            ),
          ),
          if (dx != 0 && actions.isNotEmpty)
            PositionedDirectional(
              top: 0,
              bottom: 0,
              start: side > 0 ? 0 : null,
              end: side < 0 ? 0 : null,
              width: dx.abs(),
              child: CSpringBuilder(
                target: _armed ? 1 : 0,
                builder: (context, progress, _) {
                  final rest =
                      dx.abs() / actions.length * (1 - progress.clamp(0, 1));
                  return Row(
                    textDirection: side * _direction > 0
                        ? TextDirection.ltr
                        : TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final action in actions)
                        SizedBox(
                          width: action == actions.first
                              ? dx.abs() - rest * (actions.length - 1)
                              : rest,
                          child: _button(action, side),
                        ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _button(CSwipeAction action, double side) {
    final tone = CTheme.of(context).colors.tone(action.color);
    return CPressable(
      onPressed: () => _activate(action, side),
      pressedScale: 1,
      semanticLabel: action.label,
      builder: (context, state) => FocusRing(
        visible: state.focus,
        radius: 8,
        gap: -4,
        color: tone.foreground,
        child: ColoredBox(
          color: Color.lerp(
            tone.solid,
            tone.hover,
            math.max(state.hover, state.press),
          )!,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    IconTheme(
                      data: IconThemeData(size: 22, color: tone.foreground),
                      child: action.icon,
                    ),
                    Text(
                      action.label,
                      style: _style.label!.copyWith(color: tone.foreground),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
