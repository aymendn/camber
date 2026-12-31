import 'dart:math' as math;

import 'package:camber/src/components/drawer.dart' show drawerSideOf;
import 'package:camber/src/components/navigation_bar.dart';
import 'package:camber/src/components/tooltip.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/expand.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/popup.dart' show CSide;
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/resize_handle.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

/// The look of a [CSidebar].
@immutable
class CSidebarStyle extends CStyle<CSidebarStyle> {
  /// Creates a partial style.
  const new({
    this.panel,
    this.item,
    this.badge,
    this.dotBadge,
    this.group,
    this.separator,
    this.width,
    this.collapsedWidth,
    this.minWidth,
    this.maxWidth,
    this.iconSize,
    this.itemHeight,
  });

  /// The sidebar itself.
  final CPartStyle? panel;

  /// Each destination. It is `selected` while its page is open.
  final CPartStyle? item;

  /// The count at the end of a destination.
  final CPartStyle? badge;

  /// The dot of a destination without a count, and of every badge while only
  /// icons are visible.
  final CPartStyle? dotBadge;

  /// The font and color of the title of a group.
  final TextStyle? group;

  /// The line between the sidebar and the page.
  final CColor? separator;

  /// The usual width.
  final double? width;

  /// The width while only icons are visible. The icons stay in the middle.
  final double? collapsedWidth;

  /// The smallest width of a [CSidebar.resizable] sidebar.
  final double? minWidth;

  /// The largest width of a [CSidebar.resizable] sidebar.
  final double? maxWidth;

  /// The size of icons.
  final double? iconSize;

  /// The height of each destination, before the density of the theme.
  final double? itemHeight;

  @override
  CSidebarStyle merge(CSidebarStyle closer) => CSidebarStyle(
    panel: CPartStyle.merge(panel, closer.panel),
    item: CPartStyle.merge(item, closer.item),
    badge: CPartStyle.merge(badge, closer.badge),
    dotBadge: CPartStyle.merge(dotBadge, closer.dotBadge),
    group: group?.merge(closer.group) ?? closer.group,
    separator: closer.separator ?? separator,
    width: closer.width ?? width,
    collapsedWidth: closer.collapsedWidth ?? collapsedWidth,
    minWidth: closer.minWidth ?? minWidth,
    maxWidth: closer.maxWidth ?? maxWidth,
    iconSize: closer.iconSize ?? iconSize,
    itemHeight: closer.itemHeight ?? itemHeight,
  );

  @override
  List<Object?> get props => [
    panel,
    item,
    badge,
    dotBadge,
    group,
    separator,
    width,
    collapsedWidth,
    minWidth,
    maxWidth,
    iconSize,
    itemHeight,
  ];
}

/// Some destinations of a [CSidebar] that belong together.
@immutable
class CSidebarGroup<T extends Object> {
  /// Creates a group.
  const new(
    this.destinations, {
    this.title,
    this.expandable = false,
    this.initiallyOpen = true,
    this.open,
    this.onOpenChanged,
  }) : assert(!expandable || title != null, 'Give it a title to press.');

  /// The pages.
  final List<CDestination<T>> destinations;

  /// What they have in common.
  final String? title;

  /// Whether pressing the title hides the destinations.
  final bool expandable;

  /// Whether an [expandable] group starts open.
  final bool initiallyOpen;

  /// Whether an [expandable] group is open, if you keep track of it. Null lets
  /// the sidebar do that.
  final bool? open;

  /// Called when the title is pressed, with whether the group should be open.
  final ValueChanged<bool>? onOpenChanged;
}

/// The navigation of an app on large screens, at the side of its pages.
///
/// ```dart
/// Row(
///   children: [
///     CSidebar(
///       value: page,
///       onChanged: open,
///       header: const Logo(),
///       groups: const [
///         CSidebarGroup([
///           CDestination('Home', value: 'home', icon: homeIcon),
///           CDestination('Orders', value: 'orders', icon: boxIcon, badge: 3),
///         ]),
///       ],
///     ),
///     Expanded(child: pages[page]!),
///   ],
/// )
/// ```
///
/// [collapsed] leaves only the icons, and [onCollapsedChanged] adds a button
/// for it. With [resizable], the edge can be dragged. On phones, show the same
/// sidebar with `CDrawer.show`, or use a `CNavigationBar`.
class CSidebar<T extends Object> extends StatefulWidget {
  /// Creates a sidebar.
  const new({
    required this.value,
    required this.onChanged,
    required this.groups,
    this.header,
    this.footer,
    this.collapsedHeader,
    this.collapsedFooter,
    this.collapsed = false,
    this.onCollapsedChanged,
    this.width,
    this.collapsedWidth,
    this.resizable = false,
    this.onWidthChanged,
    this.side = CSide.start,
    this.style,
    super.key,
  }) : assert(
         side == CSide.start || side == CSide.end,
         'A sidebar is at the start or the end.',
       );

  /// The open page, or null if it is not in the sidebar.
  final T? value;

  /// Called with the page to open.
  final ValueChanged<T> onChanged;

  /// The pages.
  final List<CSidebarGroup<T>> groups;

  /// Stays at the top, such as a logo.
  final Widget? header;

  /// Stays at the bottom, such as the user.
  final Widget? footer;

  /// Replaces [header] while [collapsed]. Without it, the start of [header]
  /// stays visible.
  final Widget? collapsedHeader;

  /// Replaces [footer] while [collapsed]. Without it, the start of [footer]
  /// stays visible.
  final Widget? collapsedFooter;

  /// Whether only the icons are visible. Labels become tooltips.
  final bool collapsed;

  /// Adds a button at the bottom that collapses and expands the sidebar, and is
  /// called with what [collapsed] should be. A [resizable] sidebar also
  /// collapses when dragged far below its smallest width.
  final ValueChanged<bool>? onCollapsedChanged;

  /// The usual width. 248 by default. While [resizable], where it starts.
  final double? width;

  /// The width while [collapsed]. 64 by default.
  final double? collapsedWidth;

  /// Whether the edge can be dragged to change the width, between `minWidth`
  /// and `maxWidth` of the style. Pressing it twice brings back the usual
  /// width.
  final bool resizable;

  /// Called with the new width while a [resizable] sidebar changes. Pass it
  /// back as [width] to remember it.
  final ValueChanged<double>? onWidthChanged;

  /// The side of the page it is on, `.start` or `.end`.
  final CSide side;

  /// Changes the look of this sidebar only.
  final CSidebarStyle? style;

  @override
  State<CSidebar<T>> createState() => _CSidebarState<T>();
}

class _CSidebarState<T extends Object> extends State<CSidebar<T>> {
  /// The width after dragging, until the widget gets a new one.
  double? _width;
  double _startWidth = 0;

  @override
  void didUpdateWidget(CSidebar<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.width != oldWidget.width || !widget.resizable) _width = null;
  }

  void _setWidth(double width, double now) {
    if ((width - now).abs() < .01) return;
    setState(() => _width = width);
    widget.onWidthChanged?.call(width);
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CSidebarStyle(
        panel: const .new(background: .surface, foreground: .foreground),
        item: .new(
          radius: .md,
          padding: const .symmetric(horizontal: 10),
          text: theme.text.sm.medium,
          selected: const .new(background: .neutral),
        ),
        badge: .new(foreground: .muted, text: theme.text.xs.semibold),
        dotBadge: const .new(
          background: .danger,
          radius: .full,
          size: Size.square(8),
        ),
        group: theme.text.xs.medium.copyWith(color: theme.colors.muted),
        separator: .separator,
        width: 248,
        collapsedWidth: 64,
        minWidth: 180,
        maxWidth: 400,
        iconSize: 20,
        itemHeight: 40,
      ),
      widget.style,
      const [],
      CSidebarStyle(width: widget.width, collapsedWidth: widget.collapsedWidth),
    );
    final least = style.minWidth!;
    final most = math.max(least, style.maxWidth!);
    final usual = style.width!;
    final full = widget.resizable
        ? (_width ?? usual).clamp(least, most)
        : usual;
    final drawer = drawerSideOf(context);
    final side = drawer ?? widget.side;
    return CSpringBuilder(
      target: widget.collapsed ? 0 : 1,
      spring: CSpring.move,
      builder: (context, value, _) => _frame(
        context,
        style,
        _Shape(
          open: value.clamp(0.0, 1.0),
          collapsed: widget.collapsed,
          full: full,
          small: math.min(style.collapsedWidth!, full),
          icon: style.iconSize!,
          padding: (style.item!.padding ?? EdgeInsets.zero).resolve(
            Directionality.of(context),
          ),
          rtl: Directionality.of(context) == TextDirection.rtl,
          side: side,
        ),
        drawer: drawer != null,
        least: least,
        most: most,
        usual: usual.clamp(least, most),
      ),
    );
  }

  Widget _frame(
    BuildContext context,
    CSidebarStyle style,
    _Shape shape, {
    required bool drawer,
    required double least,
    required double most,
    required double usual,
  }) {
    final margin = shape.margin;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.header != null || widget.collapsedHeader != null)
          Padding(
            padding: EdgeInsets.fromLTRB(margin, 16, margin, 8),
            child: _Swap(
              shape: shape,
              small: widget.collapsedHeader,
              child: widget.header,
            ),
          ),
        Expanded(
          child: ListView(
            primary: false,
            padding: EdgeInsets.symmetric(horizontal: margin, vertical: 8),
            children: [
              for (final (index, group) in widget.groups.indexed)
                Padding(
                  // Stays open when another group appears above it.
                  key: ValueKey((
                    group.title,
                    widget.groups
                        .take(index)
                        .where((other) => other.title == group.title)
                        .length,
                  )),
                  padding: EdgeInsets.only(top: index == 0 ? 0 : 16),
                  child: _Group<T>(
                    group: group,
                    value: widget.value,
                    onChanged: widget.onChanged,
                    style: style,
                    shape: shape,
                  ),
                ),
            ],
          ),
        ),
        if (widget.onCollapsedChanged case final onCollapsedChanged?)
          Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              0,
              margin,
              widget.footer == null && widget.collapsedFooter == null ? 12 : 4,
            ),
            child: _toggle(context, style, shape, onCollapsedChanged),
          ),
        if (widget.footer != null || widget.collapsedFooter != null)
          Padding(
            padding: EdgeInsets.fromLTRB(margin, 8, margin, 16),
            child: _Swap(
              shape: shape,
              small: widget.collapsedFooter,
              child: widget.footer,
            ),
          ),
      ],
    );

    final start = shape.side == CSide.start;
    final line = BorderSide(
      color: style.separator!.or(.separator).of(context),
      width: 0,
    );
    Widget panel = CSurface(
      style: style.panel!,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        // A drawer has a shadow already.
        decoration: drawer
            ? const BoxDecoration()
            : BoxDecoration(
                border: BorderDirectional(
                  start: start ? BorderSide.none : line,
                  end: start ? line : BorderSide.none,
                ),
              ),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: SafeArea(left: false, right: false, child: body),
        ),
      ),
    );
    var width = shape.width;
    if (drawer) {
      final insets = MediaQuery.paddingOf(context);
      final notch = start != shape.rtl ? insets.left : insets.right;
      panel = CSurface(
        style: CPartStyle(background: style.panel!.background),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: start ? notch : 0,
            end: start ? 0 : notch,
          ),
          child: panel,
        ),
      );
      // Always leaves a part of the page to press.
      width = math.min(
        width + notch,
        math.max(0, MediaQuery.sizeOf(context).width - 48),
      );
    }
    final resizable = widget.resizable && !widget.collapsed && !drawer;
    return SizedBox(
      width: width,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          panel,
          if (resizable)
            PositionedDirectional(
              top: 0,
              bottom: 0,
              start: start ? null : 0,
              end: start ? 0 : null,
              width: 8,
              child: _edge(
                context,
                shape,
                least: least,
                most: most,
                usual: usual,
              ),
            ),
        ],
      ),
    );
  }

  /// The edge to drag. It keeps the direction of the page: at the end side,
  /// moving forward makes the sidebar smaller.
  Widget _edge(
    BuildContext context,
    _Shape shape, {
    required double least,
    required double most,
    required double usual,
  }) {
    final now = shape.full;
    final start = shape.side == CSide.start;
    final sign = start ? 1 : -1;
    void step(double by) =>
        _setWidth((now + by * sign).clamp(least, most), now);
    String? stepped(double by) {
      final next = (now + by * sign).clamp(least, most);
      return next == now ? null : '${next.round()}';
    }

    return ResizeHandle(
      axis: Axis.horizontal,
      enabled: true,
      label: CLabels.of(context).resize,
      value: '${now.round()}',
      larger: stepped(ResizeHandle.step),
      smaller: stepped(-ResizeHandle.step),
      onStart: () => _startWidth = now,
      onDrag: (moved) {
        final wanted = _startWidth + moved * sign;
        final collapse = widget.onCollapsedChanged;
        if (collapse != null && wanted < (least + shape.small) / 2) {
          // Comes back at the width from before.
          _setWidth(_startWidth, now);
          collapse(true);
        } else {
          _setWidth(wanted.clamp(least, most), now);
        }
      },
      onEnd: () {},
      onStep: step,
      onLimit: (end) => _setWidth(end == start ? most : least, now),
      onReset: () => _setWidth(usual, now),
      builder: (context, state) => Align(
        alignment: start
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: ColoredBox(
          color: CColor.accent
              .withOpacity(
                math
                    .max(state.press, math.max(state.focus, state.hover * .5))
                    .clamp(0, 1),
              )
              .of(context),
          child: const SizedBox(width: 2, height: double.infinity),
        ),
      ),
    );
  }

  Widget _toggle(
    BuildContext context,
    CSidebarStyle style,
    _Shape shape,
    ValueChanged<bool> onCollapsedChanged,
  ) {
    final labels = CLabels.of(context);
    final label = widget.collapsed ? labels.expand : labels.collapse;
    // Points to where the edge goes.
    final forward = (shape.side == CSide.start) == shape.rtl ? -1 : 1;
    return _tooltip(
      label,
      shape,
      CPressable(
        onPressed: () => onCollapsedChanged(!widget.collapsed),
        semanticLabel: label,
        builder: (context, state) => ExcludeSemantics(
          child: CSurface(
            style: withoutPadding(style.item!),
            state: state,
            child: _Row(
              shape: shape,
              style: style,
              icon: Transform.rotate(
                angle: (shape.open * 2 - 1) * math.pi / 2 * forward,
                child: GlyphIcon(
                  Glyph.chevron,
                  size: style.iconSize,
                  color: CTheme.of(context).colors.muted,
                ),
              ),
              label: labels.collapse,
            ),
          ),
        ),
      ),
    );
  }
}

/// The name of something that only shows its icon.
Widget _tooltip(String label, _Shape shape, Widget child) => shape.collapsed
    ? CTooltip(
        label,
        side: shape.side == CSide.start ? CSide.end : CSide.start,
        excludeFromSemantics: true,
        child: child,
      )
    : child;

/// Where everything is while a sidebar is somewhere between open and
/// collapsed.
@immutable
class _Shape {
  const new({
    required this.open,
    required this.collapsed,
    required this.full,
    required this.small,
    required this.icon,
    required this.padding,
    required this.rtl,
    required this.side,
  });

  /// How far the sidebar is open, from 0 to 1.
  final double open;
  final bool collapsed;

  /// The widths while open and while collapsed.
  final double full;
  final double small;
  final double icon;

  /// Inside of an item, while open.
  final EdgeInsets padding;
  final bool rtl;
  final CSide side;

  static const _margin = 12.0;

  double get width => _mix(small, full);

  /// Between the sidebar and its items. Smaller when there is no room for it
  /// next to an icon.
  double get margin => _mix(_smallMargin, _margin);

  double get _smallMargin =>
      ((small - icon) / 2 - 8).clamp(math.min(4, small / 4), _margin);

  /// Before the icon, which ends up in the middle.
  double get before => _mix(
    math.max(0, (small - icon) / 2 - _smallMargin),
    rtl ? padding.right : padding.left,
  );

  double get after => rtl ? padding.left : padding.right;

  /// How wide items are laid out: as if the sidebar was open, so that nothing
  /// moves or wraps.
  double get inner => math.max(0, full - _margin * 2);

  double _mix(double small, double full) => small + (full - small) * open;

  /// Cuts [child] off at the edge instead of squeezing it.
  Widget cut(Widget child) => ClipRect(
    child: OverflowBox(
      fit: OverflowBoxFit.deferToChild,
      alignment: AlignmentDirectional.centerStart,
      minWidth: inner,
      maxWidth: inner,
      child: child,
    ),
  );
}

/// Fades between two versions of the header or footer.
class _Swap extends StatelessWidget {
  const new({required this.shape, required this.small, required this.child});

  final _Shape shape;
  final Widget? small;
  final Widget? child;

  Widget _fade(Widget child, double opacity, {required bool hidden}) =>
      IgnorePointer(
        ignoring: hidden,
        child: Opacity(opacity: opacity, child: child),
      );

  @override
  Widget build(BuildContext context) {
    final small = this.small;
    // Cut off, so its widgets can't be reached in a way that makes sense.
    final full = ExcludeFocus(
      excluding: shape.collapsed,
      child: ExcludeSemantics(
        excluding: shape.collapsed,
        child: shape.cut(child ?? const SizedBox.shrink()),
      ),
    );
    if (small == null) return full;
    return Stack(
      alignment: Alignment.center,
      children: [
        _fade(full, (shape.open * 2 - 1).clamp(0, 1), hidden: shape.collapsed),
        _fade(
          ExcludeFocus(
            excluding: !shape.collapsed,
            child: ExcludeSemantics(excluding: !shape.collapsed, child: small),
          ),
          (1 - shape.open * 2).clamp(0, 1),
          hidden: !shape.collapsed,
        ),
      ],
    );
  }
}

/// An icon that stays in place, with a label that is cut off.
class _Row extends StatelessWidget {
  const new({
    required this.shape,
    required this.style,
    required this.icon,
    required this.label,
    this.badge,
  });

  final _Shape shape;
  final CSidebarStyle style;
  final Widget icon;
  final String label;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final padding = shape.padding;
    final badge = this.badge;
    final dot = CSurface(style: style.dotBadge!);
    return shape.cut(
      Container(
        constraints: BoxConstraints(
          minHeight: CTheme.of(context).scaled(style.itemHeight!),
        ),
        padding: EdgeInsetsDirectional.only(
          start: shape.before,
          end: shape.after,
          top: padding.top,
          bottom: padding.bottom,
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconTheme.merge(
                  data: IconThemeData(size: style.iconSize),
                  child: icon,
                ),
                if (badge != null && shape.open < 1)
                  PositionedDirectional(
                    top: -2,
                    end: -2,
                    child: Opacity(opacity: 1 - shape.open, child: dot),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Opacity(
                opacity: shape.open,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (badge != null)
              Opacity(
                opacity: shape.open,
                child: badge == 0
                    ? dot
                    : CSurface(
                        style: style.badge!,
                        child: Text(CLabels.of(context).formatNumber(badge)),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Group<T extends Object> extends StatefulWidget {
  const new({
    required this.group,
    required this.value,
    required this.onChanged,
    required this.style,
    required this.shape,
  });

  final CSidebarGroup<T> group;
  final T? value;
  final ValueChanged<T> onChanged;
  final CSidebarStyle style;
  final _Shape shape;

  @override
  State<_Group<T>> createState() => _GroupState<T>();
}

class _GroupState<T extends Object> extends State<_Group<T>> {
  late bool _own = widget.group.initiallyOpen;

  bool get _open => widget.group.open ?? _own;

  void _toggle() {
    final next = !_open;
    if (widget.group.open == null) setState(() => _own = next);
    widget.group.onOpenChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final title = group.title;
    final shape = widget.shape;
    final items = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 2,
      children: [
        for (final destination in group.destinations)
          _item(context, destination),
      ],
    );
    if (title == null) return items;

    Widget heading({bool pressable = false}) => shape.cut(
      Padding(
        padding: EdgeInsets.fromLTRB(
          shape.padding.left,
          4,
          shape.padding.right,
          6,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: widget.style.group,
              ),
            ),
            if (pressable)
              CSpringBuilder(
                target: _open ? 0 : -1,
                builder: (context, value, child) => Transform.rotate(
                  angle: value * math.pi / 2 * (shape.rtl ? -1 : 1),
                  child: child,
                ),
                child: GlyphIcon(
                  Glyph.chevron,
                  size: 14,
                  color:
                      widget.style.group!.color ??
                      CTheme.of(context).colors.muted,
                ),
              ),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The title leaves together with the labels.
        ExcludeFocus(
          excluding: shape.collapsed,
          child: ExcludeSemantics(
            excluding: shape.collapsed,
            child: ClipRect(
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: shape.open,
                child: Opacity(
                  opacity: shape.open,
                  child: !group.expandable
                      ? Semantics(header: true, child: heading())
                      : MergeSemantics(
                          child: Semantics(
                            expanded: _open,
                            child: CPressable(
                              onPressed: _toggle,
                              builder: (context, state) => CSurface(
                                style: const .new(radius: .sm),
                                state: state,
                                child: heading(pressable: true),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
        if (group.expandable)
          Expand(open: _open || shape.collapsed, child: items)
        else
          items,
      ],
    );
  }

  Widget _item(BuildContext context, CDestination<T> destination) {
    final style = widget.style;
    final labels = CLabels.of(context);
    final selected = destination.value == widget.value;
    final badge = destination.badge;
    return _tooltip(
      destination.label,
      widget.shape,
      MergeSemantics(
        child: Semantics(
          selected: selected,
          child: CPressable(
            selected: selected,
            onPressed: () => widget.onChanged(destination.value),
            semanticLabel:
                destination.semanticLabel ??
                switch (badge) {
                  null => destination.label,
                  0 => '${destination.label}, ${labels.newItems}',
                  _ => '${destination.label}, ${labels.formatNumber(badge)}',
                },
            builder: (context, state) => ExcludeSemantics(
              child: CSurface(
                style: withoutPadding(style.item!),
                state: state,
                child: _Row(
                  shape: widget.shape,
                  style: style,
                  icon: selected
                      ? destination.selectedIcon ?? destination.icon
                      : destination.icon,
                  label: destination.label,
                  badge: badge,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
