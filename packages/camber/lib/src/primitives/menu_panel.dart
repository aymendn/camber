// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/components/menu.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

CMenuStyle resolveMenuStyle(BuildContext context, CMenuStyle? style) {
  final theme = CTheme.of(context);
  final colors = theme.colors;
  return theme.resolveStyle(
    CMenuStyle(
      background: colors.overlay,
      foreground: colors.foreground,
      highlight: colors.neutral,
      radius: theme.radii.xl,
      padding: 6,
      itemPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      itemRadius: theme.radii.xl - 6,
      minWidth: 200,
      maxWidth: 320,
      maxHeight: 420,
      textStyle: theme.typography.base.medium,
      shadows: theme.shadows.overlay,
    ),
    style: style,
  );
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
    final radius = style.radius!;
    return IntrinsicWidth(
      child: DecoratedBox(
        decoration: boxShape(
          radius: radius,
          color: style.background,
          shadows: style.shadows,
        ),
        child: ClipRSuperellipse(
          borderRadius: BorderRadius.circular(radius < 0 ? 0 : radius),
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
                  thumbColor: style.foreground!.withValues(alpha: .2),
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false),
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: EdgeInsets.all(style.padding!),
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
    required this.child,
    required this.onPressed,
    this.leading,
    this.description,
    this.trailing,
    this.selected,
    this.danger = false,
    this.enabled = true,
    this.expanded,
    this.exclusive = false,
    this.role = SemanticsRole.none,
    this.focusNode,
    super.key,
  });

  final CMenuStyle style;
  final Widget child;
  final VoidCallback onPressed;
  final Widget? leading;
  final Widget? description;
  final Widget? trailing;
  final bool? selected;
  final bool danger;
  final bool enabled;

  /// Whether the items below this one are visible, if it has any.
  final bool? expanded;

  /// Whether selecting this one deselects the others.
  final bool exclusive;
  final SemanticsRole role;
  final FocusNode? focusNode;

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
    final style = widget.style;
    final danger = colors.tone(CColor.danger);
    final foreground = widget.danger ? danger.softForeground : style.foreground;
    final leading = widget.leading;
    final description = widget.description;
    final trailing = widget.trailing;
    final selected = widget.selected ?? false;

    return Opacity(
      opacity: widget.enabled ? 1 : theme.disabledOpacity,
      child: MergeSemantics(
        child: Semantics(
          role: widget.role,
          expanded: widget.expanded,
          checked: widget.exclusive ? null : widget.selected,
          selected: widget.exclusive ? widget.selected : null,
          inMutuallyExclusiveGroup: widget.exclusive ? true : null,
          child: MouseRegion(
            onEnter: (_) {
              if (widget.enabled) _node.requestFocus();
            },
            onExit: (_) => _node.unfocus(),
            child: CPressable(
              focusNode: _node,
              onPressed: widget.enabled ? widget.onPressed : null,
              selected: widget.selected,
              button: widget.selected == null,
              builder: (context, state) => DecoratedBox(
                decoration: boxShape(
                  radius: style.itemRadius! < 0 ? 0 : style.itemRadius!,
                  color: CStateColors.resolve(
                    (widget.danger ? danger.soft : style.highlight!).withValues(
                      alpha: 0,
                    ),
                    const {},
                    highlight: (_) =>
                        widget.danger ? danger.soft : style.highlight,
                  ).at(hover: state.focus, press: state.press),
                ),
                child: Padding(
                  padding: style.itemPadding!,
                  child: IconTheme.merge(
                    data: IconThemeData(color: foreground, size: 20),
                    child: Row(
                      spacing: 10,
                      children: [
                        ?leading,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DefaultTextStyle(
                                style: style.textStyle!.copyWith(
                                  color: foreground,
                                ),
                                child: widget.child,
                              ),
                              if (description != null)
                                DefaultTextStyle(
                                  style: theme.typography.sm.copyWith(
                                    color: colors.muted,
                                  ),
                                  child: description,
                                ),
                            ],
                          ),
                        ),
                        if (trailing != null)
                          DefaultTextStyle(
                            style: theme.typography.sm.copyWith(
                              color: colors.muted,
                            ),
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
      ),
    );
  }
}
