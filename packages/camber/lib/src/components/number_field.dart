import 'dart:async';

import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/text_selection.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CNumberField].
@immutable
class CNumberFieldStyle extends CStyle<CNumberFieldStyle> {
  /// Creates a partial style.
  const new({this.field, this.buttonColor, this.compactWidth});

  /// Overrides the shared text field style.
  final CTextFieldStyle? field;

  /// The color of the minus and plus signs.
  final Color? buttonColor;

  /// The preferred width in compact mode.
  final double? compactWidth;

  @override
  CNumberFieldStyle merge(CNumberFieldStyle? other) => other == null
      ? this
      : CNumberFieldStyle(
          field: field?.merge(other.field) ?? other.field,
          buttonColor: other.buttonColor ?? buttonColor,
          compactWidth: other.compactWidth ?? compactWidth,
        );

  @override
  List<Object?> get props => [field, buttonColor, compactWidth];
}

/// A number you can type or adjust in steps. Typed edits are rounded and
/// clamped when submitted or when focus leaves the field.
///
/// ```dart
/// CNumberField(label: 'Guests', min: 1, max: 8,
///   value: guests, onChanged: (n) => setState(() => guests = n))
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
    this.semanticLabel,
    this.compact = false,
    this.variant = CTextFieldVariant.primary,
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
  final T value;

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

  /// Read instead of [label]. Useful in compact mode.
  final String? semanticLabel;

  /// Gives an inline quantity control a short width and hides the label.
  final bool compact;

  /// How the field sits on its surface.
  final CTextFieldVariant variant;

  /// Controls keyboard focus.
  final FocusNode? focusNode;

  /// Changes the look of this field only.
  final CNumberFieldStyle? style;

  @override
  State<CNumberField<T>> createState() => _NumberState<T>();
}

class _NumberState<T extends num> extends State<CNumberField<T>>
    with SingleTickerProviderStateMixin {
  final _editable = GlobalKey<EditableTextState>();
  final _ownFocus = FocusNode();
  FocusNode get _focus => widget.focusNode ?? _ownFocus;
  late final _text = TextEditingController(text: _format(widget.value));
  late final _roll = AnimationController.unbounded(vsync: this);
  Timer? _timer;
  bool get _enabled => widget.onChanged != null;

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
    return n != null && n.isFinite ? n : widget.value.toDouble();
  }

  void _write(num n) {
    final text = _format(n);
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
  void didUpdateWidget(CNumberField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus).removeListener(_focusChanged);
      _focus.addListener(_focusChanged);
    }
    if (!_enabled) _timer?.cancel();
    if (!_enabled ||
        oldWidget.value != widget.value ||
        oldWidget.decimals != widget.decimals) {
      _write(widget.value);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _focus.removeListener(_focusChanged);
    _ownFocus.dispose();
    _roll.dispose();
    _text.dispose();
    super.dispose();
  }

  void _focusChanged() {
    if (!_focus.hasFocus) _commit(_draft);
  }

  void _commit(num n, {bool roll = false}) {
    if (!_enabled) return;
    final next = _normalize(n);
    _write(next);
    if (next == widget.value) return;
    if (roll) {
      _roll.value = next > widget.value ? 6 : -6;
      _roll.springTo(context, 0);
    }
    widget.onChanged!((T == int ? next.round() : next) as T);
  }

  /// The first tap selects the number, so typing replaces it. The next ones
  /// place the caret.
  void _tap(TapUpDetails details) {
    if (_focus.hasFocus) {
      _editable.currentState!.renderEditable.selectPositionAt(
        from: details.globalPosition,
        cause: SelectionChangedCause.tap,
      );
      // Brings back a keyboard that was put away.
      _editable.currentState!.requestKeyboard();
      return;
    }
    _focus.requestFocus();
    _text.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _text.text.length,
    );
  }

  void _step(int steps) => _commit(_draft + steps * widget.step, roll: true);

  void _repeat(int steps, int tick) {
    _timer?.cancel();
    if (!_enabled || _normalize(_draft + steps * widget.step) == _draft) return;
    _step(steps);
    _timer = Timer(
      Duration(milliseconds: (165 - tick * 14).clamp(48, 165)),
      () => _repeat(steps, tick + 1),
    );
  }

  Widget _button(int steps, Color color, bool enabled) {
    final theme = CTheme.of(context);
    return ExcludeFocus(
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
                child: DecoratedBox(
                  decoration: boxShape(
                    radius: theme.radii.lg,
                    color: color.withValues(
                      alpha: (.06 * state.hover + .1 * state.press).clamp(0, 1),
                    ),
                  ),
                  child: Center(
                    child: Opacity(
                      opacity: enabled ? 1 : theme.disabledOpacity,
                      child: Stack(
                        children: [
                          GlyphIcon(Glyph.minus, color: color, size: 22),
                          if (steps > 0)
                            RotatedBox(
                              quarterTurns: 1,
                              child: GlyphIcon(
                                Glyph.minus,
                                color: color,
                                size: 22,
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.resolveStyle(
      CNumberFieldStyle(buttonColor: colors.foreground, compactWidth: 148),
      when: [widget.variant],
      style: widget.style,
    );
    final field = resolveFieldStyle(context, widget.variant, style.field);
    final danger = widget.error == null
        ? null
        : colors.tone(CColor.danger).solid;
    final min = widget.min;
    final max = widget.max;
    final input = CallbackShortcuts(
      bindings: {
        if (_enabled) ...{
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
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: _tap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Center(
                child: AnimatedBuilder(
                  animation: _roll,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, _roll.value),
                    child: child,
                  ),
                  child: EditableText(
                    key: _editable,
                    controller: _text,
                    // Taps are handled by [_tap].
                    rendererIgnoresPointer: true,
                    focusNode: _focus,
                    readOnly: !_enabled,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    keyboardType: TextInputType.numberWithOptions(
                      signed: min == null || min < 0,
                      decimal: widget.decimals > 0,
                    ),
                    style: field.textStyle!.copyWith(
                      color: field.foreground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    cursorColor: danger ?? colors.accent,
                    backgroundCursorColor: colors.muted,
                    selectionColor: colors.accent.withValues(alpha: .25),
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
    );
    final frame = FieldFrame(
      enabled: _enabled,
      label: widget.compact ? null : widget.label,
      description: widget.description,
      error: widget.error,
      child: ListenableBuilder(
        listenable: _focus,
        builder: (context, child) => FieldRing(
          visible: _focus.hasFocus,
          radius: field.radius!,
          color: danger,
          child: child!,
        ),
        child: TextFieldTapRegion(
          child: DecoratedBox(
            decoration: boxShape(
              radius: field.radius!,
              color: field.background,
              shadows: field.shadows,
              border: danger == null ? field.border : BorderSide(color: danger),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: widget.compact ? 44 : field.height!,
              ),
              child: ValueListenableBuilder(
                valueListenable: _text,
                child: input,
                builder: (context, _, child) {
                  final up = _normalize(_draft + widget.step);
                  final down = _normalize(_draft - widget.step);
                  final plus = _enabled && up > _draft;
                  final minus = _enabled && down < _draft;
                  return MergeSemantics(
                    child: Semantics(
                      label: widget.semanticLabel ?? widget.label,
                      enabled: _enabled,
                      increasedValue: plus ? _format(up) : null,
                      decreasedValue: minus ? _format(down) : null,
                      onIncrease: plus ? () => _step(1) : null,
                      onDecrease: minus ? () => _step(-1) : null,
                      child: Row(
                        children: [
                          _button(-1, style.buttonColor!, minus),
                          Expanded(child: child!),
                          _button(1, style.buttonColor!, plus),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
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
