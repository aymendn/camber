import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/expand.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/menu_panel.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CMenu], and of the options of a select.
@immutable
class CMenuStyle extends CStyle<CMenuStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.highlight,
    this.radius,
    this.padding,
    this.itemPadding,
    this.itemRadius,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
    this.textStyle,
    this.shadows,
  });

  /// The fill.
  final Color? background;

  /// Text and icons.
  final Color? foreground;

  /// The fill of the item under the pointer or keyboard focus.
  final Color? highlight;

  /// The corner radius.
  final double? radius;

  /// The space between the edge and the items.
  final double? padding;

  /// The space around the content of each item.
  final EdgeInsetsGeometry? itemPadding;

  /// The corner radius of the [highlight].
  final double? itemRadius;

  /// The smallest width.
  final double? minWidth;

  /// The largest width.
  final double? maxWidth;

  /// The largest height. The items scroll when they don't fit.
  final double? maxHeight;

  /// The items. Its color is ignored in favor of [foreground].
  final TextStyle? textStyle;

  /// The elevation.
  final List<BoxShadow>? shadows;

  @override
  CMenuStyle merge(CMenuStyle? other) => other == null
      ? this
      : CMenuStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          highlight: other.highlight ?? highlight,
          radius: other.radius ?? radius,
          padding: other.padding ?? padding,
          itemPadding: other.itemPadding ?? itemPadding,
          itemRadius: other.itemRadius ?? itemRadius,
          minWidth: other.minWidth ?? minWidth,
          maxWidth: other.maxWidth ?? maxWidth,
          maxHeight: other.maxHeight ?? maxHeight,
          textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    highlight,
    radius,
    padding,
    itemPadding,
    itemRadius,
    minWidth,
    maxWidth,
    maxHeight,
    textStyle,
    ...?shadows,
  ];
}

/// A list of actions that opens next to a button.
///
/// ```dart
/// CMenu(
///   items: [
///     CMenuItem(onPressed: rename, child: const Text('Rename')),
///     CMenuItem(danger: true, onPressed: delete, child: const Text('Delete')),
///   ],
///   builder: (context, menu) =>
///       CButton(onPressed: menu.toggle, child: const Text('Options')),
/// );
/// ```
///
/// For a context menu, open it under the pointer with
/// `menu.open(position: details.localPosition)`.
class CMenu extends StatelessWidget {
  /// Creates a menu.
  const new({
    required this.builder,
    required this.items,
    this.controller,
    this.side = CPopupSide.bottom,
    this.align = CPopupAlign.start,
    this.gap = 6,
    this.style,
    super.key,
  });

  /// Builds what opens the menu, usually a button that calls
  /// [CPopupController.toggle].
  final Widget Function(BuildContext context, CPopupController menu) builder;

  /// The content: [CMenuItem], [CMenuSection], [CSubmenu], [CMenuSeparator] or
  /// any other widget.
  final List<Widget> items;

  /// Opens and closes the menu from elsewhere.
  final CPopupController? controller;

  /// Which side to open on, if there is room.
  final CPopupSide side;

  /// How the menu lines up with the button.
  final CPopupAlign align;

  /// The space between the button and the menu.
  final double gap;

  /// Changes the look of this menu only.
  final CMenuStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = resolveMenuStyle(context, this.style);
    return Popup(
      controller: controller,
      side: side,
      align: align,
      gap: gap,
      minWidth: style.minWidth!,
      maxWidth: style.maxWidth!,
      maxHeight: style.maxHeight!,
      bindings: {...menuKeys, ...menuEdgeKeys},
      builder: builder,
      panel: (context) => _MenuScope(
        style: style,
        child: Semantics(
          role: SemanticsRole.menu,
          explicitChildNodes: true,
          child: MenuPanel(style: style, children: items),
        ),
      ),
    );
  }
}

class _MenuScope extends InheritedWidget {
  const new({required this.style, required super.child});

  final CMenuStyle style;

  static CMenuStyle of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_MenuScope>();
    if (scope != null) return scope.style;
    throw FlutterError('There is no CMenu around this item.');
  }

  @override
  bool updateShouldNotify(_MenuScope oldWidget) => style != oldWidget.style;
}

/// One action of a [CMenu].
class CMenuItem extends StatelessWidget {
  /// Creates an item. It is disabled while [onPressed] is null.
  const new({
    required this.onPressed,
    required this.child,
    this.leading,
    this.description,
    this.trailing,
    this.selected,
    this.danger = false,
    this.closeOnPress = true,
    super.key,
  });

  /// Called when pressed, after the menu has started to close.
  final VoidCallback? onPressed;

  /// The label, usually a [Text].
  final Widget child;

  /// Shown before the label, usually an icon.
  final Widget? leading;

  /// Shown below the label.
  final Widget? description;

  /// Shown at the end, such as a keyboard shortcut.
  final Widget? trailing;

  /// Whether to show a check mark. Null for items that can't be checked.
  final bool? selected;

  /// Whether this is a destructive action.
  final bool danger;

  /// Whether the menu closes when this is pressed.
  final bool closeOnPress;

  @override
  Widget build(BuildContext context) => MenuRow(
    role: SemanticsRole.menuItem,
    style: _MenuScope.of(context),
    enabled: onPressed != null,
    danger: danger,
    selected: selected,
    leading: leading,
    description: description,
    trailing: trailing,
    onPressed: () {
      // First, so that a dialog opened by the action keeps the focus.
      if (closeOnPress) CPopupController.of(context).close();
      onPressed?.call();
    },
    child: child,
  );
}

/// A titled group of items in a [CMenu].
class CMenuSection extends StatelessWidget {
  /// Creates a section.
  const new({required this.title, required this.children, super.key});

  /// What the items have in common.
  final Widget title;

  /// The items.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final padding = _MenuScope.of(context).itemPadding!
        .resolve(Directionality.of(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: padding.copyWith(bottom: 4),
          child: DefaultTextStyle(
            style: theme.typography.sm.medium.copyWith(
              color: theme.colors.muted,
            ),
            child: title,
          ),
        ),
        ...children,
      ],
    );
  }
}

/// A line between the items of a [CMenu].
class CMenuSeparator extends StatelessWidget {
  /// Creates a line.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final padding = _MenuScope.of(context).itemPadding!
        .resolve(Directionality.of(context));
    return Padding(
      padding: EdgeInsets.fromLTRB(padding.left, 6, padding.right, 6),
      child: ColoredBox(
        color: CTheme.of(context).colors.separator,
        child: const SizedBox(height: 1),
      ),
    );
  }
}

/// An item of a [CMenu] that unfolds more items below it.
class CSubmenu extends StatefulWidget {
  /// Creates a submenu.
  const new({
    required this.child,
    required this.items,
    this.leading,
    super.key,
  });

  /// The label, usually a [Text].
  final Widget child;

  /// The items inside.
  final List<Widget> items;

  /// Shown before the label, usually an icon.
  final Widget? leading;

  @override
  State<CSubmenu> createState() => _CSubmenuState();
}

class _CSubmenuState extends State<CSubmenu> {
  bool _open = false;

  void _set({required bool open}) => setState(() => _open = open);

  @override
  Widget build(BuildContext context) {
    final style = _MenuScope.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final colors = CTheme.of(context).colors;
    SingleActivator key({required bool forward}) => SingleActivator(
      forward == rtl
          ? LogicalKeyboardKey.arrowLeft
          : LogicalKeyboardKey.arrowRight,
    );
    return CallbackShortcuts(
      bindings: {
        key(forward: true): () => _set(open: true),
        key(forward: false): () => _set(open: false),
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MenuRow(
            role: SemanticsRole.menuItem,
            expanded: _open,
            style: style,
            leading: widget.leading,
            onPressed: () => _set(open: !_open),
            trailing: SpringBuilder(
              target: _open ? 1 : 0,
              builder: (context, value, child) => Transform.rotate(
                angle: (1 - value) * 1.5708 * (rtl ? 1 : -1),
                child: child,
              ),
              child: GlyphIcon(Glyph.chevron, color: colors.muted, size: 18),
            ),
            child: widget.child,
          ),
          Expand(
            open: _open,
            child: Padding(
              // Lines the labels up.
              padding: EdgeInsetsDirectional.only(
                start: widget.leading == null ? 12 : 30,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: widget.items,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
