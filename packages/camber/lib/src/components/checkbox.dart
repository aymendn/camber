import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/primitives/control_row.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CCheckbox].
@immutable
class CCheckboxStyle extends CStyle<CCheckboxStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.activeBackground,
    this.checkColor,
    this.border,
    this.size,
    this.radius,
    this.shadows,
  });

  /// The box while unchecked.
  final Color? background;

  /// The box while checked.
  final Color? activeBackground;

  /// The check mark.
  final Color? checkColor;

  /// The outline while unchecked.
  final BorderSide? border;

  /// The width and height.
  final double? size;

  /// The corner radius.
  final double? radius;

  /// The elevation while unchecked.
  final List<BoxShadow>? shadows;

  @override
  CCheckboxStyle merge(CCheckboxStyle? other) => other == null
      ? this
      : CCheckboxStyle(
          background: other.background ?? background,
          activeBackground: other.activeBackground ?? activeBackground,
          checkColor: other.checkColor ?? checkColor,
          border: other.border ?? border,
          size: other.size ?? size,
          radius: other.radius ?? radius,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    activeBackground,
    checkColor,
    border,
    size,
    radius,
    ...?shadows,
  ];
}

/// Selects any number of options, or confirms something.
class CCheckbox extends StatelessWidget {
  /// Creates a checkbox. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.invalid = false,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// Whether the box is checked. Null means partly checked.
  final bool? value;

  /// Called with the new value.
  final ValueChanged<bool>? onChanged;

  /// Shown next to the box. Pressing it also toggles the box.
  final Widget? label;

  /// Shown below the [label].
  final Widget? description;

  /// Whether to highlight the box as an error.
  final bool invalid;

  /// Read by screen readers. Give one if there is no [label].
  final String? semanticLabel;

  /// Changes the look of this checkbox only.
  final CCheckboxStyle? style;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final tone = colors.tone(invalid ? CColor.danger : CColor.accent);
    final style = theme.resolveStyle(
      CCheckboxStyle(
        background: colors.field,
        activeBackground: tone.solid,
        checkColor: tone.foreground,
        border: BorderSide(color: invalid ? tone.solid : colors.controlBorder),
        size: 24,
        radius: theme.radii.md,
        shadows: theme.shadows.field,
      ),
      style: this.style,
    );
    final onChanged = this.onChanged;

    return Opacity(
      opacity: onChanged == null ? theme.disabledOpacity : 1,
      child: CPressable(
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
            description: description,
            control: Transform.scale(
              scale: 1 - .08 * state.press,
              child: FocusRing(
                visible: state.focus,
                radius: style.radius!,
                child: _Box(value: value, style: style),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const new({required this.value, required this.style});

  final bool? value;
  final CCheckboxStyle style;

  @override
  Widget build(BuildContext context) => SpringBuilder(
    target: value ?? true ? 1 : 0,
    builder: (context, progress, _) {
      final t = progress.clamp(0.0, 1.0);
      return DecoratedBox(
        decoration: boxShape(
          radius: style.radius!,
          color: style.background,
          border: style.border,
          shadows: style.shadows,
        ),
        child: SizedBox.square(
          dimension: style.size,
          child: Opacity(
            opacity: t,
            child: Transform.scale(
              scale: .8 + .2 * progress,
              child: DecoratedBox(
                decoration: boxShape(
                  radius: style.radius!,
                  color: style.activeBackground,
                ),
                child: Center(
                  child: GlyphIcon(
                    value == null ? Glyph.minus : Glyph.check,
                    size: style.size! * .67,
                    color: style.checkColor,
                    progress: t,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
