import 'dart:async';

import 'package:camber/src/components/dialog.dart';
import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/list.dart';
import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CCommandPalette].
@immutable
class CCommandPaletteStyle extends CStyle<CCommandPaletteStyle> {
  /// Creates a partial style.
  const new({
    this.dialog,
    this.search,
    this.item,
    this.section,
    this.empty,
    this.gap,
    this.maxHeight,
  });

  /// The dialog around it, when opened with [CCommandPalette.show].
  final CDialogStyle? dialog;

  /// The search field.
  final CFieldStyle? search;

  /// Each command. The chosen one is `selected`.
  final CPartStyle? item;

  /// The font and color of the title of a group.
  final TextStyle? section;

  /// The font and color of the text without any results.
  final TextStyle? empty;

  /// The space below the search field.
  final double? gap;

  /// The most the results take. More of them scroll.
  final double? maxHeight;

  @override
  CCommandPaletteStyle merge(CCommandPaletteStyle closer) =>
      CCommandPaletteStyle(
        dialog: mergeStyle(dialog, closer.dialog),
        search: mergeStyle(search, closer.search),
        item: CPartStyle.merge(item, closer.item),
        section: section?.merge(closer.section) ?? closer.section,
        empty: empty?.merge(closer.empty) ?? closer.empty,
        gap: closer.gap ?? gap,
        maxHeight: closer.maxHeight ?? maxHeight,
      );

  @override
  List<Object?> get props => [
    dialog,
    search,
    item,
    section,
    empty,
    gap,
    maxHeight,
  ];
}

/// A searchable action with a typed result.
@immutable
class CCommand<T> {
  /// Adds optional hidden search terms to a visible label.
  const new(
    this.value,
    this.label, {
    this.keywords = const [],
    this.description,
    this.group,
    this.shortcut,
    this.leading,
    this.trailing,
    this.color,
    this.enabled = true,
  });

  /// Result of choosing this command.
  final T value;

  /// Visible name.
  final String label;

  /// Other words that match this command.
  final List<String> keywords;

  /// Shown below the [label]. Its words match too.
  final String? description;

  /// The title it is listed under, together with the others that have the same.
  final String? group;

  /// The keys that do the same, such as `⌘S`. It is only shown: listen for the
  /// keys in your app.
  final String? shortcut;

  /// Usually an icon.
  final Widget? leading;

  /// Shown at the end, instead of the [shortcut].
  final Widget? trailing;

  /// Tints the command, such as [CColor.danger] for deleting.
  final CColor? color;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Finds commands for a text, here or on a server.
typedef CCommandSearch<T> = FutureOr<List<CCommand<T>>> Function(String query);

/// Searchable actions with arrow-key navigation and Enter to choose.
class CCommandPalette<T> extends StatefulWidget {
  /// Embeds a palette in a page.
  const new({
    required this.onSelected,
    this.commands = const [],
    this.onSearch,
    this.placeholder,
    this.empty,
    this.autofocus = true,
    this.style,
    super.key,
  });

  /// Shows a modal palette. Dismissing it returns null.
  static Future<R?> show<R>(
    BuildContext context, {
    List<CCommand<R>> commands = const [],
    CCommandSearch<R>? onSearch,
    String? placeholder,
    Widget? empty,
    CCommandPaletteStyle? style,
  }) => CDialog.show<R>(
    context,
    builder: (context) => _Modal(
      style: style,
      child: CCommandPalette<R>(
        commands: commands,
        onSearch: onSearch,
        placeholder: placeholder,
        empty: empty,
        style: style,
        onSelected: (value) {
          // Never closes the page behind it.
          if (ModalRoute.of(context)?.isCurrent ?? false) {
            Navigator.of(context).pop(value);
          }
        },
      ),
    ),
  );

  /// Available commands in priority order.
  final List<CCommand<T>> commands;

  /// Finds more commands while the user types. They come after the matching
  /// [commands]. It waits until the user stops typing, and drops answers that
  /// come too late.
  final CCommandSearch<T>? onSearch;

  /// Called on click or Enter.
  final ValueChanged<T> onSelected;

  /// Search prompt.
  final String? placeholder;

  /// Shown when nothing matches, instead of a short text.
  final Widget? empty;

  /// Whether the search field gets the focus at once.
  final bool autofocus;

  /// Changes the look of this palette only.
  final CCommandPaletteStyle? style;

  @override
  State<CCommandPalette<T>> createState() => _PaletteState<T>();
}

CCommandPaletteStyle _resolve(BuildContext context, CCommandPaletteStyle? own) {
  final theme = CTheme.of(context);
  final muted = theme.colors.muted;
  return theme.style(
    CCommandPaletteStyle(
      item: const .new(radius: .md),
      section: theme.text.sm.medium.copyWith(color: muted),
      empty: theme.text.base.copyWith(color: muted),
      gap: 8,
      maxHeight: 320,
    ),
    own,
  );
}

/// Like a dialog, except that only the results scroll.
class _Modal extends StatelessWidget {
  const new({required this.style, required this.child});

  final CCommandPaletteStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dialog = resolveDialogStyle(
      context,
      own: _resolve(context, style).dialog,
      padding: const EdgeInsets.all(12),
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: CLabels.of(context).search,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: dialog.maxWidth!),
        child: CSurface(style: dialog.panel!, child: child),
      ),
    );
  }
}

class _PaletteState<T> extends State<CCommandPalette<T>> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  final GlobalKey _active = GlobalKey();

  int _index = 0;
  List<CCommand<T>> _found = const [];
  bool _loading = false;
  int _search = 0;
  Timer? _waiting;

  /// Enter can arrive as a key and as an action of the keyboard.
  bool _entered = false;

  @override
  void dispose() {
    _waiting?.cancel();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _changed(String query) {
    _entered = false;
    _waiting?.cancel();
    _search++;
    final searches = widget.onSearch != null && query.trim().isNotEmpty;
    setState(() {
      _index = 0;
      _loading = searches;
      if (!searches) _found = const [];
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    if (searches) {
      _waiting = Timer(
        const Duration(milliseconds: 200),
        () => _find(query.trim()),
      );
    }
  }

  Future<void> _find(String query) async {
    final search = ++_search;
    var found = <CCommand<T>>[];
    try {
      found = await widget.onSearch!(query);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'camber',
          context: ErrorDescription('while running CCommandPalette.onSearch'),
        ),
      );
    }
    if (!mounted || search != _search) return;
    setState(() {
      _found = found;
      _loading = false;
    });
  }

  /// What matches, with the commands of a group together.
  List<CCommand<T>> _results() {
    final terms = _text.text.toLowerCase().trim().split(RegExp(r'\s+'));
    final groups = <String?, List<CCommand<T>>>{};
    void add(CCommand<T> command) =>
        (groups[command.group] ??= []).add(command);
    for (final command in widget.commands) {
      final words = [
        command.label,
        ?command.description,
        ...command.keywords,
      ].join(' ').toLowerCase();
      if (terms.every(words.contains)) add(command);
    }
    _found.forEach(add);
    return [for (final group in groups.values) ...group];
  }

  /// The chosen one, or -1. Skips those that can't be used.
  int _selected(List<CCommand<T>> results) {
    if (results.isEmpty) return -1;
    final from = _index.clamp(0, results.length - 1);
    final after = results.indexWhere((command) => command.enabled, from);
    return after >= 0
        ? after
        : results.lastIndexWhere((command) => command.enabled, from);
  }

  void _go(int index, int count) {
    setState(() => _index = index);
    _reveal(count);
  }

  /// Scrolls to the chosen one, which may be too far away to be built yet.
  void _reveal(int count, [int tries = 4]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final position = _scroll.position;
      final target = _active.currentContext?.findRenderObject();
      if (target != null) {
        // The title of its group comes along.
        if (_index == 0) return _scroll.jumpTo(0);
        for (final policy in [
          ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ]) {
          position.ensureVisible(target, alignmentPolicy: policy).ignore();
        }
      } else if (tries > 0) {
        _scroll.jumpTo(
          count < 2 ? 0 : position.maxScrollExtent * _index / (count - 1),
        );
        setState(() {});
        _reveal(count, tries - 1);
      }
    });
  }

  KeyEventResult _key(KeyEvent event, List<CCommand<T>> results) {
    final key = event.logicalKey;
    final enter =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;
    if (event is KeyUpEvent) {
      if (enter) _entered = false;
      return KeyEventResult.ignored;
    }
    // Keys belong to the keyboard while it suggests characters.
    final composing = _text.value.composing;
    if (composing.isValid && !composing.isCollapsed) {
      return KeyEventResult.ignored;
    }
    if (enter) {
      if (event is KeyDownEvent) {
        _entered = true;
        _choose(results);
      }
      return KeyEventResult.handled;
    }
    final usable = [
      for (final (i, command) in results.indexed)
        if (command.enabled) i,
    ];
    if (usable.isEmpty) return KeyEventResult.ignored;
    final now = usable.indexOf(_selected(results));
    final int next;
    switch (key) {
      case LogicalKeyboardKey.arrowDown:
        next = (now + 1) % usable.length;
      case LogicalKeyboardKey.arrowUp:
        next = (now - 1) % usable.length;
      // In a text, these move the cursor.
      case LogicalKeyboardKey.home when _text.text.isEmpty:
        next = 0;
      case LogicalKeyboardKey.end when _text.text.isEmpty:
        next = usable.length - 1;
      default:
        return KeyEventResult.ignored;
    }
    _go(usable[next], results.length);
    return KeyEventResult.handled;
  }

  void _choose(List<CCommand<T>> results) {
    final selected = _selected(results);
    if (selected >= 0) widget.onSelected(results[selected].value);
  }

  @override
  Widget build(BuildContext context) {
    final style = _resolve(context, widget.style);
    final results = _results();
    final selected = _selected(results);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _key(event, results),
      // Pressing a command must not take the focus from the search.
      child: TextFieldTapRegion(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CTextField.search(
              controller: _text,
              autofocus: widget.autofocus,
              placeholder: widget.placeholder ?? CLabels.of(context).search,
              trailing: _loading ? const CSpinner(size: CSize.sm) : null,
              style: style.search,
              onChanged: _changed,
              onSubmitted: (_) {
                if (!_entered) _choose(results);
                _entered = false;
              },
            ),
            SizedBox(height: style.gap),
            if (results.isNotEmpty)
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: style.maxHeight!),
                  child: ListView.builder(
                    controller: _scroll,
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: results.length,
                    itemBuilder: (context, i) => _row(
                      style,
                      results[i],
                      title: i == 0 || results[i - 1].group != results[i].group
                          ? results[i].group
                          : null,
                      index: i,
                      selected: i == selected,
                    ),
                  ),
                ),
              )
            else if (!_loading)
              Semantics(
                liveRegion: true,
                child:
                    widget.empty ??
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 24,
                      ),
                      child: Text(
                        CLabels.of(context).noResults,
                        textAlign: TextAlign.center,
                        style: style.empty,
                      ),
                    ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    CCommandPaletteStyle style,
    CCommand<T> command, {
    required String? title,
    required int index,
    required bool selected,
  }) {
    final shortcut = command.shortcut;
    final row = MouseRegion(
      // Only when the mouse moves, not when the list scrolls below it.
      onHover: (_) {
        if (command.enabled && !selected) setState(() => _index = index);
      },
      child: ExcludeFocus(
        child: CListItem(
          command.label,
          key: selected ? _active : null,
          style: CListStyle(item: style.item),
          description: command.description,
          leading: command.leading,
          trailing:
              command.trailing ?? (shortcut == null ? null : Text(shortcut)),
          color: command.color,
          enabled: command.enabled,
          selected: selected,
          chevron: false,
          onPressed: () => widget.onSelected(command.value),
        ),
      ),
    );
    if (title == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, index == 0 ? 4 : 12, 16, 4),
            child: Text(title, style: style.section),
          ),
        ),
        row,
      ],
    );
  }
}
