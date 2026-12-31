import 'dart:math' as math;

import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

/// How a [CTabs] marks the selected tab.
enum CTabsVariant {
  /// A raised segment sliding in a track.
  segmented,

  /// A line under the label.
  underline,
}

/// The look of a [CTabs].
@immutable
class CTabsStyle extends CStyle<CTabsStyle> {
  /// Creates a partial style.
  const new({this.track, this.tab, this.indicator});

  /// The box around the tabs. For [CTabsVariant.underline], its background is
  /// the line below them.
  final CPartStyle? track;

  /// The label of each tab.
  final CPartStyle? tab;

  /// The segment, or the line under the selected tab.
  final CPartStyle? indicator;

  @override
  CTabsStyle merge(CTabsStyle closer) => CTabsStyle(
    track: CPartStyle.merge(track, closer.track),
    tab: CPartStyle.merge(tab, closer.tab),
    indicator: CPartStyle.merge(indicator, closer.indicator),
  );

  @override
  List<Object?> get props => [track, tab, indicator];
}

/// One tab of a [CTabs].
@immutable
class CTab<T extends Object> {
  /// Creates a tab.
  const new(
    String this.label, {
    required this.value,
    this.leading,
    this.badge,
    this.enabled = true,
  }) : _child = null;

  /// Creates a tab with any content, such as only an icon. The [label] is for
  /// screen readers.
  const new custom({
    required Widget this._child,
    required String this.label,
    required this.value,
    this.badge,
    this.enabled = true,
  }) : leading = null;

  final Widget? _child;

  /// What this tab stands for.
  final T value;

  /// The name of the tab.
  final String? label;

  /// Shown before the label, usually an icon.
  final Widget? leading;

  /// A count after the label, or null for none.
  final int? badge;

  /// Whether this tab can be selected.
  final bool enabled;
}

/// Switches between views, or between a few options.
///
/// ```dart
/// CTabs(
///   value: period,
///   onChanged: (value) => setState(() => period = value),
///   tabs: const [
///     CTab('Week', value: Period.week),
///     CTab('Month', value: Period.month),
///   ],
/// )
/// ```
///
/// It only shows the tabs. For the content, use a `CTabView` with the same
/// [value], or build it yourself.
class CTabs<T extends Object> extends StatefulWidget {
  /// Creates a row of tabs.
  const new({
    required this.value,
    required this.onChanged,
    required this.tabs,
    this.variant = CTabsVariant.segmented,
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

class _CTabsState<T extends Object> extends State<CTabs<T>> {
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
    final primary = widget.variant == CTabsVariant.segmented;
    final style = theme.style(
      CTabsStyle(
        track: primary
            ? const .new(background: .fill, radius: .lg, padding: .all(3))
            : const .new(background: .border),
        tab: .new(
          foreground: .muted,
          padding: .symmetric(horizontal: 14, vertical: theme.scaled(7)),
          text: theme.text.base.medium,
          selected: const .new(foreground: .foreground),
        ),
        indicator: .new(
          background: primary ? .from(theme.colors.segment) : .accent,
        ),
      ),
      widget.style,
    );
    // Follows the corners of the track around it.
    final corner = math.max<double>(
      0,
      theme.corner(
            style.indicator!.radius ?? style.track!.radius ?? CRadius.none,
          ) -
          (style.indicator!.radius == null ? 3 : 0),
    );
    final tabs = widget.tabs;
    final selected = tabs.indexWhere((tab) => tab.value == widget.value);
    final keys = [
      for (final tab in tabs) _keys.putIfAbsent(tab.value, GlobalKey.new),
    ];

    Widget row = CSpringBuilder(
      target: selected.toDouble(),
      builder: (context, position, _) => CustomPaint(
        painter: _IndicatorPainter(
          position: position.clamp(0, tabs.length - 1),
          visible: selected >= 0,
          keys: keys,
          color: style.indicator!.background!.of(context),
          radius: corner,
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
                    style: style.tab!,
                    corner: corner,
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
        ? CSurface(style: style.track!, child: row)
        : DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: style.track!.background!.of(context)),
              ),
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
    required this.corner,
    required this.selected,
    required this.activeness,
    required this.onPressed,
  });

  final CTab<Object> tab;
  final CPartStyle style;
  final double corner;
  final bool selected;

  /// How close the indicator is to this tab, from 0 to 1.
  final double activeness;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: tab.enabled ? 1 : CTheme.of(context).disabledOpacity,
    child: CPressable(
      haptic: selected ? CHaptic.none : CHaptic.selection,
      onPressed: tab.enabled ? onPressed : null,
      button: false,
      selected: selected,
      builder: (context, state) {
        final theme = CTheme.of(context);
        final label = tab._child ?? Text(tab.label!);
        // Hovering goes a part of the way to being selected.
        final progress = (activeness + state.hover * .6).clamp(0.0, 1.0);
        return Semantics(
          role: SemanticsRole.tab,
          selected: selected,
          label: tab._child == null ? null : tab.label,
          child: FocusRing(
            visible: state.focus,
            radius: corner,
            gap: 0,
            child: CSurface(
              style: style,
              state: style.hovered == null && style.pressed == null
                  ? CPressState(selected: progress)
                  : state.copyWith(selected: activeness),
              ring: false,
              child: IconTheme.merge(
                data: const IconThemeData(size: 18),
                child: DefaultTextStyle.merge(
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: tab.leading == null && tab.badge == null
                        ? label
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6,
                            children: [
                              ?tab.leading,
                              Flexible(child: label),
                              if (tab.badge case final count?)
                                Text(
                                  '$count',
                                  style: theme.text.xs.semibold.copyWith(
                                    color: theme.colors.muted,
                                  ),
                                ),
                            ],
                          ),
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
