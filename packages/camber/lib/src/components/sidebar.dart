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
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CSidebar].
@immutable
class CSidebarStyle extends CStyle<CSidebarStyle> {
  /// Creates a partial style.
  const new({
    this.panel,
    this.item,
    this.badge,
    this.group,
    this.width,
    this.collapsedWidth,
  });

  /// The sidebar itself.
  final CPartStyle? panel;

  /// Each destination. It is `selected` while its page is open.
  final CPartStyle? item;

  /// The count at the end of a destination.
  final CPartStyle? badge;

  /// The font of the title of a group.
  final TextStyle? group;

  /// The usual width.
  final double? width;

  /// The width while only icons are visible.
  final double? collapsedWidth;

  @override
  CSidebarStyle merge(CSidebarStyle closer) => CSidebarStyle(
    panel: CPartStyle.merge(panel, closer.panel),
    item: CPartStyle.merge(item, closer.item),
    badge: CPartStyle.merge(badge, closer.badge),
    group: group?.merge(closer.group) ?? closer.group,
    width: closer.width ?? width,
    collapsedWidth: closer.collapsedWidth ?? collapsedWidth,
  );

  @override
  List<Object?> get props => [panel, item, badge, group, width, collapsedWidth];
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
  }) : assert(!expandable || title != null, 'Give it a title to press.');

  /// The pages.
  final List<CDestination<T>> destinations;

  /// What they have in common.
  final String? title;

  /// Whether pressing the title hides the destinations.
  final bool expandable;

  /// Whether an [expandable] group starts open.
  final bool initiallyOpen;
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
/// [collapsed] leaves only the icons. On phones, show the same sidebar with
/// `CDrawer.show`, or use a `CNavigationBar`.
class CSidebar<T extends Object> extends StatelessWidget {
  /// Creates a sidebar.
  const new({
    required this.value,
    required this.onChanged,
    required this.groups,
    this.header,
    this.footer,
    this.collapsed = false,
    this.style,
    super.key,
  });

  /// The open page.
  final T value;

  /// Called with the page to open.
  final ValueChanged<T> onChanged;

  /// The pages.
  final List<CSidebarGroup<T>> groups;

  /// Stays at the top, such as a logo.
  final Widget? header;

  /// Stays at the bottom, such as the user.
  final Widget? footer;

  /// Whether only the icons are visible. Labels become tooltips.
  final bool collapsed;

  /// Changes the look of this sidebar only.
  final CSidebarStyle? style;

  static const _margin = 12.0;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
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
        group: theme.text.xs.medium,
        width: 248,
        // The icons stay where they are.
        collapsedWidth: 64,
      ),
      this.style,
    );
    final full = style.width!;
    return CSpringBuilder(
      target: collapsed ? 0 : 1,
      spring: CSpring.move,
      builder: (context, value, _) {
        final open = value.clamp(0.0, 1.0);
        final width =
            style.collapsedWidth! + (full - style.collapsedWidth!) * open;

        // Laid out as wide as it gets, so that nothing moves or wraps.
        Widget cut(Widget child) => ClipRect(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            primary: false,
            child: SizedBox(width: full - _margin * 2, child: child),
          ),
        );

        final body = SafeArea(
          right: false,
          left: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header case final header?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(_margin, 16, _margin, 8),
                  child: cut(header),
                ),
              Expanded(
                child: ListView(
                  primary: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: _margin,
                    vertical: 8,
                  ),
                  children: [
                    for (final (index, group) in groups.indexed)
                      Padding(
                        padding: EdgeInsets.only(top: index == 0 ? 0 : 16),
                        child: _Group<T>(
                          key: ValueKey(index),
                          group: group,
                          value: this.value,
                          onChanged: onChanged,
                          style: style,
                          open: open,
                          collapsed: collapsed,
                          cut: cut,
                        ),
                      ),
                  ],
                ),
              ),
              if (footer case final footer?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(_margin, 8, _margin, 16),
                  child: cut(footer),
                ),
            ],
          ),
        );
        return SizedBox(
          width: width,
          child: CSurface(
            style: style.panel!,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: BorderDirectional(
                  end: BorderSide(color: colors.separator, width: 0),
                ),
              ),
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                child: body,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Group<T extends Object> extends StatefulWidget {
  const new({
    required this.group,
    required this.value,
    required this.onChanged,
    required this.style,
    required this.open,
    required this.collapsed,
    required this.cut,
    super.key,
  });

  final CSidebarGroup<T> group;
  final T value;
  final ValueChanged<T> onChanged;
  final CSidebarStyle style;

  /// How far the sidebar is open, from 0 to 1.
  final double open;
  final bool collapsed;
  final Widget Function(Widget child) cut;

  @override
  State<_Group<T>> createState() => _GroupState<T>();
}

class _GroupState<T extends Object> extends State<_Group<T>> {
  late bool _open = widget.group.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final colors = CTheme.of(context).colors;
    final group = widget.group;
    final title = group.title;
    final items = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 2,
      children: [
        for (final destination in group.destinations)
          _item(context, destination),
      ],
    );
    if (title == null) return items;

    Widget heading({bool pressable = false}) => widget.cut(
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: widget.style.group!.copyWith(color: colors.muted),
              ),
            ),
            if (pressable)
              CSpringBuilder(
                target: _open ? 0 : -1,
                builder: (context, value, child) => Transform.rotate(
                  angle:
                      value *
                      1.5708 *
                      (Directionality.of(context) == TextDirection.rtl
                          ? -1
                          : 1),
                  child: child,
                ),
                child: GlyphIcon(Glyph.chevron, size: 14, color: colors.muted),
              ),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The title leaves together with the labels.
        ClipRect(
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: widget.open,
            child: Opacity(
              opacity: widget.open,
              child: !group.expandable
                  ? heading()
                  : ExcludeFocus(
                      excluding: widget.collapsed,
                      child: MergeSemantics(
                        child: Semantics(
                          expanded: _open,
                          child: CPressable(
                            onPressed: () => setState(() => _open = !_open),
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
        if (group.expandable)
          Expand(open: _open || widget.collapsed, child: items)
        else
          items,
      ],
    );
  }

  Widget _item(BuildContext context, CDestination<T> destination) {
    final style = widget.style;
    final selected = destination.value == widget.value;
    final badge = destination.badge;
    final height = CTheme.of(context).scaled(40);
    final padding = (style.item!.padding ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );
    final item = CPressable(
      selected: selected,
      onPressed: () => widget.onChanged(destination.value),
      semanticLabel:
          destination.semanticLabel ??
          switch (badge) {
            null => destination.label,
            0 => '${destination.label}, ${CLabels.of(context).newItems}',
            _ => '${destination.label}, $badge',
          },
      builder: (context, state) => Semantics(
        selected: selected,
        child: ExcludeSemantics(
          child: CSurface(
            style: withoutPadding(style.item!),
            state: state,
            child: widget.cut(
              Container(
                constraints: BoxConstraints(minHeight: height),
                padding: padding,
                child: Row(
                  children: [
                    IconTheme.merge(
                      data: const IconThemeData(size: 20),
                      child: selected
                          ? destination.selectedIcon ?? destination.icon
                          : destination.icon,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Opacity(
                        opacity: widget.open,
                        child: Text(
                          destination.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (badge != null)
                      Opacity(
                        opacity: widget.open,
                        child: badge == 0
                            ? const CSurface(
                                style: .new(
                                  background: CColor.danger,
                                  radius: .full,
                                  size: Size.square(8),
                                ),
                              )
                            : CSurface(
                                style: style.badge!,
                                child: Text('$badge'),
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
    return widget.collapsed
        ? CTooltip(
            destination.label,
            side: CSide.end,
            excludeFromSemantics: true,
            child: item,
          )
        : item;
  }
}
