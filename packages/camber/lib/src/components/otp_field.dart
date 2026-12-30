import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/text_selection.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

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
    this.focusNode,
    this.label,
    this.description,
    this.error,
    this.variant = CTextFieldVariant.primary,
    this.enabled = true,
    this.autofocus = false,
    this.obscureText = false,
    this.digitsOnly = true,
    this.onChanged,
    this.onCompleted,
    this.style,
    super.key,
  }) : assert(length > 0, 'A code needs at least one character.');

  /// How many characters the code has.
  final int length;

  /// How many characters to show before a dash, such as 3 for `123-456`. Null
  /// for no dashes.
  final int? groupLength;

  /// Holds the code. The field makes its own if there is none.
  final TextEditingController? controller;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Shown above the field.
  final String? label;

  /// Shown below the field, unless there is an [error].
  final String? description;

  /// What is wrong with the code. Also highlights the field.
  final String? error;

  /// How the field sits on the page.
  final CTextFieldVariant variant;

  /// Whether the field can be used.
  final bool enabled;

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

  /// Changes the look of the boxes of this field only. Themes set it together
  /// with the one of text fields, so that they always match.
  final CTextFieldStyle? style;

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

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _last = _controller.text;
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
    if (!_focusNode.hasFocus || MediaQuery.disableAnimationsOf(context)) return;
    _blink = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _caretShown.value = !_caretShown.value,
    );
  }

  void _edited() {
    final value = _controller.value;
    final end = TextSelection.collapsed(offset: value.text.length);
    // Always edits the end, because that is where the caret is shown.
    if (value.selection.isValid && value.selection != end) {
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

  void _showMenu() {
    _focusNode.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _editable.currentState?.showToolbar(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = resolveFieldStyle(context, widget.variant, widget.style);
    final text = style.textStyle!;
    final touch = isTouchPlatform;

    return FieldFrame(
      enabled: widget.enabled,
      label: widget.label,
      description: widget.description,
      error: widget.error,
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.basic,
        child: IgnorePointer(
          ignoring: !widget.enabled,
          child: TextFieldTapRegion(
            child: Semantics(
              container: true,
              label: widget.label,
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
                onLongPress: touch ? _showMenu : null,
                onSecondaryTap: touch ? null : _showMenu,
                child: Stack(
                  children: [
                    // Codes read left to right in every language.
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: ExcludeSemantics(child: _slots(context, style)),
                    ),
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0,
                        alwaysIncludeSemantics: true,
                        child: EditableText(
                          key: _editable,
                          controller: _controller,
                          focusNode: _focusNode,
                          readOnly: !widget.enabled,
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
                          contextMenuBuilder: buildContextMenu,
                          rendererIgnoresPointer: true,
                          style: text.copyWith(color: style.foreground),
                          cursorColor: const Color(0x00000000),
                          backgroundCursorColor: const Color(0x00000000),
                          keyboardAppearance: CTheme.of(context).brightness,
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
    );
  }

  Widget _slots(BuildContext context, CTextFieldStyle style) {
    final colors = CTheme.of(context).colors;
    final group = widget.groupLength;
    // The last box stays active when the code is complete.
    final active = math.min(_controller.text.length, widget.length - 1);
    return Row(
      children: [
        for (var i = 0; i < widget.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          if (group != null && i > 0 && i % group == 0) ...[
            DecoratedBox(
              decoration: boxShape(radius: 1, color: colors.controlBorder),
              child: const SizedBox(width: 8, height: 2),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 46),
              child: _slot(
                context,
                style,
                i,
                active: _focusNode.hasFocus && i == active,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _slot(
    BuildContext context,
    CTextFieldStyle style,
    int index, {
    required bool active,
  }) {
    final colors = CTheme.of(context).colors;
    final danger = widget.error == null
        ? null
        : colors.tone(CColor.danger).solid;
    final code = _controller.text;
    final filled = index < code.length;
    final text = CTheme.of(context).typography.lg.semibold.copyWith(
      color: style.foreground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return FieldRing(
      visible: active,
      radius: style.radius!,
      color: danger,
      child: DecoratedBox(
        decoration: boxShape(
          radius: style.radius!,
          color: style.background,
          border: danger == null ? style.border : BorderSide(color: danger),
          shadows: style.shadows,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: style.height!),
          child: Center(
            heightFactor: 1,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              reverseDuration: const Duration(milliseconds: 100),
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
                      style: text,
                    )
                  : active
                  ? _Caret(shown: _caretShown, color: danger ?? colors.accent)
                  : const SizedBox(height: 28),
            ),
          ),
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
