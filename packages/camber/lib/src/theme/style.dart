import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The look of one kind of component, such as `CButtonStyle`.
///
/// Every field is optional, and null means "same as before". Put a style in
/// `CThemeData.styles` to change all components of its kind, or on one widget
/// to change only that one. The closest one wins.
///
/// Extend it to make your own components work the same way:
///
/// ```dart
/// class PriceTagStyle extends CStyle<PriceTagStyle> {
///   const PriceTagStyle({this.tag});
///
///   final CPartStyle? tag;
///
///   @override
///   PriceTagStyle merge(PriceTagStyle closer) =>
///       PriceTagStyle(tag: CPartStyle.merge(tag, closer.tag));
///
///   @override
///   List<Object?> get props => [tag];
/// }
/// ```
@immutable
abstract class CStyle<S extends CStyle<S>> {
  /// Allows subclasses to be const.
  const new();

  /// This style with everything that [closer] sets on top.
  S merge(S closer);

  /// All fields, used for equality.
  @protected
  List<Object?> get props;

  /// This style for one variant and size, which a component passes in [when].
  ///
  /// Override it if the style has a map of other styles, such as
  /// `CButtonStyle.sizes`.
  S select(List<Enum> when) => this as S;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CStyle<S> &&
          other.runtimeType == runtimeType &&
          _equals(other.props, props);

  @override
  int get hashCode => Object.hash(
    runtimeType,
    Object.hashAll([
      for (final prop in props)
        if (prop is Map) Object.hashAllUnordered(prop.values) else prop,
    ]),
  );
}

bool _equals(List<Object?> a, List<Object?> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    final (x, y) = (a[i], b[i]);
    if (x is Map && y is Map ? !mapEquals(x, y) : x != y) return false;
  }
  return true;
}

/// Internal. [closer] on top of [style], where either can be missing.
S? mergeStyle<S extends CStyle<S>>(S? style, S? closer) =>
    style == null || closer == null ? closer ?? style : style.merge(closer);

/// Merges the maps of a style, such as its sizes, entry by entry.
Map<K, S>? mergeStyles<K, S extends CStyle<S>>(Map<K, S>? map, Map<K, S>? on) {
  if (map == null || on == null) return on ?? map;
  return {
    ...map,
    for (final MapEntry(:key, :value) in on.entries)
      key: map[key]?.merge(value) ?? value,
  };
}

/// What changes in one state, such as hovered. The same type for every state
/// of every component.
///
/// ```dart
/// CButtonStyle(
///   hovered: .new(background: .pink),
///   disabled: .new(opacity: .3),
/// )
/// ```
///
/// There is no size, padding or radius here, so a state can never make the
/// layout jump.
@immutable
class CStateStyle {
  /// Creates a partial style.
  const new({
    this.color,
    this.background,
    this.foreground,
    this.border,
    this.shadow,
    this.opacity,
    this.scale,
  });

  /// The main color. The background and text follow from it.
  final CColor? color;

  /// The fill.
  final CColor? background;

  /// Text and icons.
  final CColor? foreground;

  /// The outline.
  final CBorder? border;

  /// The elevation.
  final CShadow? shadow;

  /// How see-through it is.
  final double? opacity;

  /// The size it is drawn at.
  final double? scale;

  /// [style] with everything that [closer] sets on top.
  static CStateStyle? merge(CStateStyle? style, CStateStyle? closer) {
    if (style == null || closer == null) return closer ?? style;
    final keep = closer.color == null;
    return CStateStyle(
      color: closer.color ?? style.color,
      background: closer.background ?? (keep ? style.background : null),
      foreground: closer.foreground ?? (keep ? style.foreground : null),
      border: closer.border ?? (keep ? style.border : null),
      shadow: closer.shadow ?? style.shadow,
      opacity: closer.opacity ?? style.opacity,
      scale: closer.scale ?? style.scale,
    );
  }

  /// Puts [closer] on top of [style], the state of a weaker layer.
  ///
  /// A layer that sets a new background or color for the whole component also
  /// beats what weaker layers said about it for this state.
  static CStateStyle? layer(
    CStateStyle? style,
    CStateStyle? closer, {
    required bool repaints,
    bool refills = false,
  }) {
    if (style == null || !repaints && !refills) return merge(style, closer);
    return merge(
      CStateStyle(
        foreground: repaints ? null : style.foreground,
        border: repaints ? null : style.border,
        shadow: style.shadow,
        opacity: style.opacity,
        scale: style.scale,
      ),
      closer,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CStateStyle &&
      other.color == color &&
      other.background == background &&
      other.foreground == foreground &&
      other.border == border &&
      other.shadow == shadow &&
      other.opacity == opacity &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(
    color,
    background,
    foreground,
    border,
    shadow,
    opacity,
    scale,
  );
}

/// The look of one box of a component, such as the thumb of a switch or an item
/// of a menu. The same type for every part of every component.
///
/// ```dart
/// CSwitchStyle(
///   track: .new(selected: .new(background: .success)),
///   thumb: .new(radius: .sm),
/// )
/// ```
@immutable
class CPartStyle {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.border,
    this.shadow,
    this.radius,
    this.padding,
    this.size,
    this.text,
    this.hovered,
    this.focused,
    this.pressed,
    this.selected,
    this.disabled,
  });

  /// The fill.
  final CColor? background;

  /// Text and icons. Without it, they get a color that is readable on the
  /// [background].
  final CColor? foreground;

  /// The outline.
  final CBorder? border;

  /// The elevation.
  final CShadow? shadow;

  /// The corners.
  final CRadius? radius;

  /// The space around the content.
  final EdgeInsetsGeometry? padding;

  /// The size. An infinite width or height is as large as possible.
  final Size? size;

  /// The font. Its color is ignored in favor of [foreground].
  final TextStyle? text;

  /// While a mouse is over it.
  final CStateStyle? hovered;

  /// While it has the keyboard focus.
  final CStateStyle? focused;

  /// While it is held down.
  final CStateStyle? pressed;

  /// While it is chosen, checked or on.
  final CStateStyle? selected;

  /// While it can't be used.
  final CStateStyle? disabled;

  /// [part] with everything that [closer] sets on top.
  static CPartStyle? merge(CPartStyle? part, CPartStyle? closer) {
    if (part == null || closer == null) return closer ?? part;
    final refills = closer.background != null;
    CStateStyle? state(CStateStyle? a, CStateStyle? b) =>
        CStateStyle.layer(a, b, repaints: false, refills: refills);
    return CPartStyle(
      background: closer.background ?? part.background,
      foreground: closer.foreground ?? part.foreground,
      border: closer.border ?? part.border,
      shadow: closer.shadow ?? part.shadow,
      radius: closer.radius ?? part.radius,
      padding: closer.padding ?? part.padding,
      size: closer.size ?? part.size,
      text: part.text?.merge(closer.text) ?? closer.text,
      hovered: state(part.hovered, closer.hovered),
      focused: state(part.focused, closer.focused),
      pressed: state(part.pressed, closer.pressed),
      // Being selected or disabled is not a shade of the background.
      selected: CStateStyle.merge(part.selected, closer.selected),
      disabled: CStateStyle.merge(part.disabled, closer.disabled),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CPartStyle &&
          other.background == background &&
          other.foreground == foreground &&
          other.border == border &&
          other.shadow == shadow &&
          other.radius == radius &&
          other.padding == padding &&
          other.size == size &&
          other.text == text &&
          other.hovered == hovered &&
          other.focused == focused &&
          other.pressed == pressed &&
          other.selected == selected &&
          other.disabled == disabled;

  @override
  int get hashCode => Object.hash(
    background,
    foreground,
    border,
    shadow,
    radius,
    padding,
    size,
    text,
    hovered,
    focused,
    pressed,
    selected,
    disabled,
  );
}
