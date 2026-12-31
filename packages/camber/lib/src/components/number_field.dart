import 'dart:async';

import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/form.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/form_scope.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/magnifier.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/primitives/text_selection.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CNumberField].
@immutable
class CNumberFieldStyle extends CStyle<CNumberFieldStyle> {
  /// Creates a partial style.
  const new({this.field, this.button, this.compactWidth});

  /// The field. Every kind of field follows [CFieldStyle] in the theme.
  final CFieldStyle? field;

  /// The minus and plus buttons.
  final CPartStyle? button;

  /// The preferred width in compact mode.
  final double? compactWidth;

  @override
  CNumberFieldStyle merge(CNumberFieldStyle closer) => CNumberFieldStyle(
    field: closer.field == null
        ? field
        : field?.merge(closer.field!) ?? closer.field,
    button: CPartStyle.merge(button, closer.button),
    compactWidth: closer.compactWidth ?? compactWidth,
  );

  @override
  List<Object?> get props => [field, button, compactWidth];
}

/// A number you can type or adjust in steps. Typed edits are rounded and
/// clamped when submitted or when focus leaves the field.
///
/// ```dart
/// CNumberField(label: 'Guests', min: 1, max: 8,
///   value: guests, onChanged: (value) => setState(() => guests = value))
/// ```
///
/// Works with whole numbers and, with [decimals], with a [double].
class CNumberField<T extends num> extends StatefulWidget {
  /// Creates a number field. Use a [step] representable at [decimals].
  const new({
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.decimals = 0,
    this.label,
    this.description,
    this.error,
    this.validator,
    this.semanticLabel,
    this.compact = false,
    this.readOnly = false,
    this.placeholder,
    this.prefixText,
    this.suffixText,
    this.onSubmitted,
    this.onCleared,
    this.variant = CFieldVariant.surface,
    this.focusNode,
    this.style,
    super.key,
  }) : assert(
         min == null || max == null || min <= max,
         'min must not exceed max.',
       ),
       assert(
         step > 0 && step < double.infinity,
         'step must be positive and finite.',
       ),
       assert(
         decimals >= 0 && decimals <= 20,
         'Use between 0 and 20 decimal places.',
       ),
       assert(decimals == 0 || T != int, 'An int has no decimals.');

  /// The current number.
  final T? value;

  /// Receives a committed number. Null disables the field.
  final ValueChanged<T>? onChanged;

  /// Lower limit and Home key destination.
  final num? min;

  /// Upper limit and End key destination.
  final num? max;

  /// Amount per press. Page Up and Page Down take ten steps.
  final num step;

  /// Decimal places to keep and display.
  final int decimals;

  /// Text above the field.
  final String? label;

  /// Help below the field.
  final String? description;

  /// Replaces [description] when invalid.
  final String? error;

  /// Returns what is wrong with the number, or null. See `CValidators`.
  final FormFieldValidator<T>? validator;

  /// Read instead of [label]. Useful in compact mode.
  final String? semanticLabel;

  /// Gives an inline quantity control a short width and hides the label.
  final bool compact;

  /// Whether the number can only be read and selected.
  final bool readOnly;

  /// Shown while there is no value.
  final String? placeholder;

  /// Text in front of the number, such as `€`.
  final String? prefixText;

  /// Text behind the number, such as `kg`.
  final String? suffixText;

  /// Called with the number when the user presses Enter or the key on the
  /// keyboard for it. By default, Enter submits the form on a computer.
  final ValueChanged<T>? onSubmitted;

  /// Lets the user empty the field, and is called when they do. Set the value
  /// to null then. Without it, an empty field goes back to the last number.
  final VoidCallback? onCleared;

  /// How the field sits on its surface.
  final CFieldVariant variant;

  /// Controls keyboard focus.
  final FocusNode? focusNode;

  /// Changes the look of this field only.
  final CNumberFieldStyle? style;

  @override
  State<CNumberField<T>> createState() => _NumberState<T>();
}

class _NumberState<T extends num> extends State<CNumberField<T>>
    with SingleTickerProviderStateMixin
    implements TextSelectionGestureDetectorBuilderDelegate {
  static final _selectionControls = CamberSelectionControls();
  late final _gestures = _Gestures(this);
  final _formField = GlobalKey<FormFieldState<T>>();
  VoidCallback? _leaveForm;
  bool _showHandles = false;

  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.onChanged != null;

  final _ownFocus = FocusNode();
  FocusNode get _focus => widget.focusNode ?? _ownFocus;
  late final _text = TextEditingController(text: _formatted(widget.value));
  late final _roll = AnimationController.unbounded(vsync: this);
  Timer? _timer;
  bool get _enabled => widget.onChanged != null;
  bool get _editable => _enabled && !widget.readOnly;

  String _formatted(num? n) => n == null ? '' : _format(n);
  String _format(num n) => n.toStringAsFixed(widget.decimals);
  double _normalize(num n) {
    final rounded = double.parse(_format(n));
    return rounded
        .clamp(
          widget.min ?? double.negativeInfinity,
          widget.max ?? double.infinity,
        )
        .toDouble();
  }

  double get _draft {
    final n = double.tryParse(_text.text.replaceAll(',', '.'));
    return n != null && n.isFinite ? n : widget.value?.toDouble() ?? 0;
  }

  void _write(num? n) {
    final text = _formatted(n);
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _leaveForm?.call();
    _leaveForm = beforeSubmit(context, _settle);
  }

  @override
  void didUpdateWidget(CNumberField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus).removeListener(_focusChanged);
      _focus.addListener(_focusChanged);
    }
    if (!_editable) _timer?.cancel();
    if (!_enabled ||
        oldWidget.value != widget.value ||
        oldWidget.decimals != widget.decimals) {
      _write(widget.value);
    }
  }

  @override
  void dispose() {
    _leaveForm?.call();
    _timer?.cancel();
    _focus.removeListener(_focusChanged);
    _ownFocus.dispose();
    _roll.dispose();
    _text.dispose();
    super.dispose();
  }

  void _focusChanged() {
    if (!_focus.hasFocus) _settle();
  }

  /// Hands over what was typed.
  void _settle() {
    if (!_editable) return;
    if (_text.text.trim().isEmpty) {
      if (widget.value == null) return _write(null);
      if (widget.onCleared case final onCleared?) {
        _formField.currentState?.didChange(null);
        return onCleared();
      }
    }
    if (_text.text != _formatted(widget.value)) _commit(_draft);
  }

  void _submitted(String _) {
    _settle();
    final value = _text.text.isEmpty ? null : _cast(_normalize(_draft));
    if (widget.onSubmitted case final onSubmitted?) {
      if (value != null) onSubmitted(value);
    } else if (!isTouchPlatform) {
      unawaited(FormScope.maybeOf(context)?.submit());
    }
  }

  T _cast(double n) => (T == int ? n.round() : n) as T;

  void _commit(num n, {bool roll = false}) {
    if (!_editable) return;
    final next = _normalize(n);
    _write(next);
    if (next == widget.value) return;
    if (roll) {
      _roll.value = next > (widget.value ?? 0) ? 6 : -6;
      _roll.springTo(context, 0);
    }
    // The form may look at it before this field is built again.
    _formField.currentState?.didChange(_cast(next));
    widget.onChanged!(_cast(next));
  }

  /// The first tap selects the number, so typing replaces it. The next ones
  /// place the caret.
  void _selectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    final show =
        isTouchPlatform &&
        !selection.isCollapsed &&
        cause != SelectionChangedCause.keyboard;
    if (show != _showHandles) setState(() => _showHandles = show);
  }

  /// The number with [CNumberField.prefixText] and the like around it.
  Widget _withAffixes(CFieldStyle style, Widget number) {
    final muted = style.text!.copyWith(color: style.placeholder!.of(context));
    final placeholder = widget.placeholder;
    final before = widget.prefixText;
    final after = widget.suffixText;
    var input = number;
    if (placeholder != null) {
      input = Stack(
        alignment: Alignment.center,
        children: [
          Visibility.maintain(
            visible: _text.text.isEmpty,
            child: Text(
              placeholder,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: muted,
            ),
          ),
          number,
        ],
      );
    }
    if (before == null && after == null) return input;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        if (before != null) Text(before, style: muted),
        Flexible(child: IntrinsicWidth(child: input)),
        if (after != null) Text(after, style: muted),
      ],
    );
  }

  void _step(int steps) => _commit(_draft + steps * widget.step, roll: true);

  void _repeat(int steps, int tick) {
    _timer?.cancel();
    if (!_editable || _normalize(_draft + steps * widget.step) == _draft) {
      return;
    }
    _step(steps);
    _timer = Timer(
      Duration(milliseconds: (165 - tick * 14).clamp(48, 165)),
      () => _repeat(steps, tick + 1),
    );
  }

  Widget _button(int steps, CPartStyle style, {required bool enabled}) =>
      ExcludeFocus(
        child: ExcludeSemantics(
          child: GestureDetector(
            onLongPress: enabled ? () => _repeat(steps, 0) : null,
            onLongPressEnd: (_) => _timer?.cancel(),
            onLongPressCancel: () => _timer?.cancel(),
            child: CPressable(
              onPressed: enabled ? () => _step(steps) : null,
              builder: (context, state) => SizedBox.square(
                dimension: 44,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: CSurface(
                    style: style,
                    // The frame fades already when the whole field is disabled.
                    state: _enabled ? state : state.copyWith(states: const {}),
                    child: Center(
                      child: GlyphIcon(
                        steps > 0 ? Glyph.plus : Glyph.minus,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => validated<T>(
    fieldKey: _formField,
    value: widget.value,
    validator: widget.validator,
    error: widget.error,
    builder: _build,
  );

  Widget _build(BuildContext context, String? error) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.style(
      CNumberFieldStyle(
        field: widget.compact ? const CFieldStyle(height: 44) : null,
        button: const .new(
          background: .transparent,
          foreground: .foreground,
          radius: .scaled(.5),
        ),
        compactWidth: 148,
      ),
      widget.style,
    );
    final field = resolveFieldStyle(
      context,
      widget.variant,
      outer: style.field,
    );
    final cursor = error == null ? colors.accent : colors.danger;
    final min = widget.min;
    final max = widget.max;
    final input = CallbackShortcuts(
      bindings: {
        if (_editable) ...{
          const SingleActivator(LogicalKeyboardKey.arrowUp): () => _step(1),
          const SingleActivator(LogicalKeyboardKey.arrowDown): () => _step(-1),
          const SingleActivator(LogicalKeyboardKey.pageUp): () => _step(10),
          const SingleActivator(LogicalKeyboardKey.pageDown): () => _step(-10),
          if (min != null)
            const SingleActivator(LogicalKeyboardKey.home): () => _commit(min),
          if (max != null)
            const SingleActivator(LogicalKeyboardKey.end): () => _commit(max),
        },
      },
      child: IgnorePointer(
        ignoring: !_enabled,
        child: ExcludeFocus(
          excluding: !_enabled,
          child: _gestures.buildGestureDetector(
            behavior: HitTestBehavior.opaque,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Center(
                child: AnimatedBuilder(
                  animation: _roll,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, _roll.value),
                    child: child,
                  ),
                  child: _withAffixes(
                    field,
                    EditableText(
                      key: editableTextKey,
                      controller: _text,
                      // Taps are handled by [_gestures].
                      rendererIgnoresPointer: true,
                      focusNode: _focus,
                      readOnly: !_editable,
                      onSubmitted: _submitted,
                      onSelectionChanged: _selectionChanged,
                      selectionControls: isTouchPlatform
                          ? _selectionControls
                          : null,
                      showSelectionHandles: _showHandles,
                      magnifierConfiguration: textMagnifier,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.numberWithOptions(
                        signed: min == null || min < 0,
                        decimal: widget.decimals > 0,
                      ),
                      style: field.text!.copyWith(
                        color: field.foreground!.of(context),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      cursorColor: cursor,
                      backgroundCursorColor: colors.muted,
                      selectionColor: cursor.withValues(alpha: .28),
                      keyboardAppearance: colors.brightness,
                      contextMenuBuilder: buildContextMenu,
                      onTapOutside: (_) => _focus.unfocus(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final frame = CFieldFrame(
      enabled: _enabled,
      label: widget.compact ? null : widget.label,
      labelStyle: field.label,
      description: widget.description,
      error: error,
      child: ListenableBuilder(
        listenable: _focus,
        builder: (context, child) => FieldBox(
          style: field,
          focused: _focus.hasFocus,
          enabled: _enabled,
          readOnly: widget.readOnly,
          error: error != null,
          padding: EdgeInsets.zero,
          child: child!,
        ),
        child: TextFieldTapRegion(
          child: ValueListenableBuilder(
            valueListenable: _text,
            child: input,
            builder: (context, _, child) {
              final up = _normalize(_draft + widget.step);
              final down = _normalize(_draft - widget.step);
              // An empty field starts with the first number it takes.
              final empty = _text.text.isEmpty;
              final plus = _editable && (empty || up > _draft);
              final minus = _editable && (empty || down < _draft);
              return MergeSemantics(
                child: Semantics(
                  label: widget.semanticLabel ?? widget.label,
                  enabled: _enabled,
                  // Something that can go up needs a value to start from.
                  value: empty && _editable ? '–' : null,
                  increasedValue: plus ? _format(up) : null,
                  decreasedValue: minus ? _format(down) : null,
                  onIncrease: plus ? () => _step(1) : null,
                  onDecrease: minus ? () => _step(-1) : null,
                  child: Row(
                    children: [
                      _button(-1, style.button!, enabled: minus),
                      Expanded(child: child!),
                      _button(1, style.button!, enabled: plus),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    return widget.compact
        ? Align(
            widthFactor: 1,
            heightFactor: 1,
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(width: style.compactWidth, child: frame),
          )
        : frame;
  }
}

/// Selects the whole number with the first tap, and works like any other field
/// after that.
class _Gestures extends TextSelectionGestureDetectorBuilder {
  new(this._field) : super(delegate: _field);

  final _NumberState<num> _field;
  bool _hadFocus = false;

  @override
  void onTapDown(TapDragDownDetails details) {
    _hadFocus = _field._focus.hasFocus;
    super.onTapDown(details);
  }

  @override
  void onSingleTapUp(TapDragUpDetails details) {
    super.onSingleTapUp(details);
    if (_hadFocus) return;
    _field._focus.requestFocus();
    _field._text.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _field._text.text.length,
    );
  }
}
