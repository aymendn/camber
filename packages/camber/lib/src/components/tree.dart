import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/expand.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/primitives/text_selection.dart';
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
    this.expanded,
    this.onExpandedChanged,
    this.controller,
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

  /// The nodes that are open. With it, the tree no longer decides itself: store
  /// what [onExpandedChanged] reports.
  final Set<T>? expanded;

  /// Called with all open nodes when one opens or closes.
  final ValueChanged<Set<T>>? onExpandedChanged;

  /// Opens and closes nodes from your code.
  final CTreeController<T>? controller;

  /// Finds the rows inside of one that is `lazy`, when it is first opened.
  final Future<List<CTreeNode<T>>> Function(T value)? onExpand;

  /// Changes the look of this tree only.
  final CTreeStyle? style;

  @override
  State<CTree<T>> createState() => _CTreeState<T>();
}

/// Opens and closes the nodes of a [CTree] from your code.
class CTreeController<T extends Object> {
  _CTreeState<T>? _tree;

  /// The open nodes.
  Set<T> get expanded => {...?_tree?._open};

  /// Opens one node. Its parents stay as they are.
  void expand(T value) => _tree?._set(value, open: true);

  /// Closes one node.
  void collapse(T value) => _tree?._set(value, open: false);

  /// Opens every node that has its children already. Lazy ones stay closed.
  void expandAll() {
    final tree = _tree;
    if (tree == null) return;
    tree._change({
      ...tree._open,
      for (final node in tree._all(tree.widget.nodes))
        if (tree._children(node).isNotEmpty) node.value,
    });
  }

  /// Closes every node.
  void collapseAll() => _tree?._change({});
}

class _CTreeState<T extends Object> extends State<CTree<T>> {
  late Set<T> _own = {...widget.initiallyOpen};
  final Set<T> _loading = {};
  final Set<T> _failed = {};
  final Map<T, List<CTreeNode<T>>> _found = {};
  final Map<T, FocusNode> _focus = {};

  Set<T> get _open => widget.expanded ?? _own;

  @override
  void initState() {
    super.initState();
    widget.controller?._tree = this;
    _loadLater();
  }

  @override
  void didUpdateWidget(CTree<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller?._tree == this) {
        oldWidget.controller?._tree = null;
      }
      widget.controller?._tree = this;
    }
    // Start from here if it decides itself again.
    if (widget.expanded == null && oldWidget.expanded != null) {
      _own = {...oldWidget.expanded!};
    }
    final gone = _focus.keys.toSet()
      ..removeAll(_all(widget.nodes).map((node) => node.value));
    for (final value in gone) {
      final node = _focus.remove(value)!;
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
    }
    _loadLater();
  }

  @override
  void dispose() {
    if (widget.controller?._tree == this) widget.controller?._tree = null;
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  List<CTreeNode<T>> _children(CTreeNode<T> node) =>
      _found[node.value] ?? node.children;

  bool _canOpen(CTreeNode<T> node) =>
      _children(node).isNotEmpty ||
      node.lazy && !_found.containsKey(node.value);

  Iterable<CTreeNode<T>> _all(List<CTreeNode<T>> nodes) sync* {
    for (final node in nodes) {
      yield node;
      yield* _all(_children(node));
    }
  }

  /// The rows on the screen with the parent of each, from top to bottom.
  Iterable<(CTreeNode<T>, T?)> _shown(
    List<CTreeNode<T>> nodes, [
    T? parent,
  ]) sync* {
    for (final node in nodes) {
      yield (node, parent);
      if (_open.contains(node.value)) {
        yield* _shown(_children(node), node.value);
      }
    }
  }

  void _change(Set<T> open) {
    if (widget.expanded == null) setState(() => _own = open);
    widget.onExpandedChanged?.call({...open});
    _loadLater();
  }

  void _set(T value, {required bool open}) {
    if (open == _open.contains(value)) return;
    _failed.remove(value);
    _change(open ? {..._open, value} : _open.difference({value}));
    final node = _all(widget.nodes).where((node) => node.value == value);
    if (open && widget.onExpand != null && (node.firstOrNull?.lazy ?? false)) {
      unawaited(_load(value));
    }
  }

  void _toggle(CTreeNode<T> node) {
    final open = _open.contains(node.value);
    if (open || _canOpen(node)) _set(node.value, open: !open);
  }

  /// Gets the children of open nodes, however they were opened.
  void _loadLater() {
    if (widget.onExpand == null) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted) return;
        for (final (node, _) in _shown(widget.nodes).toList()) {
          if (node.lazy && _open.contains(node.value)) {
            unawaited(_load(node.value));
          }
        }
      })
      ..ensureVisualUpdate();
  }

  Future<void> _load(T value) async {
    if (_found.containsKey(value) ||
        _loading.contains(value) ||
        _failed.contains(value)) {
      return;
    }
    setState(() => _loading.add(value));
    try {
      final found = await widget.onExpand!(value);
      if (mounted) setState(() => _found[value] = found);
    } on Object catch (error, stack) {
      // Closed again, so that it can be tried once more.
      if (mounted) {
        _failed.add(value);
        _change(_open.difference({value}));
      }
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'camber',
          context: ErrorDescription('while running CTree.onExpand'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading.remove(value));
        _loadLater();
      }
    }
  }

  KeyEventResult _key(KeyEvent event, T value) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final rows = _shown(widget.nodes).toList();
    final at = rows.indexWhere((row) => row.$1.value == value);
    if (at < 0) return KeyEventResult.ignored;
    final (node, parent) = rows[at];
    final open = _open.contains(value);
    void focus(int index) {
      if (index < 0 || index >= rows.length) return;
      final target = _focus[rows[index].$1.value];
      if (target == null) return;
      target.requestFocus();
      if (target.context case final context?) {
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: index > at
              ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
              : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        );
      }
    }

    final forward = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final back = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      focus(at + 1);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      focus(at - 1);
    } else if (event.logicalKey == LogicalKeyboardKey.home) {
      focus(0);
    } else if (event.logicalKey == LogicalKeyboardKey.end) {
      focus(rows.length - 1);
    } else if (event.logicalKey == forward) {
      if (!open) {
        if (_canOpen(node)) _set(value, open: true);
      } else if (_children(node).isNotEmpty) {
        focus(at + 1);
      }
    } else if (event.logicalKey == back) {
      if (open && _canOpen(node)) {
        _set(value, open: false);
      } else if (parent != null) {
        focus(rows.indexWhere((row) => row.$1.value == parent));
      }
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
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
      child: _level(widget.nodes, style, 0),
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
    // A finger needs 44 for the whole row.
    final least = math.max<double>(
      0,
      44 - (style.item!.padding?.vertical ?? 0),
    );
    final open = _open.contains(node.value);
    final selected = node.value == widget.value;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final onChanged = widget.onChanged;

    return MergeSemantics(
      key: ValueKey(node.value),
      child: Semantics(
        expanded: canOpen ? open : null,
        selected: onChanged == null ? null : selected,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (_, event) => _key(event, node.value),
          child: CPressable(
            focusNode: _focus[node.value] ??= FocusNode(),
            selected: selected,
            pressedScale: 1,
            onPressed: onChanged != null
                ? () => onChanged(node.value)
                : canOpen
                ? () => _toggle(node)
                : null,
            builder: (context, state) => CSurface(
              style: style.item!,
              // A row without a use isn't unavailable.
              state: state.copyWith(states: const {}),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: isTouchPlatform ? least : 0,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: depth * style.indent!,
                  ),
                  child: Row(
                    spacing: 8,
                    children: [
                      // Opens without choosing the row.
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: canOpen ? () => _toggle(node) : null,
                        child: SizedBox.square(
                          dimension: 20,
                          child: Center(
                            child: _loading.contains(node.value)
                                ? const CSpinner(size: CSize.sm)
                                : !canOpen
                                ? null
                                : CSpringBuilder(
                                    target: open ? 0 : -1,
                                    builder: (context, value, child) =>
                                        Transform.rotate(
                                          angle:
                                              value * 1.5708 * (rtl ? -1 : 1),
                                          child: child,
                                        ),
                                    child: GlyphIcon(
                                      Glyph.chevron,
                                      size: 16,
                                      color: context.colors.muted,
                                    ),
                                  ),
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
                        IconTheme.merge(
                          data: IconThemeData(
                            size: 18,
                            color: context.colors.muted,
                          ),
                          child: DefaultTextStyle.merge(
                            style: TextStyle(color: context.colors.muted),
                            child: trailing,
                          ),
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
