import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

/// The app's own tokens, carried by the theme next to Camber's.
@immutable
class GalleryTokens {
  const new({required this.heroEnd});

  /// Where the gradient of the hero ends. It starts with the accent.
  final CColor heroEnd;

  @override
  bool operator ==(Object other) =>
      other is GalleryTokens && other.heroEnd == heroEnd;

  @override
  int get hashCode => heroEnd.hashCode;
}

/// The designs to choose from. Each one is only the tokens it changes.
enum GalleryTheme {
  standard('Default'),
  mono('Mono');

  new(this.label);

  final String label;

  /// What it changes about Camber's own.
  CThemeData get data => switch (this) {
    standard => const CThemeData(),
    mono => const CThemeData(
      accent: .adaptive(light: .new(0xFF18181B), dark: .new(0xFFFCFCFC)),
    ),
  };
}

/// Accents to choose instead of a design.
enum GalleryAccent {
  blue('Blue'),
  violet('Violet', .violet),
  pink('Pink', .new(0xFFEC4899)),
  orange('Orange', .new(0xFFF97316)),
  green('Green', .new(0xFF16A34A));

  new(this.label, [this.color]);

  final String label;

  /// Null for Camber's own blue, which has a brighter shade for dark mode.
  final CColor? color;

  Color on(Brightness brightness) {
    final colors = CThemeValues(brightness).colors;
    return color?.resolve(colors) ?? colors.accent;
  }
}

/// The ready-made ways to move.
enum GalleryMotion {
  calm(.calm),
  standard(.standard),
  lively(.lively),
  none(.none);

  new(this.motion);

  final CMotion motion;
}

/// Everything the theme panel controls.
class GallerySettings extends ChangeNotifier {
  /// On the web, `?design=mono&mode=dark` picks the first theme.
  new({Map<String, String>? parameters}) {
    final query = parameters ?? Uri.base.queryParameters;
    if (query['embed'] == '1') {
      // Crossfade matches the host page's transition without clipping a reveal
      // to the iframe bounds.
      _transition = CThemeTransition.fade;
      _custom = _color(query['accent']);
      final radius = double.tryParse(query['radius'] ?? '');
      if (radius != null && radius >= 0 && radius <= 36) _radius = radius;
    }
    _design = GalleryTheme.values.asNameMap()[query['design']] ?? _design;
    _mode = CThemeMode.values.asNameMap()[query['mode']] ?? _mode;
  }

  Color? _custom;

  static Color? _color(Object? value) =>
      value is String && RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(value)
      ? Color(0xFF000000 | int.parse(value, radix: 16))
      : null;

  /// Apply a parent message atomically. Discard malformed updates.
  void applyEmbedTheme({Object? mode, Object? accent, Object? radius}) {
    final color = _color(accent);
    if (accent != null && color == null) return;
    if (mode != null && mode != 'light' && mode != 'dark') return;
    if (radius != null && !(radius is num && radius >= 0 && radius <= 36)) {
      return;
    }
    _custom = color ?? _custom;
    _still = radius is num && radius != _radius;
    if (radius is num) _radius = radius.toDouble();
    _mode = CThemeMode.values.asNameMap()[mode] ?? _mode;
    notifyListeners();
  }

  /// The design with everything that was changed about it.
  CThemeData get theme {
    return CThemeData(
      accent: switch ((_custom, _accent)) {
        (final custom?, _) => .from(custom),
        // Blue has no color of its own, and is still a choice.
        (_, final accent?) => accent.color,
        _ => _design.data.accent,
      },
      radius: _radius,
      density: _density,
      motion: _motion.motion,
      extensions: const [GalleryTokens(heroEnd: .new(0xFFFF4D8D))],
    );
  }

  /// The [theme], as code to paste into an app. It has only what differs from
  /// Camber's own.
  String get code {
    final accent = switch ((_custom, _accent?.color)) {
      (final custom?, _) => _hex(custom),
      (_, final color?) =>
        _accent == GalleryAccent.violet
            ? '.violet'
            : _hex(color.resolve(CThemeValues(Brightness.light).colors)),
      _ when _design == GalleryTheme.mono =>
        '.adaptive(light: .new(0xFF18181B), dark: .new(0xFFFCFCFC))',
      _ => null,
    };
    final values = [
      if (accent != null) 'accent: $accent',
      if (_radius != 24) 'radius: ${_radius.round()}',
      if (_density != CDensity.regular) 'density: .${_density.name}',
      if (_motion != GalleryMotion.standard) 'motion: .${_motion.name}',
    ];
    if (values.isEmpty) return 'const theme = CThemeData();';
    return 'const theme = CThemeData(\n'
        '${values.map((value) => '  $value,\n').join()});';
  }

  static String _hex(Color color) =>
      '.new(0x${color.toARGB32().toRadixString(16).toUpperCase()})';

  CDensity get density => _density;
  CDensity _density = CDensity.regular;
  set density(CDensity value) {
    _density = value;
    _still = false;
    notifyListeners();
  }

  GalleryMotion get motion => _motion;
  GalleryMotion _motion = GalleryMotion.standard;
  set motion(GalleryMotion value) {
    _motion = value;
    notifyListeners();
  }

  CThemeMode get mode => _mode;
  CThemeMode _mode = CThemeMode.system;
  set mode(CThemeMode value) {
    _mode = value;
    _still = false;
    notifyListeners();
  }

  GalleryTheme get design => _design;
  GalleryTheme _design = GalleryTheme.standard;
  set design(GalleryTheme value) {
    _design = value;
    _accent = null;
    _still = false;
    notifyListeners();
  }

  /// Null if the [design] has an accent that isn't in the list.
  GalleryAccent? get accent =>
      _accent ?? (_design == GalleryTheme.standard ? GalleryAccent.blue : null);
  GalleryAccent? _accent;
  set accent(GalleryAccent? value) {
    _accent = value;
    // Mono is only an accent, so nothing is left of it.
    _design = GalleryTheme.standard;
    _still = false;
    notifyListeners();
  }

  double get radius => _radius;
  double _radius = 24;
  set radius(double value) {
    _radius = value;
    // Follows the finger, so there is nothing to animate.
    _still = true;
    notifyListeners();
  }

  bool _still = false;

  /// How the last change is shown.
  CThemeTransition get currentTransition =>
      _still ? CThemeTransition.none : _transition;

  CThemeTransition get transition => _transition;
  CThemeTransition _transition = CThemeTransition.reveal;
  set transition(CThemeTransition value) {
    _transition = value;
    notifyListeners();
  }

  bool get rtl => _rtl;
  bool _rtl = false;
  set rtl(bool value) {
    _rtl = value;
    notifyListeners();
  }

  bool get largeText => _largeText;
  bool _largeText = false;
  set largeText(bool value) {
    _largeText = value;
    notifyListeners();
  }

  static GallerySettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;
}

class SettingsScope extends InheritedNotifier<GallerySettings> {
  const new({required super.notifier, required super.child, super.key});
}
