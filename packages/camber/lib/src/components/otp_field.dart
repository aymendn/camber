import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/form.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/text_selection.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [COtpField].
@immutable
class COtpFieldStyle extends CStyle<COtpFieldStyle> {
  /// Creates a partial style.
  const new({this.cell, this.width, this.gap});

  /// Each box. Every kind of field follows [CFieldStyle] in the theme.
  final CFieldStyle? cell;

  /// The largest width of a box.
  final double? width;

  /// The space between boxes.
  final double? gap;

  @override
  COtpFieldStyle merge(COtpFieldStyle closer) => COtpFieldStyle(
    cell: closer.cell == null ? cell : cell?.merge(closer.cell!) ?? closer.cell,
    width: closer.width ?? width,
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [cell, width, gap];
}

/// Lets the user enter a short code, such as one sent by text message.
///
/// The code can be pasted, and the system offers to fill it in when it arrives.
///
/// ```dart
/// COtpField(label: 'Enter the code', onCompleted: verify);
/// ```
class COtpField extends StatefulWidget {
  /// Creates a code field.
  const new({
    this.length = 6,
    this.groupLength,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.label,
    this.description,
    this.error,
    this.validator,
    this.variant = CFieldVariant.surface,
    this.semanticLabel,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.digitsOnly = true,
    this.onChanged,
    this.onCompleted,
    this.style,
    super.key,
  }) : assert(length > 0, 'A code needs at least one character.'),
       assert(
         groupLength == null || groupLength > 0,
         'A group needs at least one character.',
       ),
       assert(
         controller == null || initialValue == null,
         'Put the initial code in the controller.',
       );

  /// How many characters the code has.
  final int length;

  /// How many characters to show before a dash, such as 3 for `123-456`. Null
  /// for no dashes.
  final int? groupLength;

  /// Holds the code. The field makes its own if there is none.
  final TextEditingController? controller;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// The code to start with, without a [controller].
  final String? initialValue;

  /// Shown above the field.
  final String? label;

  /// Shown below the field, unless there is an [error].
  final String? description;

  /// What is wrong with the code. Also highlights the field.
  final String? error;

  /// Returns what is wrong with the code, or null. See `CValidators`.
  final FormFieldValidator<String>? validator;

  /// How the field sits on the page.
  final CFieldVariant variant;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the code can only be read and copied.
  final bool readOnly;

  /// Names the field for screen readers. By default, they read the [label].
  final String? semanticLabel;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Whether to hide the code, for PINs.
  final bool obscureText;

  /// Whether to accept only 0 to 9, or any letter as well.
  final bool digitsOnly;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the last character is entered.
  final ValueChanged<String>? onCompleted;

  /// Changes the look of this field only.
  final COtpFieldStyle? style;

  @override
  State<COtpField> createState() => _COtpFieldState();
}

class _COtpFieldState extends State<COtpField> {
  final GlobalKey<EditableTextState> _editable = GlobalKey();
  // A timer, since an animation would keep the screen busy while waiting.
  final ValueNotifier<bool> _caretShown = ValueNotifier(true);
  Timer? _blink;
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  String _last = '';

  /// What [CFormController.reset] goes back to.
  String _initial = '';

  /// Whether the whole code is selected, to copy or replace it.
  bool _all = false;

  /// Where the menu was asked for.
  Offset? _menuAt;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownController ??= TextEditingController(text: widget.initialValue));
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _last = _initial = _controller.text;
    _controller.addListener(_edited);
    _focusNode.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(COtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldController = oldWidget.controller ?? _ownController;
    if (oldController != _controller) {
      oldController?.removeListener(_edited);
      _last = _controller.text;
      _controller.addListener(_edited);
    }
    final oldNode = oldWidget.focusNode ?? _ownFocusNode;
    if (oldNode != _focusNode) {
      oldNode?.removeListener(_focusChanged);
      _focusNode.addListener(_focusChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_edited);
    _focusNode.removeListener(_focusChanged);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    _blink?.cancel();
    _caretShown.dispose();
    super.dispose();
  }

  void _focusChanged() => setState(_restartBlink);

  void _restartBlink() {
    _blink?.cancel();
    _caretShown.value = true;
    if (!_focusNode.hasFocus || stillOf(context)) return;
    _blink = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _caretShown.value = !_caretShown.value,
    );
  }

  void _edited() {
    final value = _controller.value;
    final end = TextSelection.collapsed(offset: value.text.length);
    final all =
        !value.selection.isCollapsed &&
        value.selection.start == 0 &&
        value.selection.end == value.text.length;
    if (all != _all) setState(() => _all = all);
    // Otherwise it edits the end, because that is where the caret is shown.
    if (value.selection.isValid && !all && value.selection != end) {
      _controller.selection = end;
      return;
    }
    if (value.text == _last) return;
    setState(() => _last = value.text);
    // The caret stays visible while typing.
    _restartBlink();
  }

  void _changed(String code) {
    widget.onChanged?.call(code);
    if (code.length == widget.length) widget.onCompleted?.call(code);
  }

  void _showMenu(Offset at) {
    _menuAt = at;
    _focusNode.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _editable.currentState?.showToolbar(),
    );
  }

  @override
  Widget build(BuildContext context) => validated<String>(
    // Built again by [_edited].
    value: _controller.text,
    validator: widget.validator,
    error: widget.error,
    onReset: () => _controller.text = _initial,
    builder: _build,
  );

  Widget _build(BuildContext context, String? error) {
    final theme = CTheme.of(context);
    final style = theme.style(
      COtpFieldStyle(
        cell: .new(
          text: theme.text.lg.semibold.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        width: 46,
        gap: 8,
      ),
      widget.style,
    );
    final cell = resolveFieldStyle(context, widget.variant, outer: style.cell);
    final touch = isTouchPlatform;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return CFieldFrame(
      enabled: widget.enabled,
      label: widget.label,
      labelStyle: cell.label,
      description: widget.description,
      error: error,
      child: MouseRegion(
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
                label: widget.semanticLabel ?? widget.label,
                enabled: widget.enabled,
                currentValueLength: _controller.text.length,
                maxValueLength: widget.length,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: () {
                    _editable.currentState?.hideToolbar();
                    _editable.currentState?.requestKeyboard();
                  },
                  onLongPressStart: touch
                      ? (details) => _showMenu(details.globalPosition)
                      : null,
                  onSecondaryTapUp: touch
                      ? null
                      : (details) => _showMenu(details.globalPosition),
                  child: Stack(
                    children: [
                      // Codes read left to right in every language.
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: ExcludeSemantics(
                          child: _slots(
                            context,
                            style,
                            cell,
                            wrong: error != null,
                            rtl: rtl,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0,
                          alwaysIncludeSemantics: true,
                          child: EditableText(
                            key: _editable,
                            controller: _controller,
                            focusNode: _focusNode,
                            onTapOutside: (_) => _focusNode.unfocus(),
                            readOnly: !widget.enabled || widget.readOnly,
                            autofocus: widget.autofocus,
                            obscureText: widget.obscureText,
                            enableSuggestions: false,
                            autocorrect: false,
                            keyboardType: widget.digitsOnly
                                ? TextInputType.number
                                : TextInputType.visiblePassword,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                widget.digitsOnly
                                    ? RegExp('[0-9]')
                                    : RegExp('[0-9a-zA-Z]'),
                              ),
                              LengthLimitingTextInputFormatter(widget.length),
                            ],
                            onChanged: _changed,
                            contextMenuBuilder: (context, state) =>
                                buildContextMenu(context, state, at: _menuAt),
                            rendererIgnoresPointer: true,
                            style: cell.text!,
                            cursorColor: const Color(0x00000000),
                            backgroundCursorColor: const Color(0x00000000),
                            keyboardAppearance: theme.colors.brightness,
                          ),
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

  Widget _slots(
    BuildContext context,
    COtpFieldStyle style,
    CFieldStyle cell, {
    required bool wrong,
    required bool rtl,
  }) {
    final colors = CTheme.of(context).colors;
    final group = widget.groupLength;
    // The last box stays active when the code is complete.
    final active = math.min(_controller.text.length, widget.length - 1);
    return Row(
      // The boxes start where the page does.
      mainAxisAlignment: rtl ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        for (var i = 0; i < widget.length; i++) ...[
          if (i > 0) SizedBox(width: style.gap),
          if (group != null && i > 0 && i % group == 0) ...[
            DecoratedBox(
              decoration: boxShape(radius: 1, color: colors.controlBorder),
              child: const SizedBox(width: 8, height: 2),
            ),
            SizedBox(width: style.gap),
          ],
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: style.width!),
              child: _slot(
                cell,
                i,
                active:
                    _focusNode.hasFocus &&
                    (_all ? i < _controller.text.length : i == active),
                wrong: wrong,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _slot(
    CFieldStyle style,
    int index, {
    required bool active,
    required bool wrong,
  }) {
    final colors = CTheme.of(context).colors;
    final code = _controller.text;
    final filled = index < code.length;
    final still = stillOf(context);
    return FieldBox(
      style: style,
      focused: active,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      error: wrong,
      padding: EdgeInsets.zero,
      child: Center(
        heightFactor: 1,
        child: AnimatedSwitcher(
          duration: Duration(milliseconds: still ? 0 : 180),
          reverseDuration: Duration(milliseconds: still ? 0 : 100),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, .35),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: filled
              ? Text(
                  widget.obscureText ? '•' : code[index],
                  key: ValueKey(widget.obscureText ? '•' : code[index]),
                )
              : active
              ? _Caret(
                  shown: _caretShown,
                  color: wrong ? colors.danger : colors.accent,
                )
              : const SizedBox(height: 28),
        ),
      ),
    );
  }
}

class _Caret extends StatelessWidget {
  const new({required this.shown, required this.color});

  final ValueListenable<bool> shown;
  final Color color;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: shown,
    builder: (context, shown, child) =>
        Opacity(opacity: shown ? 1 : 0, child: child),
    child: SizedBox(
      height: 28,
      child: Center(
        widthFactor: 1,
        child: DecoratedBox(
          decoration: boxShape(radius: 1, color: color),
          child: const SizedBox(width: 2, height: 20),
        ),
      ),
    ),
  );
}
