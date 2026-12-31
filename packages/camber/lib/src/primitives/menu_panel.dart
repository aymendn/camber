// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/components/menu.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

CMenuStyle resolveMenuStyle(
  BuildContext context, {
  CMenuStyle? outer,
  CMenuStyle? own,
}) {
  final theme = CTheme.of(context);
  return theme.style(
    CMenuStyle(
      panel: const .new(
        background: .overlay,
        foreground: .foreground,
        shadow: .overlay,
        radius: .lg,
        padding: .all(6),
      ),
      item: .new(
        // Follows the corners of the panel around it.
        radius: .all((theme.radius - 6).clamp(0, double.infinity)),
        padding: EdgeInsets.symmetric(
          horizontal: 10,
          vertical: theme.scaled(8),
        ),
        text: theme.text.base.medium,
        hovered: const .new(background: .neutral),
      ),
      section: theme.text.sm.medium.copyWith(color: theme.colors.muted),
      minWidth: 200,
      maxWidth: 320,
      maxHeight: 420,
    ),
    own,
    const [],
    outer,
  );
}

/// What items need to know about the menu or select around them.
class MenuScope extends InheritedWidget {
  const new({
    required this.style,
    required this.close,
    required super.child,
    super.key,
  });

  final CMenuStyle style;
  final VoidCallback close;

  static MenuScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MenuScope>();
    if (scope != null) return scope;
    throw FlutterError('There is no CMenu around this item.');
  }

  static CMenuStyle styleOf(BuildContext context) => of(context).style;

  @override
  bool updateShouldNotify(MenuScope oldWidget) => style != oldWidget.style;
}

/// The raised surface around the rows of a menu or select.
class MenuPanel extends StatefulWidget {
  const new({
    required this.style,
    required this.children,
    this.header,
    super.key,
  });

  final CMenuStyle style;

  /// Stays in place while the rows scroll.
  final Widget? header;
  final List<Widget> children;

  @override
  State<MenuPanel> createState() => _MenuPanelState();
}

class _MenuPanelState extends State<MenuPanel> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final header = widget.header;
    final panel = style.panel!;
    return IntrinsicWidth(
      child: CSurface(
        style: withoutPadding(panel),
        clip: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?header,
            Flexible(
              child: RawScrollbar(
                controller: _scroll,
                thickness: 4,
                radius: const Radius.circular(2),
                crossAxisMargin: 3,
                mainAxisMargin: 12,
                thumbColor: CLook.resolve(
                  panel,
                  CTheme.of(context),
                ).foreground.withValues(alpha: .2),
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: panel.padding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: widget.children,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Moves the focus between rows with the keyboard.
final Map<ShortcutActivator, VoidCallback> menuKeys = {
  const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
      FocusManager.instance.primaryFocus?.nextFocus(),
  const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
      FocusManager.instance.primaryFocus?.previousFocus(),
};

/// Like [menuKeys], for when there is no text field that needs these.
final Map<ShortcutActivator, VoidCallback> menuEdgeKeys = {
  const SingleActivator(LogicalKeyboardKey.home): () => _toEdge(last: false),
  const SingleActivator(LogicalKeyboardKey.end): () => _toEdge(last: true),
};

void _toEdge({required bool last}) {
  final scope = FocusManager.instance.primaryFocus?.nearestScope;
  final nodes = scope?.traversalDescendants.where((n) => n.canRequestFocus);
  if (nodes == null || nodes.isEmpty) return;
  (last ? nodes.last : nodes.first).requestFocus();
}

/// One row of a menu or select.
///
/// The highlight is the keyboard focus, and the pointer takes it along, so
/// there is never more than one.
class MenuRow extends StatefulWidget {
  const new({
    required this.style,
    required this.label,
    required this.onPressed,
    this.leading,
    this.description,
    this.child,
    this.trailing,
    this.selected,
    this.color,
    this.enabled = true,
    this.expanded,
    this.exclusive = false,
    this.role = SemanticsRole.none,
    this.focusNode,
    this.highlighted,
    this.onHighlight,
    super.key,
  });

  final CMenuStyle style;
  final String label;
  final VoidCallback onPressed;
  final Widget? leading;
  final String? description;

  /// Replaces the texts on screen.
  final Widget? child;
  final Widget? trailing;
  final bool? selected;
  final CColor? color;
  final bool enabled;

  /// Whether the items below this one are visible, if it has any.
  final bool? expanded;

  /// Whether selecting this one deselects the others.
  final bool exclusive;
  final SemanticsRole role;
  final FocusNode? focusNode;

  /// Replaces the focus as the highlight, for when that stays elsewhere.
  final bool? highlighted;
  final VoidCallback? onHighlight;

  @override
  State<MenuRow> createState() => _MenuRowState();
}

class _MenuRowState extends State<MenuRow> {
  FocusNode? _ownNode;
  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode());

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final color = widget.color;
    final tone = color == null ? null : colors.tone(color);
    final item = tone == null
        ? widget.style.item!
        : CPartStyle.merge(
            widget.style.item,
            .new(
              foreground: .from(tone.softForeground),
              hovered: .new(background: .from(tone.soft)),
            ),
          )!;
    final leading = widget.leading;
    final description = widget.description;
    final trailing = widget.trailing;
    final selected = widget.selected ?? false;
    // A choice in a menu, and not in a select.
    final inMenu =
        widget.role == SemanticsRole.menuItem && widget.selected != null;

    return Opacity(
      opacity: widget.enabled ? 1 : theme.disabledOpacity,
      child: MergeSemantics(
        child: Semantics(
          role: !inMenu
              ? widget.role
              : widget.exclusive
              ? SemanticsRole.menuItemRadio
              : SemanticsRole.menuItemCheckbox,
          expanded: widget.expanded,
          checked: inMenu || !widget.exclusive ? widget.selected : null,
          selected: !inMenu && widget.exclusive ? widget.selected : null,
          inMutuallyExclusiveGroup: widget.exclusive ? true : null,
          child: MouseRegion(
            onEnter: (_) {
              if (!widget.enabled) return;
              if (widget.highlighted == null) return _node.requestFocus();
              widget.onHighlight?.call();
            },
            onExit: (_) {
              if (widget.highlighted == null) _node.unfocus();
            },
            child: CPressable(
              focusNode: _node,
              onPressed: widget.enabled ? widget.onPressed : null,
              selected: widget.selected,
              button: widget.selected == null,
              builder: (context, state) => CSurface(
                style: item,
                ring: false,
                // The Opacity around it fades disabled rows already.
                state: CPressState(
                  hover: switch (widget.highlighted) {
                    null => state.focus,
                    final highlighted => highlighted ? 1 : 0,
                  },
                  focus: state.focus,
                  press: state.press,
                  selected: state.selected,
                ),
                child: IconTheme.merge(
                  data: const IconThemeData(size: 20),
                  child: Row(
                    spacing: 10,
                    children: [
                      ?leading,
                      Expanded(
                        child:
                            widget.child ??
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.label),
                                if (description != null)
                                  Text(
                                    description,
                                    style: theme.text.sm.copyWith(
                                      color: colors.muted,
                                    ),
                                  ),
                              ],
                            ),
                      ),
                      if (trailing != null)
                        DefaultTextStyle(
                          style: theme.text.sm.copyWith(color: colors.muted),
                          child: trailing,
                        ),
                      if (widget.selected != null)
                        GlyphIcon(
                          Glyph.check,
                          color: selected
                              ? colors.accent
                              : const Color(0x00000000),
                          size: 18,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
