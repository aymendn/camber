import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/form.dart';
import 'package:camber/src/foundation/formatters.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/primitives/field_action.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/form_scope.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/magnifier.dart';
import 'package:camber/src/primitives/on_text.dart';
import 'package:camber/src/primitives/text_selection.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Lets the user type text.
///
/// ```dart
/// CTextField(label: 'Name', onChanged: (value) => name = value)
/// CTextField.password(onChanged: (value) => password = value)
/// CTextField.search(onChanged: filter)
/// CTextField(label: 'Notes', maxLines: null)   // grows while typing
/// ```
class CTextField extends StatefulWidget {
  /// Creates a text field.
  const new({
    this.controller,
    this.initialValue,
    this.focusNode,
    this.label,
    this.description,
    this.error,
    this.placeholder,
    this.leading,
    this.trailing,
    this.clearable = false,
    this.variant = CFieldVariant.surface,
    this.size = CSize.md,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
    this.onTapOutside,
    this.autocorrect = true,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.prefixText,
    this.suffixText,
    this.validator,
    this.style,
    super.key,
  }) : _kind = _Kind.text,
       assert(
         minLines == null || maxLines == null || minLines <= maxLines,
         'minLines is more than maxLines.',
       ),
       assert(
         controller == null || initialValue == null,
         'Put the initial text in the controller.',
       );

  /// Creates a field that hides what is typed, with a button to show it.
  const new password({
    this.controller,
    this.initialValue,
    this.focusNode,
    this.label = 'Password',
    this.description,
    this.error,
    this.placeholder,
    this.leading,
    this.variant = CFieldVariant.surface,
    this.size = CSize.md,
    this.enabled = true,
    this.autofocus = false,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.onChanged,
    this.onSubmitted,
    this.onTapOutside,
    this.validator,
    this.style,
    super.key,
  }) : _kind = _Kind.password,
       assert(
         controller == null || initialValue == null,
         'Put the initial text in the controller.',
       ),
       trailing = null,
       clearable = false,
       readOnly = false,
       obscureText = true,
       maxLines = 1,
       minLines = null,
       maxLength = null,
       keyboardType = TextInputType.visiblePassword,
       textCapitalization = TextCapitalization.none,
       inputFormatters = null,
       onCleared = null,
       autocorrect = false,
       textAlign = TextAlign.start,
       textDirection = null,
       prefixText = null,
       suffixText = null;

  /// Creates a field with a search icon and a button to clear it.
  const new search({
    this.controller,
    this.initialValue,
    this.focusNode,
    this.label,
    this.placeholder,
    this.trailing,
    this.variant = CFieldVariant.inset,
    this.size = CSize.md,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
    this.onTapOutside,
    this.style,
    super.key,
  }) : _kind = _Kind.search,
       assert(
         controller == null || initialValue == null,
         'Put the initial text in the controller.',
       ),
       description = null,
       error = null,
       leading = null,
       clearable = true,
       readOnly = false,
       obscureText = false,
       maxLines = 1,
       minLines = null,
       maxLength = null,
       keyboardType = null,
       textInputAction = TextInputAction.search,
       textCapitalization = TextCapitalization.none,
       autofillHints = null,
       inputFormatters = null,
       autocorrect = true,
       textAlign = TextAlign.start,
       textDirection = null,
       prefixText = null,
       suffixText = null,
       validator = null;

  final _Kind _kind;

  /// Holds the text. You only need one to change the text from outside.
  final TextEditingController? controller;

  /// The text to start with, without a [controller].
  final String? initialValue;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Shown above the field.
  final String? label;

  /// Shown below the field, unless there is an [error].
  final String? description;

  /// What is wrong with the current text. Also highlights the field.
  final String? error;

  /// Shown while the field is empty. "Search" for a search field, unless set.
  final String? placeholder;

  /// Shown before the text, usually an icon.
  final Widget? leading;

  /// Shown after the text, such as an icon or a small button.
  final Widget? trailing;

  /// Whether to show a button that empties the field.
  final bool clearable;

  /// How the field sits on the page.
  final CFieldVariant variant;

  /// How large the field is.
  final CSize size;

  /// Called when the clear button was pressed, after [onChanged].
  final VoidCallback? onCleared;

  /// Called for a tap next to the field, in place of taking the focus away.
  final TapRegionCallback? onTapOutside;

  /// Whether the device may correct what is typed. Never for hidden text.
  final bool autocorrect;

  /// How the text lines up in the field.
  final TextAlign textAlign;

  /// The direction of the text, if it is not that of the page. Phone numbers
  /// and links read from left to right everywhere.
  final TextDirection? textDirection;

  /// Text in front of what is typed, such as `https://`. Not a part of it.
  final String? prefixText;

  /// Text behind what is typed, such as `kg`. Not a part of it.
  final String? suffixText;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// How many lines to show before scrolling. Null for no limit.
  ///
  /// Anything but 1 makes this a text area, which grows from [minLines] as the
  /// user types.
  final int? maxLines;

  /// How many lines to show while there is less text. By default 3, or
  /// [maxLines] if that is less.
  final int? minLines;

  /// The most characters the user can type. Also shows how many there are.
  final int? maxLength;

  /// Which keyboard to show. By default the one that suits a [CMaskFormatter]
  /// or [CCurrencyFormatter] in [inputFormatters].
  final TextInputType? keyboardType;

  /// The action button on the keyboard.
  final TextInputAction? textInputAction;

  /// When the keyboard switches to capitals.
  final TextCapitalization textCapitalization;

  /// What the system can fill in, such as [AutofillHints.email].
  final Iterable<String>? autofillHints;

  /// Restricts or formats what is typed. See [CMaskFormatter] for phone and
  /// card numbers, and [CCurrencyFormatter] for money.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user is done typing.
  final ValueChanged<String>? onSubmitted;

  /// Returns what is wrong with the text, or null. See [CValidators].
  ///
  /// It runs when the `CForm` around the field is submitted.
  final FormFieldValidator<String>? validator;

  /// Changes the look of this field only.
  final CFieldStyle? style;

  @override
  State<CTextField> createState() => _CTextFieldState();
}

enum _Kind { text, password, search }

class _CTextFieldState extends State<CTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  static final _selectionControls = CamberSelectionControls();

  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownController ??= TextEditingController(text: widget.initialValue));
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  bool _showHandles = false;
  late bool _hidden = widget.obscureText;

  /// What [CFormController.reset] goes back to.
  late String _initial = widget.initialValue ?? widget.controller?.text ?? '';

  @override
  void didUpdateWidget(CTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _initial = _controller.text;
    }
    if (oldWidget.obscureText != widget.obscureText) {
      _hidden = widget.obscureText;
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _selectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    final show =
        isTouchPlatform &&
        cause != SelectionChangedCause.keyboard &&
        _controller.text.isNotEmpty &&
        (cause == SelectionChangedCause.longPress ||
            cause == SelectionChangedCause.drag ||
            !selection.isCollapsed ||
            cause == SelectionChangedCause.tap);
    if (show != _showHandles) setState(() => _showHandles = show);
    if (cause == SelectionChangedCause.longPress) {
      editableTextKey.currentState?.bringIntoView(selection.base);
    }
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onCleared?.call();
    _focusNode.requestFocus();
  }

  void _submitted(String text) {
    final onSubmitted = widget.onSubmitted;
    if (onSubmitted != null) return onSubmitted(text);
    // Enter submits a form. On a phone that key only hides the keyboard,
    // because there are usually more fields to come.
    if (!isTouchPlatform) {
      unawaited(FormScope.maybeOf(context)?.submit());
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnText(
      controller: _controller,
      builder: (context, text) => validated<String>(
        value: text,
        validator: widget.validator,
        error: widget.error,
        onReset: () => _controller.text = _initial,
        builder: _build,
      ),
    );
  }

  Widget _build(BuildContext context, String? error) {
    final multiline = widget.maxLines != 1;
    final style = resolveFieldStyle(
      context,
      widget.variant,
      size: widget.size,
      own: widget.style,
      multiline: multiline,
    );
    final maxLength = widget.maxLength;

    return CFieldFrame(
      enabled: widget.enabled,
      label: widget.label,
      labelStyle: style.label,
      description: widget.description,
      error: error,
      counter: maxLength == null
          ? null
          : ExcludeSemantics(
              child: Text('${_controller.text.characters.length}/$maxLength'),
            ),
      child: _field(context, style, wrong: error != null),
    );
  }

  /// The keyboard for the formatters that only take some characters.
  TextInputType? get _keyboardType {
    for (final formatter in widget.inputFormatters ?? const []) {
      if (formatter is CMaskFormatter) return formatter.keyboardType;
      if (formatter is CCurrencyFormatter) return formatter.keyboardType;
    }
    return null;
  }

  /// The buttons that a field brings along.
  Widget? _action(BuildContext context) {
    final labels = CLabels.of(context);
    if (widget._kind == _Kind.password) {
      return FieldAction(
        glyph: _hidden ? Glyph.eye : Glyph.eyeOff,
        label: _hidden ? labels.showPassword : labels.hidePassword,
        onPressed: widget.enabled
            ? () => setState(() => _hidden = !_hidden)
            : null,
      );
    }
    if (!widget.clearable ||
        !widget.enabled ||
        widget.readOnly ||
        _controller.text.isEmpty) {
      return null;
    }
    return FieldAction(
      glyph: Glyph.close,
      label: labels.clear,
      onPressed: _clear,
    );
  }

  Widget _field(
    BuildContext context,
    CFieldStyle style, {
    required bool wrong,
  }) {
    final colors = CTheme.of(context).colors;
    final cursor = wrong ? colors.danger : colors.accent;
    final muted = style.placeholder!.of(context);
    final text = style.text!.copyWith(color: style.foreground!.of(context));
    final multiline = widget.maxLines != 1;
    final search = widget._kind == _Kind.search;
    final leading =
        widget.leading ??
        (search ? const GlyphIcon(Glyph.search, size: 18) : null);
    final trailing = widget.trailing;
    final action = _action(context);
    final placeholder =
        widget.placeholder ?? (search ? CLabels.of(context).search : null);

    final editable = RepaintBoundary(
      child: UnmanagedRestorationScope(
        child: EditableText(
          key: editableTextKey,
          controller: _controller,
          focusNode: _focusNode,
          onTapOutside: widget.onTapOutside ?? (_) => _focusNode.unfocus(),
          autocorrect: widget.autocorrect && !widget.obscureText,
          enableSuggestions: !widget.obscureText,
          textAlign: widget.textAlign,
          textDirection: widget.textDirection,
          readOnly: widget.readOnly || !widget.enabled,
          obscureText: _hidden,
          autofocus: widget.autofocus,
          maxLines: widget.maxLines,
          minLines: multiline
              ? widget.minLines ?? math.min(3, widget.maxLines ?? 3)
              : null,
          keyboardType: widget.keyboardType ?? _keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          autofillHints: widget.autofillHints,
          inputFormatters: [
            ...?widget.inputFormatters,
            if (widget.maxLength case final length?)
              LengthLimitingTextInputFormatter(length),
          ],
          onChanged: widget.onChanged,
          onSubmitted: _submitted,
          onSelectionChanged: _selectionChanged,
          selectionControls: isTouchPlatform ? _selectionControls : null,
          showSelectionHandles: _showHandles,
          contextMenuBuilder: buildContextMenu,
          magnifierConfiguration: textMagnifier,
          rendererIgnoresPointer: true,
          style: text,
          cursorColor: cursor,
          backgroundCursorColor: colors.muted,
          cursorRadius: const Radius.circular(2),
          cursorOpacityAnimates: true,
          selectionColor: cursor.withValues(alpha: .28),
          keyboardAppearance: colors.brightness,
        ),
      ),
    );

    return MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
      child: IgnorePointer(
        ignoring: !widget.enabled,
        child: ExcludeFocus(
          excluding: !widget.enabled,
          child: TextFieldTapRegion(
            child: Semantics(
              container: true,
              label: widget.label ?? (search ? placeholder : null),
              enabled: widget.enabled,
              child: _gestures.buildGestureDetector(
                behavior: HitTestBehavior.opaque,
                child: ListenableBuilder(
                  listenable: _focusNode,
                  builder: (context, child) => FieldBox(
                    style: style,
                    focused: _focusNode.hasFocus,
                    enabled: widget.enabled,
                    readOnly: widget.readOnly,
                    error: wrong,
                    child: child!,
                  ),
                  child: Row(
                    crossAxisAlignment: multiline
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    spacing: 10,
                    children: [
                      ?leading,
                      if (widget.prefixText case final before?)
                        Text(before, style: text.copyWith(color: muted)),
                      Expanded(
                        child: Stack(
                          children: [
                            if (placeholder != null)
                              SizedBox(
                                width: double.infinity,
                                child: Visibility.maintain(
                                  visible: _controller.text.isEmpty,
                                  child: Text(
                                    placeholder,
                                    maxLines: multiline ? null : 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: widget.textAlign,
                                    textDirection: widget.textDirection,
                                    style: text.copyWith(color: muted),
                                  ),
                                ),
                              ),
                            editable,
                          ],
                        ),
                      ),
                      if (widget.suffixText case final after?)
                        Text(after, style: text.copyWith(color: muted)),
                      ?trailing,
                      if (action != null)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: (style.height! - style.padding!.vertical)
                                .clamp(0.0, double.infinity),
                          ),
                          child: action,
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
