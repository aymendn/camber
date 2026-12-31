import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// A controlled list with a drag handle and accessible move actions.
class CSortableList<T> extends StatefulWidget {
  /// Supply a stable [itemKey] for each item, independent of its position.
  const new({
    required this.items,
    required this.itemKey,
    required this.itemBuilder,
    required this.onChanged,
    this.handle = const CSortableGrip(),
    this.spacing = 8,
    this.rowDecorator,
    this.proxyDecorator,
    this.dropDuration = const Duration(milliseconds: 550),
    this.longPress = true,
    this.shrinkWrap = false,
    this.controller,
    super.key,
  }) : assert(spacing >= 0, 'Spacing cannot be negative.');

  /// Current order.
  final List<T> items;

  /// Unique identity of an item.
  final Key Function(T) itemKey;

  /// Builds the content beside the handle.
  final Widget Function(BuildContext, T) itemBuilder;

  /// Receives a new list. Null disables sorting.
  final ValueChanged<List<T>>? onChanged;

  /// Drag immediately from this trailing widget. Null hides the handle.
  final Widget? handle;

  /// Vertical gap between rows, in logical pixels.
  final double spacing;

  /// Wraps the content and handle together, for example in a card.
  final Widget Function(BuildContext, T, Widget)? rowDecorator;

  /// Replaces the lifted row's default outline, fill and shadow.
  final ReorderItemProxyDecorator? proxyDecorator;

  /// How long the moved row stays highlighted. Use Duration.zero to disable.
  final Duration dropDuration;

  /// Require a long press on the row body. The handle always drags immediately.
  final bool longPress;

  /// Measure the list by its contents.
  final bool shrinkWrap;

  /// Controls scrolling.
  final ScrollController? controller;

  @override
  State<CSortableList<T>> createState() => _SortableListState<T>();
}

class _SortableListState<T> extends State<CSortableList<T>> {
  Key? _landed;
  int _move = 0;

  void _reorder(int from, int to) {
    if (from == to) return;
    final next = widget.items.toList();
    final item = next.removeAt(from);
    next.insert(to, item);
    if (widget.dropDuration > Duration.zero) {
      setState(() {
        _landed = widget.itemKey(item);
        _move++;
      });
    }
    widget.onChanged?.call(next);
  }

  Widget _row(BuildContext context, int index) {
    final item = widget.items[index];
    final key = widget.itemKey(item);
    var row = widget.itemBuilder(context, item);
    if (widget.onChanged != null) {
      // Let empty space beside a short label start a drag too.
      row = Listener(behavior: HitTestBehavior.opaque, child: row);
      row = widget.longPress
          ? ReorderableDelayedDragStartListener(index: index, child: row)
          : ReorderableDragStartListener(index: index, child: row);
      if (widget.handle case final handle?) {
        row = Row(
          children: [
            Expanded(child: row),
            ReorderableDragStartListener(
              index: index,
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  child: Center(widthFactor: 1, heightFactor: 1, child: handle),
                ),
              ),
            ),
          ],
        );
      }
    }
    row = widget.rowDecorator?.call(context, item, row) ?? row;
    return Padding(
      key: key,
      padding: EdgeInsets.symmetric(vertical: widget.spacing / 2),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          row,
          if (_landed == key && widget.dropDuration > Duration.zero)
            Positioned.fill(
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(_move),
                  tween: Tween(begin: 1, end: 0),
                  duration: widget.dropDuration,
                  onEnd: () => setState(() => _landed = null),
                  builder: (context, value, _) =>
                      DecoratedBox(decoration: _highlight(context, value)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  ShapeDecoration _highlight(BuildContext context, double strength) {
    final accent = CTheme.of(context).colors.accent;
    return ShapeDecoration(
      color: accent.withValues(alpha: .10 * strength),
      shape: RoundedSuperellipseBorder(
        borderRadius: CRadius.lg.of(context),
        side: BorderSide(color: accent.withValues(alpha: strength), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onChanged == null) {
      return ListView.builder(
        shrinkWrap: widget.shrinkWrap,
        controller: widget.controller,
        itemCount: widget.items.length,
        itemBuilder: _row,
      );
    }
    return ReorderableList(
      shrinkWrap: widget.shrinkWrap,
      controller: widget.controller,
      itemCount: widget.items.length,
      onReorderItem: _reorder,
      itemBuilder: _row,
      proxyDecorator: widget.proxyDecorator ?? _lift,
    );
  }

  Widget _lift(Widget child, int index, Animation<double> animation) {
    final theme = CTheme.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final inset = widget.spacing / 2;
    final highlight = _highlight(context, 1);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (_, child) {
        final lift = still ? 1.0 : Curves.easeOut.transform(animation.value);
        return MouseRegion(
          cursor: SystemMouseCursors.grabbing,
          child: Transform.scale(
            scale: still ? 1 : 1 + .012 * lift,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Positioned.fill(
                  top: inset,
                  bottom: inset,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: theme.colors.surface,
                      shape: RoundedSuperellipseBorder(
                        borderRadius: CRadius.lg.resolve(theme.radius),
                      ),
                      shadows: [
                        BoxShadow(
                          color: const Color(0x40000000),
                          blurRadius: 20 * lift,
                          offset: Offset(0, 6 * lift),
                        ),
                      ],
                    ),
                  ),
                ),
                child!,
                Positioned.fill(
                  top: inset,
                  bottom: inset,
                  child: DecoratedBox(decoration: highlight),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The default six-dot grip for [CSortableList].
class CSortableGrip extends StatelessWidget {
  /// Creates a grip in the theme's muted color.
  const new({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(18, 24),
    painter: _GripPainter(CTheme.of(context).colors.muted),
  );
}

class _GripPainter extends CustomPainter {
  new(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final x in [5.5, 12.5]) {
      for (final y in [5.0, 12.0, 19.0]) {
        canvas.drawCircle(Offset(x, y), 1.7, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GripPainter oldDelegate) => color != oldDelegate.color;
}
