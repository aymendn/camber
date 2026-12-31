import 'dart:async';

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/primitives/expand.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/menu_panel.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CMenu], and of the options of a select.
///
/// ```dart
/// CMenuStyle(
///   panel: .new(radius: .md),
///   item: .new(hovered: .new(background: .accent, foreground: .white)),
/// )
/// ```
@immutable
class CMenuStyle extends CStyle<CMenuStyle> {
  /// Creates a partial style.
  const new({
    this.panel,
    this.item,
    this.section,
    this.minWidth,
    this.maxWidth,
    this.maxHeight,
  });

  /// The box around the items.
  final CPartStyle? panel;

  /// Each item. It is `hovered` with the pointer and with the keyboard.
  final CPartStyle? item;

  /// The font of a section title.
  final TextStyle? section;

  /// The smallest width.
  final double? minWidth;

  /// The largest width.
  final double? maxWidth;

  /// The largest height. The items scroll when they don't fit.
  final double? maxHeight;

  @override
  CMenuStyle merge(CMenuStyle closer) => CMenuStyle(
    panel: CPartStyle.merge(panel, closer.panel),
    item: CPartStyle.merge(item, closer.item),
    section: section?.merge(closer.section) ?? closer.section,
    minWidth: closer.minWidth ?? minWidth,
    maxWidth: closer.maxWidth ?? maxWidth,
    maxHeight: closer.maxHeight ?? maxHeight,
  );

  @override
  List<Object?> get props => [
    panel,
    item,
    section,
    minWidth,
    maxWidth,
    maxHeight,
  ];
}

/// A list of actions that opens next to a button.
///
/// ```dart
/// CMenu(
///   items: [
///     CMenuItem('Rename', onPressed: rename),
///     CMenuItem('Delete', onPressed: delete, color: .danger),
///   ],
///   builder: (context, menu) =>
///       CButton('Options', onPressed: menu.toggle),
/// );
/// ```
///
/// For a menu on right click or long press, use [CContextMenu].
class CMenu extends StatelessWidget {
  /// Creates a menu.
  const new({
    required this.builder,
    required this.items,
    this.controller,
    this.side = CSide.bottom,
    this.align = CAlign.start,
    this.gap = 6,
    this.onOpen,
    this.onClose,
    this.style,
    super.key,
  });

  /// Builds what opens the menu, usually a button that calls
  /// [CPopupController.toggle].
  final CPopupBuilder builder;

  /// The content: [CMenuItem], [CMenuSection], [CSubmenu], [CMenuSeparator] or
  /// any other widget.
  final List<Widget> items;

  /// Opens and closes the menu from elsewhere.
  final CPopupController? controller;

  /// Which side to open on, if there is room.
  final CSide side;

  /// How the menu lines up with the button.
  final CAlign align;

  /// The space between the button and the menu.
  final double gap;

  /// Called when the menu opens.
  final VoidCallback? onOpen;

  /// Called when the menu starts to close.
  final VoidCallback? onClose;

  /// Changes the look of this menu only.
  final CMenuStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = resolveMenuStyle(context, own: this.style);
    return CPopup(
      controller: controller,
      side: side,
      align: align,
      gap: gap,
      onOpen: onOpen,
      onClose: onClose,
      minWidth: style.minWidth!,
      maxWidth: style.maxWidth!,
      maxHeight: style.maxHeight!,
      bindings: {...menuKeys, ...menuEdgeKeys},
      builder: builder,
      content: (context) => MenuScope(
        style: style,
        close: CPopupController.of(context).close,
        child: Semantics(
          role: SemanticsRole.menu,
          explicitChildNodes: true,
          child: MenuPanel(style: style, children: items),
        ),
      ),
    );
  }
}

/// A menu that opens where the user right-clicks or long-presses.
///
/// ```dart
/// CContextMenu(
///   items: [
///     CMenuItem('Copy', onPressed: copy),
///     CMenuItem('Delete', color: .danger, onPressed: delete),
///   ],
///   child: PhotoTile(photo),
/// )
/// ```
///
/// With the keyboard, the menu key or Shift+F10 opens it for what has the focus
/// inside. Offer the same actions somewhere else too, because nothing shows
/// that this menu is there.
class CContextMenu extends StatefulWidget {
  /// Adds a menu to [child].
  const new({
    required this.items,
    required this.child,
    this.controller,
    this.enabled = true,
    this.onOpen,
    this.onClose,
    this.style,
    super.key,
  });

  /// The content, the same as in a [CMenu].
  final List<Widget> items;

  /// What the menu is about.
  final Widget child;

  /// Opens and closes the menu from elsewhere.
  final CPopupController? controller;

  /// Whether the menu opens.
  final bool enabled;

  /// Called when the menu opens.
  final VoidCallback? onOpen;

  /// Called when the menu starts to close.
  final VoidCallback? onClose;

  /// Changes the look of this menu only.
  final CMenuStyle? style;

  @override
  State<CContextMenu> createState() => _CContextMenuState();
}

class _CContextMenuState extends State<CContextMenu> {
  bool _browserMenuOff = false;

  /// How many keep the menu of the browser away. One can be inside another.
  static int _keepers = 0;

  /// The browser would open its own menu on top.
  void _browserMenu({required bool on}) {
    if (!kIsWeb || _browserMenuOff != on) return;
    _browserMenuOff = !on;
    _keepers += on ? -1 : 1;
    if (_keepers != (on ? 0 : 1)) return;
    unawaited(
      on
          ? BrowserContextMenu.enableContextMenu()
          : BrowserContextMenu.disableContextMenu(),
    );
  }

  @override
  void didUpdateWidget(CContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _browserMenu(on: true);
  }

  @override
  void dispose() {
    _browserMenu(on: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CMenu(
    items: widget.items,
    controller: widget.controller,
    onOpen: widget.onOpen,
    onClose: widget.onClose,
    style: widget.style,
    builder: (context, menu) {
      if (!widget.enabled) return widget.child;
      return CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.contextMenu): menu.open,
          const SingleActivator(LogicalKeyboardKey.f10, shift: true): menu.open,
        },
        child: MouseRegion(
          opaque: false,
          onEnter: (_) => _browserMenu(on: false),
          onExit: (_) => _browserMenu(on: true),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onSecondaryTapUp: (details) =>
                menu.open(position: details.localPosition),
            onLongPressStart: (details) {
              CTheme.of(context).haptics.play(CHaptic.medium);
              menu.open(position: details.localPosition);
            },
            child: widget.child,
          ),
        ),
      );
    },
  );
}

EdgeInsets _itemPadding(BuildContext context) =>
    (MenuScope.styleOf(context).item!.padding ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );

/// One action of a [CMenu].
class CMenuItem extends StatelessWidget {
  /// Creates an item. It is disabled while [onPressed] is null.
  const new(
    this.label, {
    required this.onPressed,
    this.leading,
    this.description,
    this.trailing,
    this.shortcut,
    this.selected,
    this.exclusive = false,
    this.color,
    this.closeOnPress = true,
    super.key,
  });

  /// Called when pressed, after the menu has started to close.
  final VoidCallback? onPressed;

  /// What it does.
  final String label;

  /// Shown before the label, usually an icon.
  final Widget? leading;

  /// Shown below the label.
  final String? description;

  /// Shown at the end, such as a keyboard shortcut.
  final Widget? trailing;

  /// The keys that do the same, like `⌘C`. Shown at the end, but not listened
  /// to.
  final String? shortcut;

  /// Whether to show a check mark. Null for items that can't be checked.
  final bool? selected;

  /// Whether selecting this one deselects the others, as screen readers say.
  final bool exclusive;

  /// What the action means, such as [CColor.danger] for a destructive one.
  final CColor? color;

  /// Whether the menu closes when this is pressed.
  final bool closeOnPress;

  @override
  Widget build(BuildContext context) => MenuRow(
    role: SemanticsRole.menuItem,
    style: MenuScope.styleOf(context),
    enabled: onPressed != null,
    color: color,
    selected: selected,
    leading: leading,
    description: description,
    trailing:
        trailing ??
        (shortcut == null ? null : ExcludeSemantics(child: Text(shortcut!))),
    exclusive: exclusive,
    onPressed: () {
      // First, so that a dialog opened by the action keeps the focus.
      if (closeOnPress) MenuScope.of(context).close();
      onPressed?.call();
    },
    label: label,
  );
}

/// A titled group of items in a [CMenu].
///
/// ```dart
/// CMenuSection('Sort by', [CMenuItem('Name', onPressed: sortByName)])
/// ```
class CMenuSection extends StatelessWidget {
  /// Creates a section.
  const new(this.title, this.items, {super.key});

  /// What the items have in common.
  final String title;

  /// The items.
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    final padding = _itemPadding(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: padding.copyWith(bottom: 4),
          child: Text(title, style: MenuScope.styleOf(context).section),
        ),
        ...items,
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
    final padding = _itemPadding(context);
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
  const new(
    this.label,
    this.items, {
    this.leading,
    this.enabled = true,
    this.open = false,
    super.key,
  });

  /// What the items have in common.
  final String label;

  /// The items inside.
  final List<Widget> items;

  /// Shown before the label, usually an icon.
  final Widget? leading;

  /// Whether it can be opened.
  final bool enabled;

  /// Whether the items are visible at first. Changing it opens or closes them.
  final bool open;

  @override
  State<CSubmenu> createState() => _CSubmenuState();
}

class _CSubmenuState extends State<CSubmenu> {
  late bool _open = widget.open;
  final _header = FocusNode();

  void _set({required bool open}) {
    if (_open == open || open && !widget.enabled) return;
    setState(() => _open = open);
    // From an item that is about to disappear.
    if (!open && !_header.hasPrimaryFocus) _header.requestFocus();
  }

  @override
  void didUpdateWidget(CSubmenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open != oldWidget.open) _open = widget.open;
    if (!widget.enabled) _open = false;
  }

  @override
  void dispose() {
    _header.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = MenuScope.styleOf(context);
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
            enabled: widget.enabled,
            focusNode: _header,
            style: style,
            leading: widget.leading,
            onPressed: () => _set(open: !_open),
            trailing: CSpringBuilder(
              target: _open ? 1 : 0,
              builder: (context, value, child) => Transform.rotate(
                angle: (1 - value) * 1.5708 * (rtl ? 1 : -1),
                child: child,
              ),
              child: GlyphIcon(Glyph.chevron, color: colors.muted, size: 18),
            ),
            label: widget.label,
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
