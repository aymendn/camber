import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/shadows.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/theme/style.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Everything Camber components read from the theme.
///
/// It holds two things: design tokens, and the *overrides* you add for
/// components. The default look of a component is not stored here. Each
/// component derives it from the tokens when it builds, so changing a token
/// always reaches every component.
@immutable
class CThemeData {
  /// Creates a theme from [colors] and, optionally, other tokens.
  const new({
    required this.colors,
    this.typography = const CTypography(),
    this.radii = const CRadii(),
    this.disabledOpacity = .5,
    this._shadows,
  }) : _styles = const {},
       _extensions = const {};

  const new _({
    required this.colors,
    required this.typography,
    required this.radii,
    required this.disabledOpacity,
    required this._shadows,
    required this._styles,
    required this._extensions,
  });

  /// A light theme, optionally built around your own [accent].
  factory light({Color? accent}) => accent == null
      ? _light
      : CThemeData(colors: CColors.light(accent: accent));

  /// A dark theme, optionally built around your own [accent].
  factory dark({Color? accent}) =>
      accent == null ? _dark : CThemeData(colors: CColors.dark(accent: accent));

  static final _light = CThemeData(colors: CColors.light());
  static final _dark = CThemeData(colors: CColors.dark());

  /// The semantic colors.
  final CColors colors;

  /// The text styles.
  final CTypography typography;

  /// The corner radii.
  final CRadii radii;

  /// The opacity of disabled controls.
  final double disabledOpacity;

  final CShadows? _shadows;
  final Map<(Type, Enum?), CStyle<dynamic>> _styles;
  final Map<Type, Object> _extensions;

  /// Whether this is a light or a dark theme.
  Brightness get brightness => colors.brightness;

  /// The elevation of raised elements. Follows [brightness] unless set.
  CShadows get shadows =>
      _shadows ??
      (brightness == Brightness.dark ? CShadows.dark : CShadows.light);

  /// A copy with some tokens replaced. Overrides and extensions are kept.
  CThemeData copyWith({
    CColors? colors,
    CTypography? typography,
    CRadii? radii,
    CShadows? shadows,
    double? disabledOpacity,
  }) => CThemeData._(
    colors: colors ?? this.colors,
    typography: typography ?? this.typography,
    radii: radii ?? this.radii,
    disabledOpacity: disabledOpacity ?? this.disabledOpacity,
    shadows: shadows ?? _shadows,
    styles: _styles,
    extensions: _extensions,
  );

  /// A copy with a new accent, and everything derived from it.
  CThemeData withAccent(Color accent, {Color? foreground}) => copyWith(
    colors: colors.copyWith(accent: accent, accentForeground: foreground),
  );

  /// A copy where every component of one kind also gets [style].
  ///
  /// Pass a variant, size or color as [when] to limit it to those:
  ///
  /// ```dart
  /// theme
  ///     .withStyle(const CButtonStyle(radius: 12))
  ///     .withStyle(const CButtonStyle(height: 60), when: CSize.lg);
  /// ```
  ///
  /// Styles merge field by field with the ones already set.
  CThemeData withStyle<S extends CStyle<S>>(S style, {Enum? when}) {
    final key = (S, when);
    final current = _styles[key] as S?;
    return CThemeData._(
      colors: colors,
      typography: typography,
      radii: radii,
      disabledOpacity: disabledOpacity,
      shadows: _shadows,
      styles: {..._styles, key: current?.merge(style) ?? style},
      extensions: _extensions,
    );
  }

  /// The final style of one component. For authors of components.
  ///
  /// Layers, from weakest to strongest: the component's own [defaults], the
  /// theme's style for all components of this kind, the theme's styles for each
  /// entry of [when] in order, and the [style] given to this one instance.
  S resolveStyle<S extends CStyle<S>>(
    S defaults, {
    List<Enum> when = const [],
    S? style,
  }) {
    var result = defaults;
    if (_styles.isNotEmpty) {
      result = result.merge(_styles[(S, null)] as S?);
      for (final value in when) {
        result = result.merge(_styles[(S, value)] as S?);
      }
    }
    return result.merge(style);
  }

  /// A copy that also carries your own tokens of type [T].
  ///
  /// Any type works. Give it value equality so that unchanged tokens don't
  /// rebuild anything.
  CThemeData withExtension<T extends Object>(T extension) => CThemeData._(
    colors: colors,
    typography: typography,
    radii: radii,
    disabledOpacity: disabledOpacity,
    shadows: _shadows,
    styles: _styles,
    extensions: {..._extensions, T: extension},
  );

  /// Your own tokens of type [T], added with [withExtension].
  T extension<T extends Object>() {
    final value = maybeExtension<T>();
    if (value != null) return value;
    throw FlutterError(
      'This theme has no $T.\n'
      'Add it with theme.withExtension<$T>(...), in both the light and the '
      'dark theme.',
    );
  }

  /// Like [extension], but null when this theme has none.
  T? maybeExtension<T extends Object>() => _extensions[T] as T?;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CThemeData &&
          other.colors == colors &&
          other.typography == typography &&
          other.radii == radii &&
          other.disabledOpacity == disabledOpacity &&
          other._shadows == _shadows &&
          mapEquals(other._styles, _styles) &&
          mapEquals(other._extensions, _extensions);

  @override
  int get hashCode => Object.hash(
    colors,
    typography,
    radii,
    disabledOpacity,
    _shadows,
    Object.hashAllUnordered(_styles.values),
    Object.hashAllUnordered(_extensions.values),
  );
}
