import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/popup.dart' show CSide;
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CSortableList].
@immutable
class CSortableListStyle extends CStyle<CSortableListStyle> {
  /// Creates a partial style.
  const new({this.proxy, this.highlight, this.grip, this.radius});

  /// What is behind a row while it is dragged.
  final CPartStyle? proxy;

  /// Outlines the row while it is dragged, and where it lands.
  final CColor? highlight;

  /// The dots of the handle.
  final CColor? grip;

  /// The corners of the [proxy] and [highlight]. Use those of your rows.
  final CRadius? radius;

  @override
  CSortableListStyle merge(CSortableListStyle closer) => CSortableListStyle(
    proxy: CPartStyle.merge(proxy, closer.proxy),
    highlight: closer.highlight ?? highlight,
    grip: closer.grip ?? grip,
    radius: closer.radius ?? radius,
  );

  @override
  List<Object?> get props => [proxy, highlight, grip, radius];
}

/// A controlled list with a drag handle.
///
/// Without a mouse or finger, rows move with the arrow keys, Home and End
/// while their handle has the focus, and with the actions of a screen reader.
class CSortableList<T> extends StatefulWidget {
  /// Supply a stable [itemKey] for each item, independent of its position.
  const new({
    required this.items,
    required this.itemKey,
    required this.itemBuilder,
    required this.onChanged,
    this.handle = const CSortableGrip(),
    this.handleSide = CSide.end,
    this.spacing = 8,
    this.rowDecorator,
    this.proxyDecorator,
    this.dropDuration = const Duration(milliseconds: 550),
    this.longPress = true,
    this.shrinkWrap = false,
    this.padding = EdgeInsets.zero,
    this.physics,
    this.controller,
    this.onReorderStart,
    this.onReorderEnd,
    this.haptic = CHaptic.selection,
    this.style,
    super.key,
  }) : assert(spacing >= 0, 'Spacing cannot be negative.'),
       assert(
         handleSide == CSide.start || handleSide == CSide.end,
         'The handle is at the start or end of a row.',
       );

  /// Current order.
  final List<T> items;

  /// Unique identity of an item.
  final Key Function(T) itemKey;

  /// Builds the content beside the handle.
  final Widget Function(BuildContext, T) itemBuilder;

  /// Receives a new list. Null disables sorting.
  final ValueChanged<List<T>>? onChanged;

  /// Drag immediately from this widget. Null hides the handle, and with it the
  /// way to sort with a keyboard.
  final Widget? handle;

  /// Where the [handle] is: [CSide.start] or [CSide.end].
  final CSide handleSide;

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

  /// The space around all rows, which scrolls with them.
  final EdgeInsetsGeometry padding;

  /// How it scrolls. Use [NeverScrollableScrollPhysics] with [shrinkWrap] in a
  /// page that scrolls itself.
  final ScrollPhysics? physics;

  /// Controls scrolling.
  final ScrollController? controller;

  /// Called with the index of a row when it is lifted.
  final ValueChanged<int>? onReorderStart;

  /// Called with the index where a row was dropped, before [onChanged].
  final ValueChanged<int>? onReorderEnd;

  /// The feedback when a row is lifted and when it moved.
  final CHaptic haptic;

  /// Changes the look of this list only.
  final CSortableListStyle? style;

  @override
  State<CSortableList<T>> createState() => _SortableListState<T>();
}

CSortableListStyle _resolve(BuildContext context, CSortableListStyle? own) =>
    CTheme.of(context).style(
      const CSortableListStyle(
        proxy: .new(background: .surface, shadow: .overlay),
        highlight: .accent,
        grip: .muted,
        radius: .lg,
      ),
      own,
    );

class _SortableListState<T> extends State<CSortableList<T>> {
  Key? _landed;
  int _move = 0;

  /// Rows keep their state when they move, and while sorting is disabled.
  final Map<Key, GlobalKey> _rows = {};

  @override
  void didUpdateWidget(CSortableList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final keys = widget.items.map(widget.itemKey).toSet();
    _rows.removeWhere((key, _) => !keys.contains(key));
  }

  void _pulse() => CTheme.of(context).haptics.play(widget.haptic);

  void _reorder(int from, int to) {
    if (from == to || widget.onChanged == null) return;
    final next = widget.items.toList();
    final item = next.removeAt(from);
    next.insert(to, item);
    if (widget.dropDuration > Duration.zero) {
      setState(() {
        _landed = widget.itemKey(item);
        _move++;
      });
    }
    _pulse();
    widget.onChanged?.call(next);
  }

  KeyEventResult _key(KeyEvent event, Key key) {
    if (event is KeyUpEvent || widget.onChanged == null) {
      return KeyEventResult.ignored;
    }
    final last = widget.items.length - 1;
    final from = widget.items.indexWhere((item) => widget.itemKey(item) == key);
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => from - 1,
      LogicalKeyboardKey.arrowDown => from + 1,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => last,
      _ => null,
    };
    if (to == null || from < 0) return KeyEventResult.ignored;
    _reorder(from, to.clamp(0, last));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _rows[key]?.currentContext;
      if (row == null || !row.mounted) return;
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.ensureVisible(row, alignmentPolicy: policy);
      }
    });
    return KeyEventResult.handled;
  }

  Widget _row(BuildContext context, int index) {
    final item = widget.items[index];
    final key = widget.itemKey(item);
    final enabled = widget.onChanged != null;
    // Let empty space beside a short label start a drag too.
    var row = widget.itemBuilder(context, item);
    row = Listener(behavior: HitTestBehavior.opaque, child: row);
    row = widget.longPress
        ? ReorderableDelayedDragStartListener(
            index: index,
            enabled: enabled,
            child: row,
          )
        : ReorderableDragStartListener(
            index: index,
            enabled: enabled,
            child: row,
          );
    if (widget.handle case final handle?) {
      final grip = ReorderableDragStartListener(
        index: index,
        enabled: enabled,
        child: _Handle(
          enabled: enabled,
          onKey: (event) => _key(event, key),
          child: handle,
        ),
      );
      final start = widget.handleSide == CSide.start;
      row = Row(
        children: [
          if (start) grip,
          Expanded(child: row),
          if (!start) grip,
        ],
      );
    }
    row = widget.rowDecorator?.call(context, item, row) ?? row;
    return Padding(
      key: key,
      padding: EdgeInsets.only(bottom: widget.spacing),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          KeyedSubtree(key: _rows[key] ??= GlobalKey(), child: row),
          if (_landed == key &&
              widget.dropDuration > Duration.zero &&
              !frozenOf(context))
            Positioned.fill(
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(_move),
                  tween: Tween(begin: 1, end: 0),
                  duration: widget.dropDuration,
                  onEnd: () => setState(() => _landed = null),
                  builder: (context, value, _) =>
                      DecoratedBox(decoration: _highlight(value)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  ShapeDecoration _highlight(double strength) {
    final style = _resolve(context, widget.style);
    final color = style.highlight!.of(context);
    return ShapeDecoration(
      color: color.withValues(alpha: color.a * .10 * strength),
      shape: CShape.only(
        style.radius!.of(context),
        side: BorderSide(
          color: color.withValues(alpha: color.a * strength),
          width: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _TrimBottom(
    // Every row has the space below, so nothing jumps when they trade places.
    widget.items.isEmpty ? 0 : widget.spacing,
    child: _SortableScope(
      style: _resolve(context, widget.style),
      child: CustomScrollView(
        shrinkWrap: widget.shrinkWrap,
        // A list as high as its rows is not what a page scrolls.
        primary: widget.shrinkWrap && widget.controller == null ? false : null,
        physics: widget.physics,
        controller: widget.controller,
        slivers: [
          SliverPadding(
            padding: widget.padding,
            sliver: widget.onChanged == null
                ? SliverList.builder(
                    itemCount: widget.items.length,
                    itemBuilder: _row,
                  )
                : SliverReorderableList(
                    itemCount: widget.items.length,
                    onReorderItem: _reorder,
                    onReorderStart: (index) {
                      _pulse();
                      widget.onReorderStart?.call(index);
                    },
                    onReorderEnd: widget.onReorderEnd,
                    itemBuilder: _row,
                    proxyDecorator: widget.proxyDecorator ?? _lift,
                  ),
          ),
        ],
      ),
    ),
  );

  Widget _lift(Widget child, int index, Animation<double> animation) {
    final still = stillOf(context);
    final style = _resolve(context, widget.style);
    final highlight = _highlight(1);
    final proxy = CSurface(
      style: CPartStyle.merge(.new(radius: style.radius), style.proxy)!,
    );
    return AnimatedBuilder(
      animation: animation,
      child: _SortableScope(style: style, child: child),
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
                  bottom: widget.spacing,
                  child: Opacity(opacity: lift, child: proxy),
                ),
                child!,
                Positioned.fill(
                  bottom: widget.spacing,
                  child: IgnorePointer(
                    child: DecoratedBox(decoration: highlight),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Lets the grip know the style of its list.
class _SortableScope extends InheritedWidget {
  const new({required this.style, required super.child});

  final CSortableListStyle style;

  @override
  bool updateShouldNotify(_SortableScope oldWidget) => oldWidget.style != style;
}

/// Holds the handle, and takes the keyboard focus.
class _Handle extends StatefulWidget {
  const new({required this.enabled, required this.onKey, required this.child});

  final bool enabled;
  final KeyEventResult Function(KeyEvent) onKey;
  final Widget child;

  @override
  State<_Handle> createState() => _HandleState();
}

class _HandleState extends State<_Handle> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: widget.enabled ? 1 : CTheme.of(context).disabledOpacity,
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, event) => widget.onKey(event),
      child: FocusableActionDetector(
        enabled: widget.enabled,
        includeFocusSemantics: false,
        mouseCursor: widget.enabled
            ? SystemMouseCursors.grab
            : MouseCursor.defer,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: FocusRing(
              visible: _focused ? 1 : 0,
              radius: 6,
              child: widget.child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Cuts off the space below the last row.
class _TrimBottom extends SingleChildRenderObjectWidget {
  const new(this.amount, {super.child});

  final double amount;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTrimBottom(amount);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderTrimBottom).update(amount);
}

class _RenderTrimBottom extends RenderProxyBox {
  new(this._amount);

  double _amount;
  void update(double value) {
    if (_amount == value) return;
    _amount = value;
    markNeedsLayout();
  }

  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  BoxConstraints _inner(BoxConstraints constraints) => constraints.copyWith(
    minHeight: constraints.minHeight + _amount,
    maxHeight: constraints.maxHeight + _amount,
  );

  Size _trimmed(Size size) => Size(size.width, size.height - _amount);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_trimmed(child!.getDryLayout(_inner(constraints))));

  @override
  void performLayout() {
    child!.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(_trimmed(child!.size));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // A list that shows all rows leaves room for the shadow of the last one.
    if (child!.size.height < constraints.maxHeight + _amount) {
      _clip.layer = null;
      return super.paint(context, offset);
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }
}

/// The default six-dot grip for [CSortableList].
class CSortableGrip extends StatelessWidget {
  /// Creates a grip in the theme's muted color.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final style = context
        .dependOnInheritedWidgetOfExactType<_SortableScope>()
        ?.style;
    return CustomPaint(
      size: const Size(18, 24),
      painter: _GripPainter((style?.grip ?? CColor.muted).of(context)),
    );
  }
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
