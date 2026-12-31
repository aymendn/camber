import 'dart:async';

import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/expand.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CTree].
@immutable
class CTreeStyle extends CStyle<CTreeStyle> {
  /// Creates a partial style.
  const new({this.item, this.indent});

  /// Each row.
  final CPartStyle? item;

  /// How much further in each level starts.
  final double? indent;

  @override
  CTreeStyle merge(CTreeStyle closer) => CTreeStyle(
    item: CPartStyle.merge(item, closer.item),
    indent: closer.indent ?? indent,
  );

  @override
  List<Object?> get props => [item, indent];
}

/// One row of a [CTree], with the rows inside of it.
@immutable
class CTreeNode<T extends Object> {
  /// Creates a row.
  const new(
    this.label, {
    required this.value,
    this.leading,
    this.trailing,
    this.children = const [],
    this.lazy = false,
  });

  /// The text of the row.
  final String label;

  /// What this row stands for. Different for every row in the tree.
  final T value;

  /// Shown before the label, usually an icon.
  final Widget? leading;

  /// Shown at the end, such as a count.
  final Widget? trailing;

  /// The rows inside.
  final List<CTreeNode<T>> children;

  /// Whether `CTree.onExpand` finds the [children] when the row is opened.
  final bool lazy;
}

/// Rows inside of rows, such as files in folders.
///
/// ```dart
/// CTree(
///   value: file,
///   onChanged: (value) => setState(() => file = value),
///   nodes: const [
///     CTreeNode(
///       'lib',
///       value: 'lib',
///       children: [CTreeNode('main.dart', value: 'lib/main.dart')],
///     ),
///   ],
/// )
/// ```
///
/// With the keyboard, the right and left arrows open and close a row.
class CTree<T extends Object> extends StatefulWidget {
  /// Creates a tree.
  const new({
    required this.nodes,
    this.value,
    this.onChanged,
    this.initiallyOpen = const {},
    this.onExpand,
    this.style,
    super.key,
  });

  /// The rows at the top.
  final List<CTreeNode<T>> nodes;

  /// The selected row.
  final T? value;

  /// Called with the row that was pressed. Without it, pressing a row with
  /// others inside only opens it.
  final ValueChanged<T>? onChanged;

  /// The rows that start open.
  final Set<T> initiallyOpen;

  /// Finds the rows inside of one that is `lazy`, when it is first opened.
  final Future<List<CTreeNode<T>>> Function(T value)? onExpand;

  /// Changes the look of this tree only.
  final CTreeStyle? style;

  @override
  State<CTree<T>> createState() => _CTreeState<T>();
}

class _CTreeState<T extends Object> extends State<CTree<T>> {
  late final Set<T> _open = {...widget.initiallyOpen};
  final Set<T> _loading = {};
  final Map<T, List<CTreeNode<T>>> _found = {};

  List<CTreeNode<T>> _children(CTreeNode<T> node) =>
      _found[node.value] ?? node.children;

  bool _canOpen(CTreeNode<T> node) =>
      _children(node).isNotEmpty ||
      node.lazy && !_found.containsKey(node.value);

  Future<void> _toggle(CTreeNode<T> node, {bool? open}) async {
    final value = node.value;
    final opens = open ?? !_open.contains(value);
    if (opens == _open.contains(value) || opens && !_canOpen(node)) return;
    setState(() => opens ? _open.add(value) : _open.remove(value));
    if (!opens ||
        !node.lazy ||
        _found.containsKey(value) ||
        _loading.contains(value) ||
        widget.onExpand == null) {
      return;
    }
    setState(() => _loading.add(value));
    try {
      final found = await widget.onExpand!(value);
      if (mounted) setState(() => _found[value] = found);
    } on Object catch (error, stack) {
      // Closed again, so that it can be tried once more.
      if (mounted) setState(() => _open.remove(value));
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'camber',
          context: ErrorDescription('while running CTree.onExpand'),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading.remove(value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CTreeStyle(
        item: .new(
          radius: .sm,
          padding: .symmetric(horizontal: 8, vertical: theme.scaled(7)),
          text: theme.text.sm.medium,
          selected: const .new(background: .neutral),
        ),
        indent: 20,
      ),
      widget.style,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              FocusManager.instance.primaryFocus?.nextFocus(),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
              FocusManager.instance.primaryFocus?.previousFocus(),
        },
        child: _level(widget.nodes, style, 0),
      ),
    );
  }

  Widget _level(List<CTreeNode<T>> nodes, CTreeStyle style, int depth) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final node in nodes) ...[
            _row(node, style, depth),
            if (_children(node).isNotEmpty)
              Expand(
                key: ValueKey((node.value, 'children')),
                open: _open.contains(node.value),
                child: _level(_children(node), style, depth + 1),
              ),
          ],
        ],
      );

  Widget _row(CTreeNode<T> node, CTreeStyle style, int depth) {
    final canOpen = _canOpen(node);
    final open = _open.contains(node.value);
    final selected = node.value == widget.value;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final onChanged = widget.onChanged;
    void toggle({bool? to}) => unawaited(_toggle(node, open: to));

    return MergeSemantics(
      key: ValueKey(node.value),
      child: Semantics(
        expanded: canOpen ? open : null,
        selected: onChanged == null ? null : selected,
        child: CallbackShortcuts(
          bindings: {
            SingleActivator(
              rtl
                  ? LogicalKeyboardKey.arrowLeft
                  : LogicalKeyboardKey.arrowRight,
            ): () =>
                toggle(to: true),
            SingleActivator(
              rtl
                  ? LogicalKeyboardKey.arrowRight
                  : LogicalKeyboardKey.arrowLeft,
            ): () =>
                toggle(to: false),
          },
          child: CPressable(
            selected: selected,
            pressedScale: 1,
            onPressed: canOpen || onChanged != null
                ? () {
                    if (canOpen) toggle();
                    onChanged?.call(node.value);
                  }
                : null,
            builder: (context, state) => CSurface(
              style: style.item!,
              // A row without a use isn't unavailable.
              state: state.copyWith(states: const {}),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: depth * style.indent!,
                ),
                child: Row(
                  spacing: 8,
                  children: [
                    SizedBox.square(
                      dimension: 16,
                      child: _loading.contains(node.value)
                          ? const CSpinner(size: CSize.sm)
                          : !canOpen
                          ? null
                          : CSpringBuilder(
                              target: open ? 0 : -1,
                              builder: (context, value, child) =>
                                  Transform.rotate(
                                    angle: value * 1.5708 * (rtl ? -1 : 1),
                                    child: child,
                                  ),
                              child: GlyphIcon(
                                Glyph.chevron,
                                size: 16,
                                color: context.colors.muted,
                              ),
                            ),
                    ),
                    if (node.leading case final leading?)
                      IconTheme.merge(
                        data: const IconThemeData(size: 18),
                        child: leading,
                      ),
                    Expanded(
                      child: Text(
                        node.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (node.trailing case final trailing?)
                      DefaultTextStyle.merge(
                        style: TextStyle(color: context.colors.muted),
                        child: trailing,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
