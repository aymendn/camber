import 'package:camber/src/components/form.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/control_row.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CCheckbox].
@immutable
class CCheckboxStyle extends CStyle<CCheckboxStyle> {
  /// Creates a partial style.
  const new({this.box, this.check, this.label});

  /// The box. It is `selected` while checked.
  final CPartStyle? box;

  /// The check mark. Readable on the box by default.
  final CColor? check;

  /// The font of the label.
  final TextStyle? label;

  @override
  CCheckboxStyle merge(CCheckboxStyle closer) => CCheckboxStyle(
    box: CPartStyle.merge(box, closer.box),
    check: closer.check ?? check,
    label: label?.merge(closer.label) ?? closer.label,
  );

  @override
  List<Object?> get props => [box, check, label];
}

/// Selects any number of options, or confirms something.
///
/// ```dart
/// CCheckbox(
///   label: 'I agree',
///   value: agreed,
///   onChanged: (value) => setState(() => agreed = value),
/// )
/// ```
class CCheckbox extends StatelessWidget {
  /// Creates a checkbox. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.error,
    this.validator,
    this.color,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _child = null;

  /// Creates a checkbox with any widget as its label.
  const new custom({
    required Widget this._child,
    required this.value,
    required this.onChanged,
    this.error,
    this.validator,
    this.color,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : label = null,
       description = null;

  final Widget? _child;

  /// Whether the box is checked. Null means partly checked.
  final bool? value;

  /// Called with the new value.
  final ValueChanged<bool>? onChanged;

  /// Shown next to the box. Pressing it also toggles the box.
  final String? label;

  /// Shown below the [label].
  final String? description;

  /// What is wrong. Also highlights the box.
  final String? error;

  /// Returns what is wrong with the value, or null. See [CValidators].
  final FormFieldValidator<bool>? validator;

  /// The box while checked. The accent by default.
  final CColor? color;

  /// Read by screen readers. Give one if there is no [label].
  final String? semanticLabel;

  /// Changes the look of this checkbox only.
  final CCheckboxStyle? style;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => validated<bool>(
    value: value,
    validator: validator,
    error: error,
    builder: _build,
  );

  CCheckboxStyle _resolveStyle(CThemeValues theme, {required bool wrong}) {
    final color = wrong ? CColor.danger : this.color;
    return theme.style(
      CCheckboxStyle(
        box: .new(
          background: .field,
          border: .new(.from(theme.colors.controlBorder)),
          shadow: .field,
          radius: .sm,
          size: const .square(24),
          selected: const .new(
            background: .accent,
            border: .none,
            shadow: .none,
          ),
          // The whole row fades already.
          disabled: const .new(opacity: 1),
        ),
        label: theme.text.base.medium,
      ),
      style,
      const [],
      color == null
          ? null
          : CCheckboxStyle(
              box: .new(
                border: wrong ? .new(color) : null,
                selected: .new(color: color, border: .none),
              ),
            ),
    );
  }

  Widget _build(BuildContext context, String? error) {
    final theme = CTheme.of(context);
    final normalStyle = _resolveStyle(theme, wrong: false);
    final errorStyle = _resolveStyle(theme, wrong: true);
    final normalBox = normalStyle.box!;
    final errorBox = errorStyle.box!;
    final normalBorder =
        normalBox.border?.resolve(theme.colors) ?? BorderSide.none;
    final errorBorder =
        errorBox.border?.resolve(theme.colors) ?? BorderSide.none;
    final onChanged = this.onChanged;

    return ErrorBelow(
      error: error,
      child: Opacity(
        opacity: onChanged == null ? theme.disabledOpacity : 1,
        child: CPressable(
          haptic: CHaptic.selection,
          onPressed: onChanged == null
              ? null
              : () => onChanged(!(value ?? false)),
          button: false,
          selected: value ?? true,
          pressedScale: 1,
          semanticLabel: semanticLabel,
          focusNode: focusNode,
          autofocus: autofocus,
          builder: (context, state) => Semantics(
            checked: value ?? false,
            mixed: value == null,
            child: ControlRow(
              label: label,
              labelStyle: normalStyle.label,
              description: description,
              control: Transform.scale(
                scale: 1 - .08 * state.press,
                child: CSpringBuilder(
                  target: error == null ? 0 : 1,
                  spring: CSpring.move,
                  builder: (context, wrong, child) {
                    final t = wrong.clamp(0.0, 1.0);
                    final box = t <= 0
                        ? normalBox
                        : t >= 1
                        ? errorBox
                        : CPartStyle.merge(
                            normalBox,
                            CPartStyle(
                              border: CBorder(
                                CColor.from(
                                  CLook.fade(
                                    normalBorder.color,
                                    errorBorder.color,
                                    t,
                                  ),
                                ),
                                width:
                                    normalBorder.width +
                                    (errorBorder.width - normalBorder.width) *
                                        t,
                              ),
                            ),
                          )!;
                    return CSurface(style: box, state: state, child: child);
                  },
                  child: Transform.scale(
                    scale: .7 + .3 * state.selected,
                    child: GlyphIcon(
                      value == null ? Glyph.minus : Glyph.check,
                      size: (normalBox.size?.shortestSide ?? 24) * .67,
                      color: normalStyle.check?.of(context),
                      progress: state.selected,
                    ),
                  ),
                ),
              ),
              child: _child,
            ),
          ),
        ),
      ),
    );
  }
}
