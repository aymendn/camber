import 'dart:async';

import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/select.dart';
import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/option.dart';
import 'package:camber/src/primitives/menu_panel.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A text field that suggests options while the user types.
///
/// ```dart
/// CAutocomplete(
///   label: 'City',
///   onSearch: (text) async => [
///     for (final city in await api.cities(text)) COption(city, value: city),
///   ],
///   onSelected: (value) => setState(() => city = value),
/// )
/// ```
///
/// Any text is allowed, and [onChanged] tells about it. To choose only from
/// what exists, use a `CSelect` with `searchable`.
class CAutocomplete<T extends Object> extends StatefulWidget {
  /// Creates a field with suggestions.
  const new({
    required this.onSearch,
    required this.onSelected,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.label,
    this.description,
    this.error,
    this.placeholder,
    this.leading,
    this.minLength = 1,
    this.variant = CFieldVariant.surface,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.style,
    super.key,
  });

  /// Finds suggestions for a text, here or on a server.
  ///
  /// It waits until the user stops typing, and drops answers that come too
  /// late.
  final COptionSearch<T> onSearch;

  /// Called when a suggestion was chosen. Its label is in the field by then.
  final ValueChanged<T> onSelected;

  /// Holds the text. You only need one to change the text from outside, for
  /// example to clear it in [onSelected].
  final TextEditingController? controller;

  /// The text to start with, without a [controller].
  final String? initialValue;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Shown above the field.
  final String? label;

  /// Shown below the field, unless there is an [error].
  final String? description;

  /// What is wrong with the text. Also highlights the field.
  final String? error;

  /// Shown while the field is empty.
  final String? placeholder;

  /// Shown before the text, usually an icon.
  final Widget? leading;

  /// How much text it takes to suggest something. With 0, there are
  /// suggestions as soon as the field has the focus.
  final int minLength;

  /// How the field sits on the page.
  final CFieldVariant variant;

  /// Whether the field can be used.
  final bool enabled;

  /// Called with every change of the text.
  final ValueChanged<String>? onChanged;

  /// Called when the user is done without choosing a suggestion.
  final ValueChanged<String>? onSubmitted;

  /// Returns what is wrong with the text, or null. See `CValidators`.
  final FormFieldValidator<String>? validator;

  /// Changes the look of this field and its suggestions only.
  final CSelectStyle? style;

  @override
  State<CAutocomplete<T>> createState() => _CAutocompleteState<T>();
}

class _CAutocompleteState<T extends Object> extends State<CAutocomplete<T>> {
  final _popup = CPopupController();
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  List<COption<T>> _options = const [];
  bool _loading = false;
  int _search = 0;
  Timer? _waiting;
  int _highlighted = -1;

  TextEditingController get _text =>
      widget.controller ??
      (_ownText ??= TextEditingController(text: widget.initialValue));
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(CAutocomplete<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_focusChanged);
      _focus.addListener(_focusChanged);
    }
  }

  @override
  void dispose() {
    _waiting?.cancel();
    _focus.removeListener(_focusChanged);
    _ownFocus?.dispose();
    _ownText?.dispose();
    _popup.dispose();
    super.dispose();
  }

  void _focusChanged() {
    if (!_focus.hasFocus) return _close();
    if (widget.minLength == 0 && _text.text.isEmpty) unawaited(_find(''));
  }

  void _close() {
    _waiting?.cancel();
    _search++;
    _popup.close();
    if (_loading) setState(() => _loading = false);
  }

  void _changed(String text) {
    widget.onChanged?.call(text);
    if (text.trim().length < widget.minLength) return _close();
    _waiting?.cancel();
    setState(() => _loading = true);
    _waiting = Timer(const Duration(milliseconds: 250), () => _find(text));
  }

  Future<void> _find(String text) async {
    final search = ++_search;
    setState(() => _loading = true);
    var options = <COption<T>>[];
    try {
      options = await widget.onSearch(text.trim());
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'camber',
          context: ErrorDescription('while running CAutocomplete.onSearch'),
        ),
      );
    }
    if (!mounted || search != _search) return;
    setState(() {
      _loading = false;
      _options = options;
      _highlighted = -1;
    });
    options.isEmpty || !_focus.hasFocus ? _popup.close() : _popup.open();
  }

  void _choose(COption<T> option) {
    _text.value = TextEditingValue(
      text: option.label,
      selection: TextSelection.collapsed(offset: option.label.length),
    );
    _close();
    widget.onChanged?.call(option.label);
    widget.onSelected(option.value);
  }

  void _move(int by) {
    final usable = [
      for (final (index, option) in _options.indexed)
        if (option.enabled) index,
    ];
    if (usable.isEmpty) return;
    final now = usable.indexOf(_highlighted);
    final next = now < 0 ? (by > 0 ? 0 : usable.length - 1) : now + by;
    setState(() => _highlighted = usable[next % usable.length]);
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (!_popup.isOpen) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _move(1);
      case LogicalKeyboardKey.arrowUp:
        _move(-1);
      case LogicalKeyboardKey.escape:
        _close();
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when _highlighted >= 0:
        _choose(_options[_highlighted]);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _submitted(String text) {
    if (_popup.isOpen && _highlighted >= 0) {
      return _choose(_options[_highlighted]);
    }
    _close();
    widget.onSubmitted?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final style = CTheme.of(context).style(const CSelectStyle(), widget.style);
    final menu = resolveMenuStyle(context, outer: style.menu);
    return CPopup(
      controller: _popup,
      matchWidth: true,
      takesFocus: false,
      maxWidth: menu.maxWidth!,
      maxHeight: menu.maxHeight!,
      builder: (context, popup) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _key,
        child: CTextField(
          controller: _text,
          focusNode: _focus,
          label: widget.label,
          description: widget.description,
          error: widget.error,
          placeholder: widget.placeholder,
          leading: widget.leading,
          trailing: _loading ? const CSpinner(size: CSize.sm) : null,
          variant: widget.variant,
          enabled: widget.enabled,
          onChanged: _changed,
          onSubmitted: _submitted,
          validator: widget.validator,
          style: style.field,
        ),
      ),
      // Touching a suggestion must not take the focus from the text.
      content: (context) => TextFieldTapRegion(
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: CLabels.of(context).suggestions,
          child: MenuScope(
            style: menu,
            close: _close,
            child: MenuPanel(
              style: menu,
              children: [
                for (final (index, option) in _options.indexed)
                  MenuRow(
                    key: ValueKey(option.value),
                    style: menu,
                    label: option.label,
                    description: option.description,
                    leading: option.leading,
                    enabled: option.enabled,
                    highlighted: index == _highlighted,
                    onHighlight: () => setState(() => _highlighted = index),
                    onPressed: () => _choose(option),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
