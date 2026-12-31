import 'package:camber/src/components/dialog.dart';
import 'package:camber/src/components/list.dart';
import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A searchable action with a typed result.
class CCommand<T> {
  /// Adds optional hidden search terms to a visible label.
  const new(
    this.value,
    this.label, {
    this.keywords = const [],
    this.leading,
    this.trailing,
  });

  /// Result of choosing this command.
  final T value;

  /// Visible name.
  final String label;

  /// Other words that match this command.
  final List<String> keywords;

  /// Usually an icon.
  final Widget? leading;

  /// Usually a shortcut hint.
  final Widget? trailing;
}

/// Searchable actions with arrow-key navigation and Enter to choose.
class CCommandPalette<T> extends StatefulWidget {
  /// Embeds a palette in a page.
  const new({
    required this.commands,
    required this.onSelected,
    this.placeholder,
    super.key,
  });

  /// Shows a modal palette. Dismissing it returns null.
  static Future<R?> show<R>(
    BuildContext context, {
    required List<CCommand<R>> commands,
    String? placeholder,
  }) => CDialog.show<R>(
    context,
    builder: (context) => CDialog(
      child: CCommandPalette<R>(
        commands: commands,
        placeholder: placeholder,
        onSelected: (value) => Navigator.of(context).pop(value),
      ),
    ),
  );

  /// Available commands in priority order.
  final List<CCommand<T>> commands;

  /// Called on click or Enter.
  final ValueChanged<T> onSelected;

  /// Search prompt.
  final String? placeholder;
  @override
  State<CCommandPalette<T>> createState() => _PaletteState<T>();
}

class _PaletteState<T> extends State<CCommandPalette<T>> {
  String _query = '';
  int _index = 0;
  final GlobalKey _active = GlobalKey();
  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_active.currentContext case final context?) {
        Scrollable.ensureVisible(context, alignment: .5);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final terms = _query.toLowerCase().trim().split(RegExp(r'\s+'));
    final results = widget.commands.where((command) {
      final haystack = [
        command.label,
        ...command.keywords,
      ].join(' ').toLowerCase();
      return terms.every(haystack.contains);
    }).toList();
    final selected = results.isEmpty ? -1 : _index.clamp(0, results.length - 1);
    void move(int delta) {
      if (results.isEmpty) return;
      setState(() => _index = (selected + delta) % results.length);
      _reveal();
    }

    void choose() {
      if (selected >= 0) widget.onSelected(results[selected].value);
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): choose,
        const SingleActivator(LogicalKeyboardKey.numpadEnter): choose,
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => move(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => move(-1),
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CTextField.search(
            autofocus: true,
            placeholder: widget.placeholder ?? CLabels.of(context).search,
            onChanged: (q) {
              setState(() {
                _query = q;
                _index = 0;
              });
              _reveal();
            },
            onSubmitted: (_) => choose(),
          ),
          const SizedBox(height: 8),
          if (results.isEmpty)
            Text(CLabels.of(context).noResults)
          else
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final (i, command) in results.indexed)
                        CListItem(
                          command.label,
                          key: i == selected ? _active : null,
                          style: const CListStyle(item: .new(radius: .md)),
                          leading: command.leading,
                          trailing: command.trailing,
                          selected: i == selected,
                          chevron: false,
                          onPressed: () => widget.onSelected(command.value),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
