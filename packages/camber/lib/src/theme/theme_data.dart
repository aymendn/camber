import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/color_math.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/icons.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/shadows.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/theme/style.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A design. Say only what you want to change, for light and dark at once.
///
/// ```dart
/// const bakery = CThemeData(
///   accent: .orange,
///   radius: 8,
///   headingFont: 'Fraunces',
///   dark: .new(background: .black),
///   styles: [
///     CButtonStyle(radius: .full),
///     CCardStyle(border: .new(.accent)),
///   ],
/// );
/// ```
///
/// Everything else is worked out from these values when a component builds, so
/// one change reaches the whole app. Use it with `CApp`, or with `CTheme` for a
/// part of the screen.
@immutable
class CThemeData {
  /// Creates a design. Everything you leave out keeps its current value, which
  /// is Camber's default at the top of an app.
  const new({
    this.accent,
    this.accentForeground,
    this.neutral,
    this.success,
    this.warning,
    this.danger,
    this.background,
    this.surface,
    this.overlay,
    this.field,
    this.foreground,
    this.muted,
    this.border,
    this.separator,
    this.backdrop,
    this.radius,
    this.density,
    this.breakpoints,
    this.shadows,
    this.motion,
    this.haptics,
    this.disabledOpacity,
    this.font,
    this.headingFont,
    this.codeFont,
    this.typography,
    this.icons,
    this.light,
    this.dark,
    this.highContrast,
    this.styles = const [],
    this.extensions = const [],
  });

  /// The brand color.
  final CColor? accent;

  /// Text and icons on [accent]. By default white or black, whichever reads
  /// better.
  final CColor? accentForeground;

  /// The gray of neutral controls.
  final CColor? neutral;

  /// Something went well.
  final CColor? success;

  /// Something needs attention.
  final CColor? warning;

  /// Something failed or is destructive.
  final CColor? danger;

  /// The page.
  final CColor? background;

  /// Cards and other raised content.
  final CColor? surface;

  /// Dialogs, sheets and menus. The same as [surface] unless set.
  final CColor? overlay;

  /// Text fields, checkboxes and radios. The same as [surface] unless set.
  final CColor? field;

  /// Text and icons.
  final CColor? foreground;

  /// Secondary text.
  final CColor? muted;

  /// Outlines.
  final CColor? border;

  /// Hairlines between content. The same as [border] unless set.
  final CColor? separator;

  /// The scrim behind dialogs and sheets.
  final CColor? backdrop;

  /// The radius of buttons and cards. Everything else scales with it. 0 is
  /// sharp, and 24 is the default.
  final double? radius;

  /// How much room controls take.
  final CDensity? density;

  /// Widths at which responsive layouts change.
  final CBreakpoints? breakpoints;

  /// How raised elements look.
  final CShadows? shadows;

  /// How things move.
  final CMotion? motion;

  /// Where to send system feedback. Defaults to mobile apps.
  final CHaptics? haptics;

  /// How see-through disabled controls are. .5 by default.
  final double? disabledOpacity;

  /// The font of all text.
  final String? font;

  /// The font of titles.
  final String? headingFont;

  /// The font of code.
  final String? codeFont;

  /// Changes to the text sizes.
  final CTypography? typography;

  /// Your own icons inside of Camber's components.
  final CIcons? icons;

  /// More changes for light mode.
  final CThemeData? light;

  /// More changes for dark mode.
  final CThemeData? dark;

  /// More changes when the device asks for more contrast.
  final CThemeData? highContrast;

  /// Styles for all components of a kind, such as `CButtonStyle`.
  final List<CStyle<dynamic>> styles;

  /// Your own values, one of each type. Read them with `CTheme.extension`.
  final List<Object> extensions;

  List<Object?> get _values => [
    accent,
    accentForeground,
    neutral,
    success,
    warning,
    danger,
    background,
    surface,
    overlay,
    field,
    foreground,
    muted,
    border,
    separator,
    backdrop,
    radius,
    density,
    breakpoints,
    shadows,
    motion,
    haptics,
    disabledOpacity,
    font,
    headingFont,
    codeFont,
    typography,
    icons,
    light,
    dark,
    highContrast,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CThemeData &&
          listEquals(other._values, _values) &&
          listEquals(other.styles, styles) &&
          listEquals(other.extensions, extensions);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(_values),
    Object.hashAll(styles),
    Object.hashAll(extensions),
  );
}

/// The theme at one place in the app, with every value filled in.
///
/// Get it with `CTheme.of(context)`.
@immutable
class CThemeValues {
  /// Camber's default for a [brightness], with [layers] of changes on top.
  factory(
    Brightness brightness, {
    bool highContrast = false,
    List<CThemeData> layers = const [],
  }) {
    if (layers.isEmpty && !highContrast) {
      return brightness == Brightness.dark ? _dark : _light;
    }
    var colors = brightness == Brightness.dark
        ? CColors.dark()
        : CColors.light();
    var shadows = brightness == Brightness.dark
        ? CShadowValues.dark
        : CShadowValues.light;
    var text = const CTextValues();
    var radius = _defaultRadius;
    var density = CDensity.regular;
    var breakpoints = const CBreakpoints();
    var motion = CMotion.standard;
    var haptics = CHaptics.auto;
    var disabledOpacity = _defaultDisabledOpacity;
    var icons = const CIcons();
    // The compiler infers the wrong type without this one.
    // ignore: omit_local_variable_types
    final List<CStyle<dynamic>> styles = [];
    final extensions = <Type, Object>{};

    void apply(CThemeData data) {
      // Every color can refer to the ones before it, such as a background that
      // is the accent.
      Color? get(CColor? color) => color?.resolve(colors);
      final surface = get(data.surface);
      colors = colors.copyWith(
        foreground: get(data.foreground),
        surface: surface,
      );
      if (surface != null) {
        // Quieter surfaces follow the main one.
        Color shade(double amount) =>
            mixOklab(surface, colors.foreground, amount);
        colors = colors.copyWith(
          surfaceSecondary: shade(.06),
          surfaceTertiary: shade(.08),
          segment: brightness == Brightness.dark ? shade(.2) : surface,
          overlay: surface,
          field: surface,
        );
      }
      final border = get(data.border);
      colors = colors.copyWith(
        accent: get(data.accent),
        accentForeground: get(data.accentForeground),
        neutral: get(data.neutral),
        success: get(data.success),
        warning: get(data.warning),
        danger: get(data.danger),
        background: get(data.background),
        overlay: get(data.overlay),
        field: get(data.field),
        muted: get(data.muted),
        backdrop: get(data.backdrop),
        border: border,
        separator: get(data.separator) ?? border,
      );
      shadows = data.shadows?.apply(shadows) ?? shadows;
      text = CTextValues(
        fontFamily: data.font ?? text.fontFamily,
        headingFont: data.headingFont ?? text.headingFont,
        codeFont: data.codeFont ?? text.codeFont,
        changes: text.changes.merge(data.typography),
      );
      radius = data.radius ?? radius;
      density = data.density ?? density;
      breakpoints = data.breakpoints ?? breakpoints;
      motion = data.motion ?? motion;
      haptics = data.haptics ?? haptics;
      disabledOpacity = data.disabledOpacity ?? disabledOpacity;
      icons = icons.merge(data.icons);
      styles.addAll(data.styles);
      for (final extension in data.extensions) {
        extensions[extension.runtimeType] = extension;
      }
      final mode = brightness == Brightness.dark ? data.dark : data.light;
      if (mode != null) apply(mode);
      if (highContrast && data.highContrast != null) apply(data.highContrast!);
    }

    layers.forEach(apply);
    return CThemeValues._(
      colors: colors,
      shadows: shadows,
      text: text,
      radius: radius,
      density: density,
      breakpoints: breakpoints,
      motion: motion,
      haptics: haptics,
      disabledOpacity: disabledOpacity,
      icons: icons,
      highContrast: highContrast,
      layers: layers,
      styles: styles,
      extensions: extensions,
    );
  }

  new _({
    required this.colors,
    required this.shadows,
    this.text = const CTextValues(),
    this.radius = _defaultRadius,
    this.density = CDensity.regular,
    this.breakpoints = const CBreakpoints(),
    this.motion = CMotion.standard,
    this.haptics = CHaptics.auto,
    this.disabledOpacity = _defaultDisabledOpacity,
    this.icons = const CIcons(),
    this.highContrast = false,
    this.layers = const [],
    this._styles = const [],
    this._extensions = const {},
  });

  static const _defaultRadius = 24.0;
  static const _defaultDisabledOpacity = .5;

  static final _light = CThemeValues._(
    colors: CColors.light(),
    shadows: CShadowValues.light,
  );
  static final _dark = CThemeValues._(
    colors: CColors.dark(),
    shadows: CShadowValues.dark,
  );

  /// The colors.
  final CColors colors;

  /// The text styles.
  final CTextValues text;

  /// The radius of buttons and cards.
  final double radius;

  /// How much room controls take.
  final CDensity density;

  /// Widths at which responsive layouts change.
  final CBreakpoints breakpoints;

  /// The shadows.
  final CShadowValues shadows;

  /// How things move.
  final CMotion motion;

  /// Where to send system feedback.
  final CHaptics haptics;

  /// How see-through disabled controls are.
  final double disabledOpacity;

  /// Icons that replace Camber's own.
  final CIcons icons;

  /// Whether the device asks for more contrast.
  final bool highContrast;

  /// The changes this theme was made from, outermost first.
  final List<CThemeData> layers;

  final List<CStyle<dynamic>> _styles;
  final Map<Type, Object> _extensions;
  final Map<(Type, String), Object?> _cache = {};

  /// Whether this is a light or a dark theme.
  Brightness get brightness => colors.brightness;

  /// [size] at the current [density], in whole pixels.
  double scaled(double size) => density == CDensity.regular
      ? size
      : (size * density.scale).roundToDouble();

  /// The size of a [radius] that is the same on all corners.
  double corner(CRadius radius) => radius.resolve(this.radius).topLeft.x;

  /// This theme with [data] on top, in another [brightness] if given.
  CThemeValues apply(CThemeData? data, {Brightness? brightness}) =>
      CThemeValues(
        brightness ?? this.brightness,
        highContrast: highContrast,
        layers: data == null ? layers : [...layers, data],
      );

  /// The final style of one component: its [defaults], then the styles in the
  /// theme, then [param] for parameters such as a color, then its [own] style.
  ///
  /// [when] holds the variant and size of the component, if it has any. An own
  /// style that comes from outside of the widget, such as the style of the
  /// buttons in a dialog, goes into [param].
  S style<S extends CStyle<S>>(
    S defaults, [
    S? own,
    List<Enum> when = const [],
    S? param,
  ]) {
    // Everything the theme says is the same for all components of a kind.
    final themed = _cache.putIfAbsent(
      (S, when.map((e) => e.name).join(' ')),
      () {
        S? result;
        for (final style in _styles) {
          if (style is! S) continue;
          final layer = style.select(when);
          result = result?.merge(layer) ?? layer;
        }
        return result;
      },
    ) as S?;
    var result = defaults;
    if (themed != null) result = result.merge(themed);
    if (param != null) result = result.merge(param);
    if (own != null) result = result.merge(own.select(when));
    return result;
  }

  /// Your own value of type [T] from [CThemeData.extensions].
  T extension<T extends Object>() {
    final value = maybeExtension<T>();
    if (value != null) return value;
    throw FlutterError(
      'This theme has no $T.\n'
      'Add it with CThemeData(extensions: [...]).',
    );
  }

  /// Like [extension], but null when the theme has none.
  T? maybeExtension<T extends Object>() => _extensions[T] as T?;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CThemeValues &&
          other.brightness == brightness &&
          other.highContrast == highContrast &&
          listEquals(other.layers, layers);

  @override
  int get hashCode =>
      Object.hash(brightness, highContrast, Object.hashAll(layers));
}
