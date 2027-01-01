part of '../camber_charts.dart';

class _Inspect extends StatefulWidget {
  const new({
    required this.bounds,
    required this.style,
    required this.anchor,
    required this.keys,
    required this.label,
    required this.describe,
    required this.hit,
    required this.paint,
    required this.tip,
    required this.change,
  });
  final CChartStyle style;
  final Rect bounds;
  final Offset Function(int) anchor;
  final List<Object> keys;
  final String label;
  final String Function(int) describe;
  final int? Function(Offset) hit;
  final Widget Function(int?, double) paint;
  final Widget Function(int) tip;
  final ValueChanged<int?> change;
  @override
  State<_Inspect> createState() => _InspectState();
}

class _InspectState extends State<_Inspect> {
  int? active;
  bool pinned = false;
  bool focused = false;

  @override
  void didUpdateWidget(_Inspect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (active case final int i) {
      final next = widget.keys.indexOf(oldWidget.keys[i]);
      active = next < 0 ? null : next;
      if (active == null) {
        pinned = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && active == null) widget.change(null);
        });
      }
    }
  }

  void select(int? index, {bool pin = false}) {
    if (active == index && pinned == pin) return;
    setState(() {
      active = index;
      pinned = pin && index != null;
    });
    widget.change(index);
  }

  void step(int delta) => select(
    ((active ?? (delta > 0 ? -1 : widget.keys.length)) + delta).clamp(
      0,
      widget.keys.length - 1,
    ),
    pin: true,
  );
  @override
  Widget build(BuildContext context) {
    final t = CTheme.of(context);
    final i = active;

    return Semantics(
      label: widget.label,
      value: i == null ? null : widget.describe(i),
      increasedValue: i == null
          ? null
          : widget.describe(math.min(i + 1, widget.keys.length - 1)),
      decreasedValue: i == null ? null : widget.describe(math.max(i - 1, 0)),
      onIncrease: () => step(1),
      onDecrease: () => step(-1),
      child: Focus(
        onFocusChange: (v) {
          setState(() => focused = v);
          if (!v) select(null);
        },
        onKeyEvent: (_, event) {
          if (event is KeyUpEvent) return .ignored;
          switch (event.logicalKey) {
            case LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowUp:
              step(-1);
            case LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowDown:
              step(1);
            case LogicalKeyboardKey.home:
              select(0, pin: true);
            case LogicalKeyboardKey.end:
              select(widget.keys.length - 1, pin: true);
            case LogicalKeyboardKey.escape:
              select(null);
            default:
              return .ignored;
          }
          return .handled;
        },
        child: MouseRegion(
          onHover: (e) {
            if (!pinned) {
              select(widget.hit(e.localPosition));
            }
          },
          onExit: (_) {
            if (!pinned) select(null);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (e) {
              final n = widget.hit(e.localPosition);
              select(pinned && n == i ? null : n, pin: true);
            },
            onHorizontalDragUpdate: (e) =>
                select(widget.hit(e.localPosition), pin: true),
            onLongPressStart: (e) =>
                select(widget.hit(e.localPosition), pin: true),
            onLongPressMoveUpdate: (e) =>
                select(widget.hit(e.localPosition), pin: true),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CSpringBuilder(
                  target: i == null ? 0 : 1,
                  builder: (context, value, _) =>
                      widget.paint(i, value.clamp(0.0, 1.0)),
                ),
                if (focused)
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: t.colors.accent),
                      ),
                    ),
                  ),
                if (i != null)
                  IgnorePointer(
                    child: CustomSingleChildLayout(
                      delegate: _TipPosition(
                        widget.bounds,
                        widget.anchor(i),
                        widget.style.tooltipGap!,
                      ),
                      child: ExcludeSemantics(
                        child: CSurface(
                          style: CPartStyle.merge(
                            CPartStyle(text: t.text.sm),
                            widget.style.tooltip,
                          )!,
                          child: widget.tip(i),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TipPosition extends SingleChildLayoutDelegate {
  const new(this.bounds, this.anchor, this.gap);
  final double gap;
  final Rect bounds;
  final Offset anchor;
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(Size(bounds.width, bounds.height));
  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final right = anchor.dx + gap;
    final left = anchor.dx - gap - childSize.width;
    final x = right + childSize.width <= bounds.right ? right : left;
    final maxX = math.max(bounds.left, bounds.right - childSize.width);
    final maxY = math.max(bounds.top, bounds.bottom - childSize.height);
    if (right + childSize.width > bounds.right && left < bounds.left) {
      final above = anchor.dy - gap - childSize.height;
      return Offset(
        (anchor.dx - childSize.width / 2).clamp(bounds.left, maxX),
        (above >= bounds.top ? above : anchor.dy + gap).clamp(bounds.top, maxY),
      );
    }
    return Offset(
      x.clamp(bounds.left, maxX),
      (anchor.dy - childSize.height / 2).clamp(bounds.top, maxY),
    );
  }

  @override
  bool shouldRelayout(_TipPosition oldDelegate) =>
      gap != oldDelegate.gap ||
      bounds != oldDelegate.bounds ||
      anchor != oldDelegate.anchor;
}
