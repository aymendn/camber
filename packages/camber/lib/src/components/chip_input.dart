import 'dart:async';

import 'package:camber/src/components/chip.dart';
import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/form.dart';
import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/primitives/field_action.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/form_scope.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/text_selection.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CChipInput].
@immutable
class CChipInputStyle extends CStyle<CChipInputStyle> {
  /// Creates a partial style.
  const new({this.field, this.chip, this.gap});

  /// The box to type in.
  final CFieldStyle? field;

  /// Each tag.
  final CChipStyle? chip;

  /// The space between tags.
  final double? gap;

  @override
  CChipInputStyle merge(CChipInputStyle closer) => CChipInputStyle(
    field: mergeStyle(field, closer.field),
    chip: mergeStyle(chip, closer.chip),
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [field, chip, gap];
}

/// A list of removable tags. Enter or a comma commits the draft.
class CChipInput extends StatefulWidget {
  /// Null [onChanged] disables editing.
  const new({
    required this.value,
    required this.onChanged,
    this.focusNode,
    this.label,
    this.description,
    this.placeholder,
    this.error,
    this.separators = const [',', '\n'],
    this.allowDuplicates = false,
    this.onDuplicate,
    this.max,
    this.inline = false,
    this.clearable = false,
    this.commitOnBlur = false,
    this.autofocus = false,
    this.variant = CFieldVariant.surface,
    this.validator,
    this.style,
    super.key,
  }) : assert(max == null || max > 0, 'Allow at least one tag.');

  /// Current tags.
  final List<String> value;

  /// Receives a new list when tags change.
  final ValueChanged<List<String>>? onChanged;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Field label.
  final String? label;

  /// Shown below the field, unless there is an [error].
  final String? description;

  /// Prompt for a new tag.
  final String? placeholder;

  /// Validation message.
  final String? error;

  /// What ends a tag. Use an empty list for Enter only.
  final List<String> separators;

  /// Whether identical tags can occur more than once.
  final bool allowDuplicates;

  /// Called with a tag that was not added because it is there already. If it
  /// was the only one, it stays in the field to be changed.
  final ValueChanged<String>? onDuplicate;

  /// The most tags there can be, which also shows how many there are. What
  /// doesn't fit stays in the field.
  final int? max;

  /// Whether tags are inside of the field, before the text, instead of above.
  final bool inline;

  /// Whether to show a button that removes all tags.
  final bool clearable;

  /// Whether leaving the field adds what was typed.
  final bool commitOnBlur;

  /// Whether the field gets the focus at once.
  final bool autofocus;

  /// How the field sits on the page.
  final CFieldVariant variant;

  /// Returns what is wrong with the tags, or null. See `CForm`.
  final FormFieldValidator<List<String>>? validator;

  /// Changes the look of this field only.
  final CChipInputStyle? style;

  @override
  State<CChipInput> createState() => _ChipInputState();
}

class _ChipInputState extends State<CChipInput> {
  final _draft = TextEditingController();
  late final List<String> _initial;
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  bool get _enabled => widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _initial = widget.value;
    _focus.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(CChipInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_focusChanged);
      _focus.addListener(_focusChanged);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _ownFocus?.dispose();
    _draft.dispose();
    super.dispose();
  }

  void _focusChanged() {
    if (!mounted) return;
    setState(() {});
    if (!_focus.hasFocus && widget.commitOnBlur && _enabled) {
      _commit(_draft.text, all: true);
    }
  }

  /// Without the empty ones, which would match between all characters.
  Iterable<String> get _separators =>
      widget.separators.where((separator) => separator.isNotEmpty);

  /// Adds the tags in [text]. What follows the last separator stays, unless
  /// [all] of it is done.
  void _commit(String text, {bool all = false}) {
    final composing = _draft.value.composing;
    if (composing.isValid && !composing.isCollapsed) return;
    final separators = _separators.map(RegExp.escape).join('|');
    final parts = separators.isEmpty ? [text] : text.split(RegExp(separators));
    if (!all && parts.length == 1) return;
    var rest = all ? '' : parts.removeLast();
    final next = widget.value.toList();
    final over = <String>[];
    String? duplicate;
    for (final part in parts) {
      final tag = part.trim();
      if (tag.isEmpty) continue;
      if (!widget.allowDuplicates && next.contains(tag)) {
        duplicate = tag;
        widget.onDuplicate?.call(tag);
      } else if (widget.max case final max? when next.length >= max) {
        over.add(tag);
      } else {
        next.add(tag);
      }
    }
    final added = next.length != widget.value.length;
    if (over.isNotEmpty) {
      rest = [...over, if (rest.isNotEmpty) rest].join(' ');
    } else if (duplicate != null && !added && rest.trim().isEmpty) {
      rest = duplicate;
    }
    _draft.value = TextEditingValue(
      text: rest,
      selection: TextSelection.collapsed(offset: rest.length),
    );
    if (added) widget.onChanged?.call(next);
  }

  void _submit(String text) {
    if (text.trim().isEmpty) {
      // Nothing to add, so Enter does what it does in other fields.
      if (!isTouchPlatform) unawaited(FormScope.maybeOf(context)?.submit());
      return;
    }
    _commit(text, all: true);
    _focus.requestFocus();
  }

  void _remove(int i) =>
      widget.onChanged?.call(widget.value.toList()..removeAt(i));

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    // Not while the key is held, which only empties the text.
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _draft.text.isEmpty &&
        widget.value.isNotEmpty &&
        _enabled) {
      _remove(widget.value.length - 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => validated<List<String>>(
    value: widget.value,
    validator: widget.validator,
    error: widget.error,
    onReset: () {
      _draft.clear();
      widget.onChanged?.call(_initial);
    },
    builder: _build,
  );

  Widget _build(BuildContext context, String? error) {
    final style = CTheme.of(context)
        .style(const CChipInputStyle(gap: 6), widget.style);
    final field = resolveFieldStyle(
      context,
      widget.variant,
      outer: style.field,
    );
    final gap = style.gap!;
    final max = widget.max;
    final labels = CLabels.of(context);
    final chips = [
      for (final (i, tag) in widget.value.indexed)
        CChip(
          tag,
          style: style.chip,
          onRemoved: _enabled ? () => _remove(i) : null,
        ),
    ];
    final inline = widget.inline && chips.isNotEmpty;
    final text = _text(field);
    final padding = field.padding!.resolve(Directionality.of(context));
    return CFieldFrame(
      enabled: _enabled,
      label: widget.label,
      labelStyle: field.label,
      description: widget.description,
      error: error,
      counter: max == null
          ? null
          : Text(
              '${labels.formatNumber(widget.value.length)}/'
              '${labels.formatNumber(max)}',
            ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget.inline && chips.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(spacing: gap, runSpacing: gap, children: chips),
            ),
          GestureDetector(
            key: const ValueKey('box'),
            excludeFromSemantics: true,
            onTap: _enabled ? _focus.requestFocus : null,
            child: FieldBox(
              style: field,
              focused: _focus.hasFocus,
              enabled: _enabled,
              error: error != null,
              padding: inline
                  ? padding.copyWith(top: 8, bottom: 8)
                  : field.padding,
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    // The same widgets with and without tags, so that typing
                    // goes on when the first one appears.
                    child: Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (inline) ...chips,
                        ConstrainedBox(
                          key: const ValueKey('text'),
                          constraints: BoxConstraints(
                            minWidth: inline ? 80 : double.infinity,
                          ),
                          child: IntrinsicWidth(child: text),
                        ),
                      ],
                    ),
                  ),
                  if (widget.clearable && _enabled && chips.isNotEmpty)
                    FieldAction(
                      glyph: Glyph.close,
                      label: labels.clear,
                      onPressed: () {
                        widget.onChanged?.call(const []);
                        _focus.requestFocus();
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Only the text. The box around it also holds the tags.
  Widget _text(CFieldStyle field) {
    final separator = _separators
        .where((separator) => separator != '\n')
        .firstOrNull;
    return MergeSemantics(
      child: Semantics(
        label: widget.label,
        // The frame fades everything at once.
        child: CTheme(
          data: const CThemeData(disabledOpacity: 1),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _key,
            child: CTextField(
              controller: _draft,
              focusNode: _focus,
              autofocus: widget.autofocus,
              enabled: _enabled,
              placeholder: widget.value.isEmpty || !widget.inline
                  ? widget.placeholder
                  : null,
              inputFormatters: [
                // A field of one line would drop the breaks of a pasted list.
                if (separator != null && _separators.contains('\n'))
                  FilteringTextInputFormatter.deny(
                    RegExp(r'\r?\n'),
                    replacementString: separator,
                  ),
              ],
              onChanged: _commit,
              onSubmitted: _submit,
              style: CFieldStyle(
                background: CColor.transparent,
                foreground: field.foreground,
                placeholder: field.placeholder,
                border: CBorder.none,
                shadow: CShadow.none,
                radius: CRadius.none,
                height: 0,
                padding: EdgeInsets.zero,
                text: field.text,
                hovered: const .new(background: CColor.transparent),
                focused: const .new(border: CBorder.none),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
