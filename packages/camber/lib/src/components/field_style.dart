import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/theme/style.dart';
import 'package:flutter/widgets.dart';

/// How a field sits on the page.
enum CFieldVariant {
  /// Raised, for forms on the page.
  surface,

  /// A translucent inset, for forms inside cards and dialogs.
  inset,

  /// Only an outline.
  outline,
}

/// The look of everything that is filled in: text, number and date fields, and
/// selects. In a theme, it changes all of them at once.
///
/// ```dart
/// CFieldStyle(radius: .sm, focused: .new(border: .new(.accent, width: 2)))
/// ```
@immutable
class CFieldStyle extends CStyle<CFieldStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.placeholder,
    this.border,
    this.shadow,
    this.radius,
    this.height,
    this.padding,
    this.text,
    this.label,
    this.hovered,
    this.focused,
    this.disabled,
    this.error,
    this.readOnly,
    this.sizes,
    this.variants,
  });

  /// The fill.
  final CColor? background;

  /// What is filled in.
  final CColor? foreground;

  /// The placeholder and the icons.
  final CColor? placeholder;

  /// The outline.
  final CBorder? border;

  /// The elevation.
  final CShadow? shadow;

  /// The corners. [CRadius.md] by default.
  final CRadius? radius;

  /// The height of a single line. Grows if large text needs more room.
  final double? height;

  /// The space around the text.
  final EdgeInsetsGeometry? padding;

  /// The font of what is filled in.
  final TextStyle? text;

  /// The font of the label above the field.
  final TextStyle? label;

  /// While a mouse is over it.
  final CStateStyle? hovered;

  /// While it is being filled in. A border here replaces the focus ring.
  final CStateStyle? focused;

  /// While it can't be used.
  final CStateStyle? disabled;

  /// While something is wrong with the value.
  final CStateStyle? error;

  /// Changes for a field that only shows its text.
  final CStateStyle? readOnly;

  /// More changes for one size.
  final Map<CSize, CFieldStyle>? sizes;

  /// More changes for one variant.
  final Map<CFieldVariant, CFieldStyle>? variants;

  @override
  CFieldStyle merge(CFieldStyle closer) => _merge(
    closer,
    (a, b) => CStateStyle.layer(
      a,
      b,
      repaints: false,
      refills: closer.background != null,
    ),
  );

  CFieldStyle _merge(
    CFieldStyle closer,
    CStateStyle? Function(CStateStyle? a, CStateStyle? b) state,
  ) => CFieldStyle(
    background: closer.background ?? background,
    foreground: closer.foreground ?? foreground,
    placeholder: closer.placeholder ?? placeholder,
    border: closer.border ?? border,
    shadow: closer.shadow ?? shadow,
    radius: closer.radius ?? radius,
    height: closer.height ?? height,
    padding: closer.padding ?? padding,
    text: text?.merge(closer.text) ?? closer.text,
    label: label?.merge(closer.label) ?? closer.label,
    hovered: state(hovered, closer.hovered),
    focused: state(focused, closer.focused),
    disabled: CStateStyle.merge(disabled, closer.disabled),
    error: CStateStyle.merge(error, closer.error),
    readOnly: CStateStyle.merge(readOnly, closer.readOnly),
    sizes: mergeStyles(sizes, closer.sizes),
    variants: mergeStyles(variants, closer.variants),
  );

  @override
  CFieldStyle select(List<Enum> when) {
    var style = this;
    for (final part in [
      sizes?[when.whereType<CSize>().firstOrNull],
      variants?[when.whereType<CFieldVariant>().firstOrNull],
    ]) {
      if (part != null) style = style._merge(part, CStateStyle.merge);
    }
    return style;
  }

  @override
  List<Object?> get props => [
    background,
    foreground,
    placeholder,
    border,
    shadow,
    radius,
    height,
    padding,
    text,
    label,
    hovered,
    focused,
    disabled,
    error,
    readOnly,
    sizes,
    variants,
  ];
}
