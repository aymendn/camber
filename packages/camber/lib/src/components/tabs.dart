import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

/// How a [CTabs] marks the selected tab.
enum CTabsVariant {
  /// A raised segment sliding in a track.
  primary,

  /// A line under the label.
  secondary,
}

/// The look of a [CTabs].
@immutable
class CTabsStyle extends CStyle<CTabsStyle> {
  /// Creates a partial style.
  const new({
    this.track,
    this.indicator,
    this.foreground,
    this.activeForeground,
    this.radius,
    this.tabPadding,
    this.textStyle,
  });

  /// The track, or the line below the tabs.
  final Color? track;

  /// The segment, or the line under the selected tab.
  final Color? indicator;

  /// The labels.
  final Color? foreground;

  /// The selected label.
  final Color? activeForeground;

  /// The corner radius of the track.
  final double? radius;

  /// The space around each label.
  final EdgeInsetsGeometry? tabPadding;

  /// The labels. Its color is ignored in favor of [foreground].
  final TextStyle? textStyle;

  @override
  CTabsStyle merge(CTabsStyle? other) => other == null
      ? this
      : CTabsStyle(
          track: other.track ?? track,
          indicator: other.indicator ?? indicator,
          foreground: other.foreground ?? foreground,
          activeForeground: other.activeForeground ?? activeForeground,
          radius: other.radius ?? radius,
          tabPadding: other.tabPadding ?? tabPadding,
          textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
        );

  @override
  List<Object?> get props => [
    track,
    indicator,
    foreground,
    activeForeground,
    radius,
    tabPadding,
    textStyle,
  ];
}

/// One tab of a [CTabs].
@immutable
class CTab<T> {
  /// Creates a tab.
  const new({required this.value, required this.child, this.enabled = true});

  /// What this tab stands for.
  final T value;

  /// The label.
  final Widget child;

  /// Whether this tab can be selected.
  final bool enabled;
}

/// Switches between views, or between a few options.
///
/// It only shows the tabs. Show the matching content yourself, based on
/// [value].
class CTabs<T> extends StatefulWidget {
  /// Creates a row of tabs.
  const new({
    required this.value,
    required this.onChanged,
    required this.tabs,
    this.variant = CTabsVariant.primary,
    this.expand = false,
    this.style,
    super.key,
  });

  /// The selected tab.
  final T value;

  /// Called with the newly selected tab.
  final ValueChanged<T> onChanged;

  /// The tabs, in reading order.
  final List<CTab<T>> tabs;

  /// How the selected tab is marked.
  final CTabsVariant variant;

  /// Whether to fill the available width with equally wide tabs. Otherwise the
  /// row scrolls when it doesn't fit.
  final bool expand;

  /// Changes the look of these tabs only.
  final CTabsStyle? style;

  @override
  State<CTabs<T>> createState() => _CTabsState<T>();
}

class _CTabsState<T> extends State<CTabs<T>> {
  final Map<T, GlobalKey> _keys = {};
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _reveal(Duration.zero);
  }

  @override
  void didUpdateWidget(CTabs<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _reveal(
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls the selected tab to the middle, so its neighbors show as well.
  void _reveal(Duration duration) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final tab = _keys[widget.value]?.currentContext?.findRenderObject();
        if (tab == null || !_scroll.hasClients) return;
        // Only this row. Scrollable.ensureVisible would also move the page.
        _scroll.position.ensureVisible(
          tab,
          alignment: .5,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
      });

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final primary = widget.variant == CTabsVariant.primary;
    final style = theme.resolveStyle(
      CTabsStyle(
        track: primary ? colors.fill : colors.border,
        indicator: primary ? colors.segment : colors.accent,
        foreground: colors.muted,
        activeForeground: colors.foreground,
        radius: theme.radii.xl,
        tabPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        textStyle: theme.typography.base.medium,
      ),
      when: [widget.variant],
      style: widget.style,
    );
    final tabs = widget.tabs;
    final selected = tabs.indexWhere((tab) => tab.value == widget.value);
    final keys = [
      for (final tab in tabs) _keys.putIfAbsent(tab.value, GlobalKey.new),
    ];

    Widget row = SpringBuilder(
      target: selected.toDouble(),
      builder: (context, position, _) => CustomPaint(
        painter: _IndicatorPainter(
          position: position.clamp(0, tabs.length - 1),
          visible: selected >= 0,
          keys: keys,
          color: style.indicator!,
          radius: style.radius! - 3,
          underline: !primary,
          direction: Directionality.of(context),
        ),
        child: Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            for (final (index, tab) in tabs.indexed)
              _maybeExpanded(
                KeyedSubtree(
                  key: keys[index],
                  child: _TabLabel(
                    tab: tab,
                    style: style,
                    selected: index == selected,
                    activeness: 1 - (position - index).abs().clamp(0, 1),
                    onPressed: () => widget.onChanged(tab.value),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    // Inside the scroll view, because tabs must be direct children of the bar
    // for screen readers.
    row = Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.tabBar,
      child: row,
    );
    if (!widget.expand) {
      row = SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: row,
      );
    }
    return primary
        ? DecoratedBox(
            decoration: boxShape(radius: style.radius!, color: style.track),
            child: Padding(padding: const EdgeInsets.all(3), child: row),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: style.track!)),
            ),
            child: row,
          );
  }

  Widget _maybeExpanded(Widget child) =>
      widget.expand ? Expanded(child: child) : child;
}

class _TabLabel extends StatelessWidget {
  const new({
    required this.tab,
    required this.style,
    required this.selected,
    required this.activeness,
    required this.onPressed,
  });

  final CTab<dynamic> tab;
  final CTabsStyle style;
  final bool selected;

  /// How close the indicator is to this tab, from 0 to 1.
  final double activeness;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: tab.enabled ? 1 : CTheme.of(context).disabledOpacity,
    child: CPressable(
      onPressed: tab.enabled ? onPressed : null,
      button: false,
      selected: selected,
      builder: (context, state) {
        final color = Color.lerp(
          style.foreground,
          style.activeForeground,
          (activeness + state.hover * .6).clamp(0, 1),
        );
        return Semantics(
          role: SemanticsRole.tab,
          selected: selected,
          child: FocusRing(
            visible: state.focus,
            radius: style.radius! - 3,
            gap: 0,
            child: Padding(
              padding: style.tabPadding!,
              child: IconTheme.merge(
                data: IconThemeData(color: color, size: 18),
                child: DefaultTextStyle(
                  style: style.textStyle!.copyWith(color: color),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: tab.child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Draws the indicator behind the labels.
///
/// Painting happens after layout, so the real position of every tab is known
/// without measuring first and correcting a frame later.
class _IndicatorPainter extends CustomPainter {
  const new({
    required this.position,
    required this.visible,
    required this.keys,
    required this.color,
    required this.radius,
    required this.underline,
    required this.direction,
  });

  final double position;
  final bool visible;
  final List<GlobalKey> keys;
  final Color color;
  final double radius;
  final bool underline;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible) return;
    final from = _tab(position.floor());
    final to = _tab(position.ceil());
    if (from == null || to == null) return;
    final t = position - position.floor();
    final rect = Rect.lerp(from, to, t)!;
    if (underline) {
      canvas.drawRect(
        Rect.fromLTWH(rect.left, size.height - 2, rect.width, 2),
        Paint()..color = color,
      );
      return;
    }
    final shape = CShape(radius);
    canvas.drawPath(
      shape.getOuterPath(rect.shift(const Offset(0, 1))),
      Paint()
        ..color = const Color(0x1A000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
    shape.paintInterior(canvas, rect, Paint()..color = color);
  }

  Rect? _tab(int index) {
    final box = keys[index].currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    var x = 0.0;
    // Tabs sit next to each other, so their widths give their positions.
    for (var i = 0; i < index; i++) {
      final before = keys[i].currentContext?.findRenderObject();
      if (before is RenderBox) x += before.size.width;
    }
    final left = direction == TextDirection.ltr ? x : null;
    if (left != null) return Offset(left, 0) & box.size;
    var total = 0.0;
    for (final key in keys) {
      final tab = key.currentContext?.findRenderObject();
      if (tab is RenderBox) total += tab.size.width;
    }
    return Offset(total - x - box.size.width, 0) & box.size;
  }

  @override
  bool shouldRepaint(_IndicatorPainter oldDelegate) =>
      oldDelegate.position != position ||
      oldDelegate.visible != visible ||
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.direction != direction ||
      !listEquals(oldDelegate.keys, keys);
}
