import 'package:camber/src/components/chip.dart';
import 'package:camber/src/components/text_field.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A list of removable tags. Enter or a comma commits the draft.
class CChipInput extends StatefulWidget {
  /// Null [onChanged] disables editing.
  const new({
    required this.value,
    required this.onChanged,
    this.label,
    this.placeholder,
    this.error,
    this.separators = const [',', '\n'],
    this.allowDuplicates = false,
    super.key,
  });

  /// Current tags.
  final List<String> value;

  /// Receives a new list when tags change.
  final ValueChanged<List<String>>? onChanged;

  /// Field label.
  final String? label;

  /// Prompt for a new tag.
  final String? placeholder;

  /// Validation message.
  final String? error;

  /// Single-character delimiters. Use an empty list for Enter only.
  final List<String> separators;

  /// Whether identical tags can occur more than once.
  final bool allowDuplicates;
  @override
  State<CChipInput> createState() => _ChipInputState();
}

class _ChipInputState extends State<CChipInput> {
  final _draft = TextEditingController();
  final _focus = FocusNode();
  @override
  void dispose() {
    _draft.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _commit(String text, {bool submit = false}) {
    if (_draft.value.composing.isValid && !_draft.value.composing.isCollapsed) {
      return;
    }
    final parts = widget.separators.isEmpty
        ? [text]
        : text.split(RegExp(widget.separators.map(RegExp.escape).join('|')));
    if (!submit && parts.length == 1) return;
    final rest = submit ? '' : parts.removeLast();
    final next = widget.value.toList();
    for (final part in parts) {
      final tag = part.trim();
      if (tag.isNotEmpty && (widget.allowDuplicates || !next.contains(tag))) {
        next.add(tag);
      }
    }
    _draft.value = TextEditingValue(
      text: rest,
      selection: TextSelection.collapsed(offset: rest.length),
    );
    if (submit) _focus.requestFocus();
    if (next.length != widget.value.length) widget.onChanged?.call(next);
  }

  void _remove(int i) =>
      widget.onChanged?.call(widget.value.toList()..removeAt(i));
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (widget.value.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (i, tag) in widget.value.indexed)
                CChip(
                  tag,
                  onRemoved: widget.onChanged == null ? null : () => _remove(i),
                ),
            ],
          ),
        ),
      Focus(
        canRequestFocus: false,
        onKeyEvent: (_, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              _draft.text.isEmpty &&
              widget.value.isNotEmpty &&
              widget.onChanged != null) {
            _remove(widget.value.length - 1);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: CTextField(
          controller: _draft,
          focusNode: _focus,
          enabled: widget.onChanged != null,
          label: widget.label,
          placeholder: widget.placeholder,
          error: widget.error,
          onChanged: _commit,
          onSubmitted: (text) => _commit(text, submit: true),
        ),
      ),
    ],
  );
}
