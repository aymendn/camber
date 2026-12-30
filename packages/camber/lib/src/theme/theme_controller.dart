import 'package:camber/src/theme/theme_data.dart';
import 'package:camber/src/theme/theme_root.dart';
import 'package:flutter/widgets.dart';

/// Which variant of a [CThemeFamily] to show.
enum CThemeMode {
  /// Follow the device setting.
  system,

  /// Always light.
  light,

  /// Always dark.
  dark,
}

/// The light and dark variants of one design.
@immutable
class CThemeFamily {
  /// Creates a family.
  const new({
    required this.light,
    required this.dark,
    this.highContrastLight,
    this.highContrastDark,
  });

  /// The default look, optionally built around your own accent.
  ///
  /// ```dart
  /// CThemeFamily.accent(const Color(0xFF7C3AED))
  /// ```
  new accent([Color? accent])
    : this(
        light: CThemeData.light(accent: accent),
        dark: CThemeData.dark(accent: accent),
      );

  /// The light theme.
  final CThemeData light;

  /// The dark theme.
  final CThemeData dark;

  /// Replaces [light] when the device asks for more contrast.
  final CThemeData? highContrastLight;

  /// Replaces [dark] when the device asks for more contrast.
  final CThemeData? highContrastDark;

  /// A copy with [transform] applied to every variant. The place for changes
  /// that aren't specific to light or dark, such as radii and fonts.
  CThemeFamily map(CThemeData Function(CThemeData theme) transform) {
    final light = highContrastLight;
    final dark = highContrastDark;
    return CThemeFamily(
      light: transform(this.light),
      dark: transform(this.dark),
      highContrastLight: light == null ? null : transform(light),
      highContrastDark: dark == null ? null : transform(dark),
    );
  }

  /// The variant to show for [mode] on this device.
  CThemeData resolve(BuildContext context, CThemeMode mode) {
    final dark = switch (mode) {
      CThemeMode.light => false,
      CThemeMode.dark => true,
      CThemeMode.system =>
        MediaQuery.maybePlatformBrightnessOf(context) == Brightness.dark,
    };
    final highContrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    return switch ((dark, highContrast)) {
      (false, false) => light,
      (false, true) => highContrastLight ?? light,
      (true, false) => this.dark,
      (true, true) => highContrastDark ?? this.dark,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CThemeFamily &&
          other.light == light &&
          other.dark == dark &&
          other.highContrastLight == highContrastLight &&
          other.highContrastDark == highContrastDark;

  @override
  int get hashCode =>
      Object.hash(light, dark, highContrastLight, highContrastDark);
}

/// Holds the app's current theme and mode. Give it to a [CThemeRoot].
///
/// To remember the user's choice, pass the saved [mode] when creating it and
/// save again from a listener:
///
/// ```dart
/// final controller = CThemeController(mode: savedMode);
/// controller.addListener(() => prefs.setString('mode', controller.mode.name));
/// ```
class CThemeController extends ChangeNotifier {
  /// Creates a controller.
  new({CThemeFamily? theme, this._mode = CThemeMode.system})
    : _theme = theme ?? CThemeFamily.accent();

  /// The current design.
  CThemeFamily get theme => _theme;
  CThemeFamily _theme;
  set theme(CThemeFamily value) => update(theme: value);

  /// Whether to show the light or the dark variant.
  CThemeMode get mode => _mode;
  CThemeMode _mode;
  set mode(CThemeMode value) => update(mode: value);

  /// Whether [CThemeRoot] should animate the latest change.
  bool get animate => _animate;
  bool _animate = true;

  /// Changes several things at once.
  ///
  /// Turn [animate] off for a rapid series of changes, such as dragging a color
  /// slider.
  void update({CThemeFamily? theme, CThemeMode? mode, bool animate = true}) {
    if ((theme ?? _theme) == _theme && (mode ?? _mode) == _mode) return;
    _theme = theme ?? _theme;
    _mode = mode ?? _mode;
    _animate = animate;
    notifyListeners();
  }

  /// The controller of the nearest [CThemeRoot].
  static CThemeController of(BuildContext context) {
    final root = context.findAncestorWidgetOfExactType<CThemeRoot>();
    if (root != null) return root.controller;
    throw FlutterError(
      'CThemeController.of() was called without a CThemeRoot above it.',
    );
  }
}
