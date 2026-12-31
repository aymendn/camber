import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Two panes separated by a draggable divider. Nest for more panes.
class CResizablePanels extends StatefulWidget {
  /// Use [initialFraction] for local state or [fraction] for external state.
  const new({
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = .5,
    this.fraction,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.semanticLabel,
    super.key,
  }) : assert(
         initialFraction >= 0 && initialFraction <= 1,
         'Expected a fraction from zero to one.',
       ),
       assert(
         fraction == null || (fraction >= 0 && fraction <= 1),
         'Expected a fraction from zero to one.',
       ),
       assert(
         minFirst >= 0 && minSecond >= 0,
         'Minimum sizes cannot be negative.',
       );

  /// Pane at the start or top.
  final Widget first;

  /// Pane at the end or bottom.
  final Widget second;

  /// Direction of layout and movement.
  final Axis axis;

  /// Starting share of usable space for the first pane.
  final double initialFraction;

  /// Controlled share of usable space, from zero to one.
  final double? fraction;

  /// Receives the new share after applying the size limits.
  final ValueChanged<double>? onChanged;

  /// Minimum logical pixels for the first pane.
  final double minFirst;

  /// Minimum logical pixels for the second pane.
  final double minSecond;

  /// Accessible name of the divider.
  final String? semanticLabel;
  @override
  State<CResizablePanels> createState() => _PanelsState();
}

class _PanelsState extends State<CResizablePanels> {
  late double _fraction = widget.initialFraction;
  bool _active = false;
  double _dragPosition = 0;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final horizontal = widget.axis == Axis.horizontal;
      final length = horizontal ? box.maxWidth : box.maxHeight;
      assert(length.isFinite, 'Give CResizablePanels a bounded main axis.');
      final grip = math.min<double>(16, length);
      final space = length - grip;
      final sign = horizontal && Directionality.of(context) == TextDirection.rtl
          ? -1
          : 1;
      final minimum = widget.minFirst + widget.minSecond;
      final scale = minimum > space ? space / minimum : 1.0;
      final low = widget.minFirst * scale;
      final high = math.max(low, space - widget.minSecond * scale);
      final position = ((widget.fraction ?? _fraction) * space).clamp(
        low,
        high,
      );
      String percent(double pixels) {
        final share = space == 0 ? 0 : pixels.clamp(low, high) / space;
        return '${(share * 100).round()}%';
      }

      void move(double delta) {
        if (space == 0) return;
        final next = (position + delta).clamp(low, high) / space;
        if (widget.fraction == null) setState(() => _fraction = next);
        widget.onChanged?.call(next);
      }

      void begin(DragStartDetails details) => _dragPosition = position;
      void drag(DragUpdateDetails details) {
        _dragPosition = (_dragPosition + details.primaryDelta! * sign).clamp(
          low,
          high,
        );
        move(_dragPosition - position);
      }

      return Flex(
        direction: widget.axis,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: horizontal ? position : null,
            height: horizontal ? null : position,
            child: widget.first,
          ),
          Semantics(
            label: widget.semanticLabel,
            value: percent(position),
            increasedValue: percent(position + 16),
            decreasedValue: percent(position - 16),
            onIncrease: () => move(16),
            onDecrease: () => move(-16),
            child: CallbackShortcuts(
              bindings: {
                SingleActivator(
                  horizontal
                      ? LogicalKeyboardKey.arrowLeft
                      : LogicalKeyboardKey.arrowUp,
                ): () =>
                    move(-16.0 * sign),
                SingleActivator(
                  horizontal
                      ? LogicalKeyboardKey.arrowRight
                      : LogicalKeyboardKey.arrowDown,
                ): () =>
                    move(16.0 * sign),
              },
              child: Focus(
                onFocusChange: (value) => setState(() => _active = value),
                child: MouseRegion(
                  cursor: horizontal
                      ? SystemMouseCursors.resizeColumn
                      : SystemMouseCursors.resizeRow,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragStart: horizontal ? begin : null,
                    onVerticalDragStart: horizontal ? null : begin,
                    onHorizontalDragUpdate: horizontal ? drag : null,
                    onVerticalDragUpdate: horizontal ? null : drag,
                    child: SizedBox(
                      width: horizontal ? grip : null,
                      height: horizontal ? null : grip,
                      child: Center(
                        child: Container(
                          width: horizontal ? 3 : 36,
                          height: horizontal ? 36 : 3,
                          decoration: BoxDecoration(
                            color: (_active ? CColor.accent : CColor.border).of(
                              context,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: widget.second),
        ],
      );
    },
  );
}
