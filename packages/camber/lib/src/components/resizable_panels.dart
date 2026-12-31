import 'dart:math' as math;

import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/resize_handle.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The look of the dividers of [CResizablePanels].
@immutable
class CResizablePanelsStyle extends CStyle<CResizablePanelsStyle> {
  /// Creates a partial style.
  const new({
    this.handle,
    this.divider,
    this.gripWidth,
    this.handleLength,
    this.handleThickness,
    this.dividerThickness,
  });

  /// The pill to drag. It is `pressed` while dragged.
  final CPartStyle? handle;

  /// The line along the whole divider. Invisible by default.
  final CPartStyle? divider;

  /// The space between two panels.
  final double? gripWidth;

  /// The long side of the pill. Zero hides it.
  final double? handleLength;

  /// The short side of the pill.
  final double? handleThickness;

  /// The width of the line.
  final double? dividerThickness;

  @override
  CResizablePanelsStyle merge(CResizablePanelsStyle closer) =>
      CResizablePanelsStyle(
        handle: CPartStyle.merge(handle, closer.handle),
        divider: CPartStyle.merge(divider, closer.divider),
        gripWidth: closer.gripWidth ?? gripWidth,
        handleLength: closer.handleLength ?? handleLength,
        handleThickness: closer.handleThickness ?? handleThickness,
        dividerThickness: closer.dividerThickness ?? dividerThickness,
      );

  @override
  List<Object?> get props => [
    handle,
    divider,
    gripWidth,
    handleLength,
    handleThickness,
    dividerThickness,
  ];
}

/// One of the panels in [CResizablePanels.multi].
@immutable
class CResizablePanel {
  /// Creates a panel that takes a share of the space, or [initialSize] pixels.
  const new({
    required this.child,
    this.flex = 1,
    this.initialSize,
    this.minSize = 0,
    this.maxSize = double.infinity,
    this.fixed = false,
    this.collapsible = false,
    this.collapsedSize = 0,
    this.initiallyCollapsed = false,
  }) : assert(flex >= 0, 'A share cannot be negative.'),
       assert(
         initialSize == null || initialSize >= 0,
         'A size cannot be negative.',
       ),
       assert(
         minSize >= 0 && minSize <= maxSize,
         'The minimum has to be between zero and the maximum.',
       ),
       assert(
         !fixed || initialSize != null,
         'Give a fixed panel its initialSize.',
       ),
       assert(!fixed || !collapsible, 'A fixed panel cannot collapse.'),
       assert(
         !collapsible || collapsedSize < minSize,
         'Collapsing needs a minSize above the collapsedSize.',
       ),
       assert(
         !initiallyCollapsed || collapsible,
         'Only a collapsible panel can start collapsed.',
       );

  /// The content.
  final Widget child;

  /// The share of the space that is left after all panels with an
  /// [initialSize].
  final double flex;

  /// The size to start with, in logical pixels. The panel keeps its size when
  /// the space around it changes, instead of its share.
  final double? initialSize;

  /// The smallest size, in logical pixels.
  final double minSize;

  /// The largest size, in logical pixels.
  final double maxSize;

  /// Whether the size always stays [initialSize]. Dividers next to it move the
  /// closest panels that can change.
  final bool fixed;

  /// Whether the panel closes when dragged well below [minSize].
  final bool collapsible;

  /// The size while collapsed, such as the width of a row of icons.
  final double collapsedSize;

  /// Whether a [collapsible] panel starts collapsed.
  final bool initiallyCollapsed;
}

/// Changes the panels of a [CResizablePanels] from outside, for example from a
/// button.
///
/// ```dart
/// CButton('Hide files', onPressed: () => panels.collapse(0))
/// ```
///
/// Everything does nothing while no panels use it.
class CResizablePanelsController {
  _PanelsState? _state;

  /// The current sizes in logical pixels, from the first to the last panel.
  List<double> get sizes => List.unmodifiable(_state?._sizes ?? const []);

  /// Whether the panel at [index] is collapsed.
  bool isCollapsed(int index) => _state?._collapsed[index] ?? false;

  /// Closes the panel at [index], if it is collapsible.
  void collapse(int index) => _state?._setCollapsed(index, collapsed: true);

  /// Opens the panel at [index] at the size it had before.
  void expand(int index) => _state?._setCollapsed(index, collapsed: false);

  /// Collapses or expands the panel at [index].
  void toggle(int index) =>
      isCollapsed(index) ? expand(index) : collapse(index);

  /// Gives the panel at [index] another size, as far as the limits allow.
  void resize(int index, double pixels) => _state?._resize(index, pixels);

  /// Goes back to how the panels started.
  void reset() => _state?._reset();
}

/// Panels that share their space, with dividers to drag between them.
///
/// ```dart
/// CResizablePanels(
///   initialFraction: .3,
///   minFirst: 160,
///   maxFirst: 320,
///   first: files,
///   second: editor,
/// )
/// ```
///
/// For more panels, or for sizes in pixels, use [CResizablePanels.multi].
///
/// With the keyboard, the arrow keys move a focused divider, faster with Shift,
/// and Home and End move it all the way. Pressing it twice puts it back.
class CResizablePanels extends StatefulWidget {
  /// Creates two panels.
  ///
  /// Use [initialFraction] for local state or [fraction] for external state.
  const new({
    required Widget this.first,
    required Widget this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = .5,
    this.fraction,
    this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.minFirst = 0,
    this.maxFirst = double.infinity,
    this.minSecond = 0,
    this.maxSecond = double.infinity,
    this.enabled = true,
    this.handleBuilder,
    this.semanticLabel,
    this.controller,
    this.style,
    super.key,
  }) : panels = null,
       onSizesChanged = null,
       onSizesChangeEnd = null,
       assert(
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
       ),
       assert(
         minFirst <= maxFirst && minSecond <= maxSecond,
         'A minimum cannot be above its maximum.',
       );

  /// Creates any number of panels, each with its own limits.
  ///
  /// ```dart
  /// CResizablePanels.multi(
  ///   panels: [
  ///     CResizablePanel(
  ///       initialSize: 180,
  ///       minSize: 120,
  ///       maxSize: 280,
  ///       collapsible: true,
  ///       child: files,
  ///     ),
  ///     CResizablePanel(minSize: 200, child: editor),
  ///     CResizablePanel(initialSize: 200, fixed: true, child: inspector),
  ///   ],
  /// )
  /// ```
  const new multi({
    required List<CResizablePanel> this.panels,
    this.axis = Axis.horizontal,
    this.onSizesChanged,
    this.onSizesChangeEnd,
    this.enabled = true,
    this.handleBuilder,
    this.semanticLabel,
    this.controller,
    this.style,
    super.key,
  }) : first = null,
       second = null,
       initialFraction = .5,
       fraction = null,
       onChanged = null,
       onChangeStart = null,
       onChangeEnd = null,
       minFirst = 0,
       maxFirst = double.infinity,
       minSecond = 0,
       maxSecond = double.infinity;

  /// Panel at the start or top.
  final Widget? first;

  /// Panel at the end or bottom.
  final Widget? second;

  /// All panels of [CResizablePanels.multi], in reading order.
  final List<CResizablePanel>? panels;

  /// Direction of layout and movement.
  final Axis axis;

  /// Starting share of usable space for the first panel.
  final double initialFraction;

  /// Controlled share of usable space, from zero to one.
  final double? fraction;

  /// Receives the new share after applying the size limits.
  final ValueChanged<double>? onChanged;

  /// Called with the share when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called with the share when a drag or another change is over. A good time
  /// to save it.
  final ValueChanged<double>? onChangeEnd;

  /// Receives the size of every panel in logical pixels, on each change.
  final ValueChanged<List<double>>? onSizesChanged;

  /// Like [onSizesChanged], but only when a change is over.
  final ValueChanged<List<double>>? onSizesChangeEnd;

  /// Minimum logical pixels for the first panel.
  final double minFirst;

  /// Maximum logical pixels for the first panel.
  final double maxFirst;

  /// Minimum logical pixels for the second panel.
  final double minSecond;

  /// Maximum logical pixels for the second panel. If both maximums together
  /// don't fill the space, the second panel takes the rest.
  final double maxSecond;

  /// Whether the dividers can be moved.
  final bool enabled;

  /// Draws your own handle in the middle of each divider.
  final Widget Function(BuildContext context, CPressState state)? handleBuilder;

  /// Accessible name of the dividers. `CLabels.resize` by default.
  final String? semanticLabel;

  /// Moves the panels from outside.
  final CResizablePanelsController? controller;

  /// Changes the look of these dividers only.
  final CResizablePanelsStyle? style;

  @override
  State<CResizablePanels> createState() => _PanelsState();
}

class _PanelsState extends State<CResizablePanels>
    with SingleTickerProviderStateMixin {
  /// From the sizes in [_from] to where the panels belong.
  late final _settle = AnimationController.unbounded(vsync: this, value: 1);
  List<double> _from = const [];

  /// What the panels want: pixels for those with an initial size, a share for
  /// the others.
  late List<double> _wanted;
  late List<bool> _collapsed;

  /// As laid out last, in pixels.
  List<double> _sizes = const [];
  double _space = 0;

  /// Where the current drag started.
  List<double>? _start;
  double _startedAt = 0;

  List<CResizablePanel> get _panels =>
      widget.panels ??
      [
        CResizablePanel(
          flex: widget.initialFraction,
          minSize: widget.minFirst,
          maxSize: widget.maxFirst,
          child: widget.first!,
        ),
        CResizablePanel(
          flex: 1 - widget.initialFraction,
          minSize: widget.minSecond,
          maxSize: widget.maxSecond,
          child: widget.second!,
        ),
      ];

  @override
  void initState() {
    super.initState();
    _initialize();
    _attach();
  }

  void _initialize() {
    _wanted = [for (final panel in _panels) panel.initialSize ?? panel.flex];
    _collapsed = [for (final panel in _panels) panel.initiallyCollapsed];
  }

  void _attach() {
    assert(
      widget.controller?._state == null,
      'Use one controller per CResizablePanels.',
    );
    widget.controller?._state = this;
  }

  @override
  void didUpdateWidget(CResizablePanels oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.panels;
    final now = widget.panels;
    if (before?.length != now?.length) {
      _initialize();
      _start = null;
      _settle.value = 1;
    } else if (before != null && now != null) {
      for (final (i, panel) in now.indexed) {
        // Pixels and shares can't be compared.
        if ((panel.initialSize == null) != (before[i].initialSize == null) ||
            panel.fixed && panel.initialSize != before[i].initialSize) {
          _wanted[i] = panel.initialSize ?? panel.flex;
        }
        if (!panel.collapsible) _collapsed[i] = false;
      }
    }
    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller?._state == this) {
        oldWidget.controller?._state = null;
      }
      _attach();
    }
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller?._state = null;
    _settle.dispose();
    super.dispose();
  }

  double _low(CResizablePanel panel) =>
      panel.fixed ? panel.initialSize! : panel.minSize;

  double _high(CResizablePanel panel) =>
      panel.fixed ? panel.initialSize! : panel.maxSize;

  /// Divides [space] by what the panels want and what their limits allow.
  List<double> _resolve(
    double space,
    List<CResizablePanel> panels,
    List<double> wanted,
  ) {
    final count = panels.length;
    final low = <double>[];
    final high = <double>[];
    for (final (i, panel) in panels.indexed) {
      low.add(_collapsed[i] ? panel.collapsedSize : _low(panel));
      high.add(_collapsed[i] ? panel.collapsedSize : _high(panel));
    }
    double sum(Iterable<double> values) => values.fold(0, (a, b) => a + b);
    final least = sum(low);
    // Too small for everyone, so everyone gives up the same part.
    if (least >= space) {
      final scale = least == 0 ? 0 : space / least;
      return [for (final size in low) size * scale];
    }

    final sizes = [
      for (var i = 0; i < count; i++)
        if (panels[i].initialSize == null)
          low[i]
        else
          wanted[i].clamp(low[i], high[i]),
    ];
    // Panels with a share divide what is left. One that meets a limit stays
    // there, and the others divide again.
    final open = {
      for (var i = 0; i < count; i++)
        if (panels[i].initialSize == null && !_collapsed[i]) i,
    };
    while (open.isNotEmpty) {
      final rest =
          space -
          sum([
            for (var i = 0; i < count; i++)
              if (!open.contains(i)) sizes[i],
          ]);
      final shares = sum([for (final i in open) wanted[i]]);
      var off = 0.0;
      for (final i in open) {
        final ideal = shares == 0
            ? rest / open.length
            : rest * wanted[i] / shares;
        sizes[i] = ideal.clamp(low[i], high[i]);
        off += sizes[i] - ideal;
      }
      if (off.abs() < .001) break;
      final stuck = [
        for (final i in open)
          if (off > 0 ? sizes[i] == low[i] : sizes[i] == high[i]) i,
      ];
      if (stuck.isEmpty) break;
      open.removeAll(stuck);
    }

    // Still too much: panels with a size in pixels give way, the last first.
    var extra = sum(sizes) - space;
    for (var i = count - 1; i >= 0 && extra > .001; i--) {
      final less = math.min(extra, sizes[i] - low[i]);
      sizes[i] -= less;
      extra -= less;
    }
    // Still too little: fill up to the limits, and then past them, because a
    // gap would be worse.
    for (final beyond in [false, true]) {
      for (var i = count - 1; i >= 0 && extra < -.001; i--) {
        if (_collapsed[i] || panels[i].fixed) continue;
        final more = beyond ? -extra : math.min(-extra, high[i] - sizes[i]);
        if (more <= 0) continue;
        sizes[i] += more;
        extra += more;
      }
    }
    return sizes;
  }

  /// The panels that the divider after panel [index] changes.
  (int, int)? _sides(int index, List<CResizablePanel> panels) {
    var before = index;
    while (before >= 0 && panels[before].fixed) {
      before--;
    }
    var after = index + 1;
    while (after < panels.length && panels[after].fixed) {
      after++;
    }
    return before < 0 || after >= panels.length ? null : (before, after);
  }

  /// Moves [by] pixels from the sizes in [start], as far as possible.
  List<double> _shift(
    List<double> start,
    int before,
    int after,
    double by, {
    required List<bool> collapsed,
  }) {
    final panels = _panels;
    final both = start[before] + start[after];

    (double, bool) limit(int i, int other, double wanted) {
      final panel = panels[i];
      final next = panels[other];
      final otherLow = next.collapsible ? next.collapsedSize : next.minSize;
      if (panel.collapsible &&
          wanted < (panel.minSize + panel.collapsedSize) / 2 &&
          both - panel.collapsedSize <= next.maxSize) {
        return (panel.collapsedSize, true);
      }
      final low = math.max(panel.minSize, both - next.maxSize);
      final high = math.min(panel.maxSize, both - otherLow);
      return (wanted.clamp(math.min(low, high), high), false);
    }

    final sizes = [...start];
    var (first, closedFirst) = limit(before, after, start[before] + by);
    var (second, closedSecond) = (both - first, false);
    if (!closedFirst) {
      (second, closedSecond) = limit(after, before, both - first);
      first = both - second;
    }
    if (first < 0 || second < 0) return start;
    sizes[before] = first;
    sizes[after] = second;
    collapsed[before] = closedFirst;
    collapsed[after] = closedSecond;
    return sizes;
  }

  /// Takes over new [sizes]. Returns whether anything is different.
  bool _apply(List<double> sizes, List<bool> collapsed, {bool settle = false}) {
    final snapped = !listEquals(collapsed, _collapsed);
    var moved = snapped;
    for (final (i, size) in sizes.indexed) {
      if ((size - _sizes[i]).abs() > .01) moved = true;
    }
    if (!moved) return false;
    if (snapped) CTheme.of(context).haptics.play(CHaptic.selection);
    final panels = _panels;
    if (widget.fraction == null) {
      if (settle || snapped) _animate();
      setState(() {
        for (final (i, panel) in panels.indexed) {
          // A collapsed panel remembers the size to come back to.
          if (panel.fixed || panel.initialSize == null || collapsed[i]) {
            continue;
          }
          _wanted[i] = sizes[i];
        }
        // Shares stay on the same scale, so that they also fit the share of a
        // collapsed panel.
        final open = [
          for (final (i, panel) in panels.indexed)
            if (panel.initialSize == null && !collapsed[i]) i,
        ];
        final shares = open.fold<double>(0, (sum, i) => sum + _wanted[i]);
        final pixels = open.fold<double>(0, (sum, i) => sum + sizes[i]);
        if (pixels > 0) {
          final scale = shares == 0 ? 1 / pixels : shares / pixels;
          for (final i in open) {
            _wanted[i] = sizes[i] * scale;
          }
        }
        _collapsed = collapsed;
      });
    }
    // The next key or drag event may come before the next frame.
    if (widget.fraction == null) _sizes = sizes;
    if (panels.length == 2 && widget.panels == null) {
      widget.onChanged?.call(_share(sizes));
    } else {
      widget.onSizesChanged?.call(List.unmodifiable(sizes));
    }
    return true;
  }

  double _share(List<double> sizes) =>
      _space == 0 ? 0 : (sizes.first / _space).clamp(0.0, 1.0);

  void _animate() {
    _from = _shown;
    _settle
      ..value = 0
      ..springTo(context, 1, spring: CSpring.move);
  }

  /// What is on the screen, which can be on the way to [_sizes].
  List<double> get _shown {
    final t = _settle.value;
    if (t == 1 || _from.length != _sizes.length) return _sizes;
    // They always have to add up, so nothing may overshoot.
    final at = t.clamp(0.0, 1.0);
    return [
      for (final (i, size) in _sizes.indexed) _from[i] + (size - _from[i]) * at,
    ];
  }

  void _ended([List<double>? sizes]) {
    final now = sizes ?? _sizes;
    if (widget.panels == null) {
      widget.onChangeEnd?.call(_share(now));
    } else {
      widget.onSizesChangeEnd?.call(List.unmodifiable(now));
    }
  }

  void _move(int before, int after, double by, {bool settle = false}) {
    final collapsed = [..._collapsed];
    final sizes = _shift(
      _sizes,
      before,
      after,
      _step(before, after, by),
      collapsed: collapsed,
    );
    if (_apply(sizes, collapsed, settle: settle)) _ended(sizes);
  }

  /// [by], or enough to open or close a collapsible panel at its minimum.
  double _step(int before, int after, double by) {
    var way = by;
    for (final (i, sign) in [(before, 1), (after, -1)]) {
      final panel = _panels[i];
      if (_collapsed[i] && by * sign > 0) {
        way = sign * math.max(by.abs(), panel.minSize - panel.collapsedSize);
      } else if (panel.collapsible &&
          !_collapsed[i] &&
          by * sign < 0 &&
          _sizes[i] <= panel.minSize + .01) {
        way = -sign * math.max(by.abs(), panel.minSize - panel.collapsedSize);
      }
    }
    return way;
  }

  void _drag(int before, int after, double moved) {
    final start = _start;
    if (start == null) return;
    final collapsed = [..._collapsed];
    final sizes = _shift(
      start,
      before,
      after,
      moved - _startedAt,
      collapsed: collapsed,
    );
    _dragged = moved;
    _latest = sizes;
    if (!_apply(sizes, collapsed) || widget.fraction != null) return;
    // Dragged shut, so it comes back at the size from before the drag.
    for (final i in [before, after]) {
      if (_collapsed[i] && _panels[i].initialSize != null) {
        _wanted[i] = math.max(start[i], _panels[i].minSize);
      }
    }
  }

  /// Where the drag got to, which a parent may not have built yet.
  List<double>? _latest;

  double _dragged = 0;

  void _setCollapsed(int index, {required bool collapsed}) {
    final panels = _panels;
    if (!panels[index].collapsible || _collapsed[index] == collapsed) return;
    final next = [..._collapsed]..[index] = collapsed;
    _change(_wanted, next);
  }

  void _resize(int index, double pixels) {
    final panels = _panels;
    if (panels[index].fixed || _sizes.isEmpty) return;
    // Takes from the panel after it, or from the one before the last.
    final sides =
        (index < panels.length - 1 ? _sides(index, panels) : null) ??
        (index > 0 ? _sides(index - 1, panels) : null);
    if (sides == null) return;
    final (before, after) = sides;
    final by = pixels - _sizes[index];
    _move(before, after, index == before ? by : -by, settle: true);
  }

  void _reset() => _change(
    [for (final panel in _panels) panel.initialSize ?? panel.flex],
    [for (final panel in _panels) panel.initiallyCollapsed],
  );

  /// Lets the panels find their sizes again.
  void _change(List<double> wanted, List<bool> collapsed) {
    if (_sizes.isEmpty) {
      setState(() {
        _wanted = [...wanted];
        _collapsed = collapsed;
      });
      return;
    }
    final before = _collapsed;
    _collapsed = collapsed;
    final sizes = _resolve(_space, _panels, wanted);
    _collapsed = before;
    final kept = [...wanted];
    if (!_apply(sizes, collapsed, settle: true)) return;
    if (widget.fraction == null) _wanted = kept;
    _ended(sizes);
  }

  @override
  Widget build(BuildContext context) {
    final style = CTheme.of(context).style(
      const CResizablePanelsStyle(
        handle: .new(
          background: .border,
          radius: .full,
          hovered: .new(background: .muted),
          focused: .new(background: .accent),
          pressed: .new(background: .accent),
        ),
        gripWidth: 16,
        handleLength: 36,
        handleThickness: 3,
        dividerThickness: 1,
      ),
      widget.style,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final panels = _panels;
        if (panels.isEmpty) return const SizedBox.shrink();
        final horizontal = widget.axis == Axis.horizontal;
        final length = horizontal ? box.maxWidth : box.maxHeight;
        assert(length.isFinite, 'Give CResizablePanels a bounded main axis.');
        final gaps = panels.length - 1;
        final grip = gaps == 0
            ? 0.0
            : math.min(style.gripWidth!, length / gaps);
        final space = math.max<double>(0, length - grip * gaps);
        final fraction = widget.fraction;
        final sizes = _resolve(
          space,
          panels,
          fraction == null ? _wanted : [fraction, 1 - fraction],
        );
        if (_start != null && (space - _space).abs() > .01) {
          // The space changed under the finger. Go on from here.
          _start = sizes;
          _startedAt = _dragged;
        }
        _space = space;
        _sizes = sizes;
        return AnimatedBuilder(
          animation: _settle,
          builder: (context, _) => _layout(
            context,
            style,
            horizontal: horizontal,
            grip: grip,
            length: length,
          ),
        );
      },
    );
  }

  Widget _layout(
    BuildContext context,
    CResizablePanelsStyle style, {
    required bool horizontal,
    required double grip,
    required double length,
  }) {
    final panels = _panels;
    final shown = _shown;
    // A thin divider is still easy to hit.
    final hit = math.min<double>(math.max(grip, 24), length);
    Widget place(double at, double extent, Widget child, Key key) =>
        PositionedDirectional(
          key: key,
          start: horizontal ? at : 0,
          end: horizontal ? null : 0,
          top: horizontal ? 0 : at,
          bottom: horizontal ? 0 : null,
          width: horizontal ? extent : null,
          height: horizontal ? null : extent,
          child: child,
        );

    final content = <Widget>[];
    final handles = <Widget>[];
    var at = 0.0;
    for (final (i, panel) in panels.indexed) {
      final size = math.max<double>(0, shown[i]);
      final hidden = _collapsed[i] && panel.collapsedSize == 0;
      // Content is cut off while a panel closes, not squeezed.
      final least = panel.collapsible && panel.collapsedSize == 0
          ? math.max(size, math.min(panel.minSize, _space))
          : size;
      content.add(
        place(
          at,
          size,
          ClipRect(
            clipBehavior: least > size ? Clip.hardEdge : Clip.none,
            child: OverflowBox(
              alignment: AlignmentDirectional.topStart,
              minWidth: horizontal ? least : null,
              maxWidth: horizontal ? least : null,
              minHeight: horizontal ? null : least,
              maxHeight: horizontal ? null : least,
              child: ExcludeFocus(
                excluding: hidden,
                child: ExcludeSemantics(
                  excluding: hidden,
                  child: TickerMode(enabled: !hidden, child: panel.child),
                ),
              ),
            ),
          ),
          ValueKey(i),
        ),
      );
      at += size;
      if (i == panels.length - 1) break;
      final center = at + grip / 2;
      handles.add(
        place(
          (center - hit / 2).clamp(0, math.max(0, length - hit)).toDouble(),
          hit,
          _handle(context, i, style, horizontal: horizontal),
          ValueKey('handle $i'),
        ),
      );
      at += grip;
    }
    return SizedBox(
      width: horizontal ? length : null,
      height: horizontal ? null : length,
      child: Stack(fit: StackFit.expand, children: [...content, ...handles]),
    );
  }

  Widget _handle(
    BuildContext context,
    int index,
    CResizablePanelsStyle style, {
    required bool horizontal,
  }) {
    final panels = _panels;
    final sides = _sides(index, panels);
    final enabled = widget.enabled && sides != null;
    final (before, after) = sides ?? (index, index + 1);

    String percent(double size) =>
        '${_space == 0 ? 0 : (size / _space * 100).round()}%';
    // What a step leads to, or null at the limit.
    String? stepped(double by) {
      if (!enabled) return null;
      final sizes = _shift(
        _sizes,
        before,
        after,
        _step(before, after, by),
        collapsed: [..._collapsed],
      );
      if ((sizes[before] - _sizes[before]).abs() < .01) return null;
      return percent(sizes[before]);
    }

    Size along(double thickness, double length) =>
        horizontal ? Size(thickness, length) : Size(length, thickness);

    return ResizeHandle(
      axis: widget.axis,
      enabled: enabled,
      label: widget.semanticLabel ?? CLabels.of(context).resize,
      value: percent(_sizes[before]),
      larger: stepped(ResizeHandle.step),
      smaller: stepped(-ResizeHandle.step),
      onStart: () {
        _settle.value = 1;
        _start = _sizes;
        _startedAt = _dragged = 0;
        _latest = null;
        if (widget.panels == null) widget.onChangeStart?.call(_share(_sizes));
      },
      onDrag: (moved) => _drag(before, after, moved),
      onEnd: () {
        _start = null;
        _ended(_latest);
        _latest = null;
      },
      onStep: (by) => _move(before, after, by),
      onLimit: (end) => _move(before, after, end ? _space : -_space),
      onReset: _reset,
      builder: (context, state) => Stack(
        alignment: Alignment.center,
        children: [
          if (style.divider case final divider?)
            SizedBox.fromSize(
              size: along(style.dividerThickness!, double.infinity),
              child: CSurface(
                style: divider,
                state: enabled ? state : CPressState.idle,
                ring: false,
                child: const SizedBox.expand(),
              ),
            ),
          if (widget.handleBuilder case final builder?)
            builder(context, state)
          else if (enabled && style.handleLength! > 0)
            CSurface(
              state: state,
              style: CPartStyle.merge(
                CPartStyle(
                  size: along(style.handleThickness!, style.handleLength!),
                ),
                style.handle,
              )!,
            ),
        ],
      ),
    );
  }
}
