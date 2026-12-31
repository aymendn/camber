import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/color_math.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Draws a [CPartStyle]: the one box that every Camber component is made of.
///
/// ```dart
/// CPressable(
///   onPressed: open,
///   builder: (context, state) => CSurface(
///     style: const .new(background: .accent, radius: .sm, padding: .all(8)),
///     state: state,
///     child: Text(price),
///   ),
/// )
/// ```
///
/// Text and icons inside get a readable color. With a [state], it also reacts
/// to hover, press, focus and selection, and draws the focus ring.
class CSurface extends StatelessWidget {
  /// Creates a box.
  const new({
    this.style = const CPartStyle(),
    this.state = CPressState.idle,
    this.clip = false,
    this.ring = true,
    this.child,
    super.key,
  });

  /// How it looks. Everything you leave out is not drawn.
  final CPartStyle style;

  /// What it is going through, from the builder of a [CPressable].
  final CPressState state;

  /// Whether to cut off what goes over the corners, such as an image.
  final bool clip;

  /// Whether to draw the ring while it has the keyboard focus.
  final bool ring;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final look = CLook.resolve(style, theme, state);
    final corners = (style.radius ?? CRadius.none).resolve(
      theme.radius,
      Directionality.maybeOf(context),
    );

    var content = child ?? const SizedBox.shrink();
    if (style.padding case final padding?) {
      content = Padding(padding: padding, child: content);
    }
    if (style.size case final size?) {
      content = SizedBox.fromSize(
        size: size,
        child: Center(child: content),
      );
    }
    if (clip) {
      content = ClipPath(
        clipper: ShapeBorderClipper(shape: CShape.only(corners)),
        child: content,
      );
    }
    return Opacity(
      opacity: look.opacity,
      child: Transform.scale(
        scale: look.scale,
        child: FocusRing(
          visible: ring ? state.focus : 0,
          corners: corners,
          child: _framed(
            look,
            corners,
            IconTheme.merge(
              data: IconThemeData(color: look.foreground),
              child: DefaultTextStyle.merge(
                style: (style.text ?? const TextStyle()).copyWith(
                  color: look.foreground,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _framed(CLook look, BorderRadius corners, Widget child) {
    final behind = clip && look.border != BorderSide.none;
    // Something that fills the box, such as an image, would hide the line.
    final content = !behind
        ? child
        : DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: boxShape(corners: corners, border: look.border),
            child: child,
          );
    return DecoratedBox(
      decoration: look.decoration(corners, line: !behind),
      child: content,
    );
  }
}

/// Internal. What a part looks like at one moment, as plain Flutter values.
@immutable
class CLook {
  /// Between two looks. [t] may go over 1 for the scale.
  factory lerp(CLook a, CLook b, double t) {
    if (t <= 0) return a;
    final c = t.clamp(0.0, 1.0);
    return CLook._(
      background: fade(a.background, b.background, c),
      foreground: fade(a.foreground, b.foreground, c),
      border: a.border == BorderSide.none && b.border == BorderSide.none
          ? BorderSide.none
          : BorderSide(
              color: fade(_line(a.border), _line(b.border), c),
              width: a.border.width + (b.border.width - a.border.width) * c,
            ),
      shadow: listEquals(a.shadow, b.shadow)
          ? a.shadow
          : BoxShadow.lerpList(a.shadow, b.shadow, c)!,
      opacity: a.opacity + (b.opacity - a.opacity) * c,
      scale: a.scale + (b.scale - a.scale) * t,
    );
  }
  const new _({
    required this.background,
    required this.foreground,
    required this.border,
    required this.shadow,
    required this.opacity,
    required this.scale,
  });

  /// Works out [style] in the middle of any change of [state].
  factory resolve(
    CPartStyle style,
    CThemeValues theme, [
    CPressState state = CPressState.idle,
  ]) {
    final colors = theme.colors;
    Color? paint(CColor? color) =>
        color == null || color == CColor.auto ? null : color.resolve(colors);

    final fixed = paint(style.foreground);
    Color readable(Color background) =>
        fixed ??
        (background.a == 0 ? colors.foreground : colors.on(background));

    final background = paint(style.background) ?? const Color(0x00000000);
    var look = CLook._(
      background: background,
      foreground: readable(background),
      border: style.border?.resolve(colors) ?? BorderSide.none,
      shadow: style.shadow?.resolve(theme.shadows) ?? const [],
      opacity: 1,
      scale: 1,
    );

    CLook on(CStateStyle state) {
      final fill = paint(state.background) ?? paint(state.color);
      return CLook._(
        background: fill ?? look.background,
        foreground:
            paint(state.foreground) ??
            // A color for the state wins from the text at rest.
            (state.color != null
                ? colors.on(fill!)
                : fill == null
                ? look.foreground
                : readable(fill)),
        border: state.border?.resolve(colors) ?? look.border,
        shadow: state.shadow?.resolve(theme.shadows) ?? look.shadow,
        opacity: state.opacity ?? look.opacity,
        scale: state.scale ?? look.scale,
      );
    }

    void enter(CStateStyle? state, double progress) {
      if (state == null || progress <= 0) return;
      look = CLook.lerp(look, on(state), progress);
    }

    enter(style.selected, state.selected);
    if (state.disabled) {
      final disabled = style.disabled;
      final faded = CStateStyle(opacity: theme.disabledOpacity);
      enter(CStateStyle.merge(faded, disabled), 1);
      return look;
    }

    bool fills(CStateStyle? state) =>
        state != null && (state.background != null || state.color != null);
    final hover = state.hover.clamp(0.0, 1.0);
    final press = state.press.clamp(0.0, 1.0);
    // Touch has no hover, so a press without its own fill borrows that one.
    final both = fills(style.pressed) ? hover : math.max(hover, press);
    if (fills(style.hovered)) {
      enter(style.hovered, both);
    } else {
      look = CLook.lerp(
        look,
        look._with(background: shade(look.background, look.foreground)),
        both,
      );
      enter(style.hovered, hover);
    }
    enter(style.focused, state.focus);
    enter(style.pressed, press);
    return look;
  }

  /// [background] while hovered or pressed, when no style says otherwise.
  static Color shade(Color background, Color foreground) => background.a < .5
      ? Color.alphaBlend(foreground.withValues(alpha: .06), background)
      : mixOklab(background, foreground, .1);

  /// The fill.
  final Color background;

  /// Text and icons.
  final Color foreground;

  /// The outline.
  final BorderSide border;

  /// The elevation.
  final List<BoxShadow> shadow;

  /// From 0 to 1.
  final double opacity;

  /// 1 is the normal size.
  final double scale;

  CLook _with({required Color background}) => CLook._(
    background: background,
    foreground: foreground,
    border: border,
    shadow: shadow,
    opacity: opacity,
    scale: scale,
  );

  /// The box with these [corners].
  ShapeDecoration decoration(BorderRadius corners, {bool line = true}) =>
      boxShape(
        corners: corners,
        color: background,
        border: line ? border : null,
        shadows: shadow,
      );

  static Color _line(BorderSide side) =>
      side.style == BorderStyle.none ? const Color(0x00000000) : side.color;

  /// Between two colors, without a gray shine when one of them is clear.
  static Color fade(Color a, Color b, double t) => Color.lerp(
    a.a == 0 ? b.withValues(alpha: 0) : a,
    b.a == 0 ? a.withValues(alpha: 0) : b,
    t,
  )!;
}

/// How much a colored component stands out.
///
/// It works with every color: `variant: .soft, color: .red`.
enum CVariant {
  /// Full strength. For the main action.
  filled,

  /// A quiet fill.
  soft,

  /// Only an outline.
  outline,

  /// Nothing until touched.
  ghost;

  /// The box of this variant in [tint], or in its usual color.
  CPartStyle paint(CColors colors, [CColor? tint]) {
    final color = tint == CColor.auto ? null : tint;
    final plain = color == null || color == CColor.neutral;
    final tone = colors.tone(
      color ?? (this == filled ? CColor.accent : CColor.neutral),
    );
    final ink = CColor.from(plain ? colors.foreground : tone.softForeground);
    CStateStyle fill(Color color) => .new(background: .from(color));
    return switch (this) {
      filled => .new(
        background: .from(tone.solid),
        foreground: .from(tone.foreground),
        hovered: fill(tone.hover),
      ),
      soft when plain => .new(
        background: .neutral,
        foreground: ink,
        hovered: fill(tone.hover),
      ),
      soft => .new(
        background: .from(tone.soft),
        foreground: ink,
        hovered: fill(tone.softHover),
      ),
      outline => .new(
        background: .transparent,
        foreground: ink,
        border: .new(plain ? .border : .from(tone.solid.withValues(alpha: .4))),
        hovered: fill(
          plain ? tone.solid.withValues(alpha: tone.solid.a * .6) : tone.soft,
        ),
      ),
      ghost => .new(
        background: .transparent,
        foreground: ink,
        hovered: fill(plain ? tone.solid : tone.soft),
      ),
    };
  }

  /// This variant with a [color], and a style's own values on top.
  CPartStyle resolve(
    CColors colors, {
    CColor? color,
    CPartStyle own = const CPartStyle(),
  }) {
    // A color for one state repaints that state in the same variant.
    CStateStyle? state(CStateStyle? style, {bool hover = false}) {
      if (style?.color == null) return style;
      final box = paint(colors, style!.color);
      return CStateStyle.merge(
        CStateStyle(
          background: hover ? box.hovered!.background : box.background,
          foreground: box.foreground,
          border: box.border,
        ),
        CStateStyle(
          background: style.background,
          foreground: style.foreground,
          border: style.border,
          shadow: style.shadow,
          opacity: style.opacity,
          scale: style.scale,
        ),
      );
    }

    CColor? set(CColor? color) => color == CColor.auto ? null : color;
    final base = paint(colors, color);
    final background = set(own.background);
    // `auto` and a new background both ask for text that fits.
    final foreground =
        set(own.foreground) ?? (background == null ? base.foreground : null);
    return CPartStyle(
      background: background ?? base.background,
      foreground: foreground,
      border: own.border ?? base.border,
      shadow: own.shadow,
      radius: own.radius,
      padding: own.padding,
      size: own.size,
      text: own.text,
      hovered: CStateStyle.merge(
        background == null ? base.hovered : null,
        state(own.hovered, hover: true),
      ),
      focused: state(own.focused),
      pressed: state(own.pressed, hover: true),
      selected: state(own.selected),
      disabled: state(own.disabled),
    );
  }
}

/// Internal. The size a [CPressable] shrinks to. A style that sets its own
/// scale for a press is drawn by [CSurface] instead.
double pressScale(CStateStyle? pressed, [double usual = .985]) =>
    pressed?.scale == null ? usual : 1;

/// Internal. [part] for a surface whose padding goes somewhere else.
CPartStyle withoutPadding(CPartStyle part) => .new(
  background: part.background,
  foreground: part.foreground,
  border: part.border,
  shadow: part.shadow,
  radius: part.radius,
  size: part.size,
  text: part.text,
  hovered: part.hovered,
  focused: part.focused,
  pressed: part.pressed,
  selected: part.selected,
  disabled: part.disabled,
);
