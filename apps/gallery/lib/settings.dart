import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

/// The app's own tokens, carried by the theme next to Camber's.
@immutable
class GalleryTokens {
  const new({required this.heroStart, required this.heroEnd});

  final Color heroStart;
  final Color heroEnd;

  @override
  bool operator ==(Object other) =>
      other is GalleryTokens &&
      other.heroStart == heroStart &&
      other.heroEnd == heroEnd;

  @override
  int get hashCode => Object.hash(heroStart, heroEnd);
}

/// The designs to choose from. Each one is only the tokens it changes.
enum GalleryTheme {
  standard('Default'),
  mono('Mono');

  new(this.label);

  final String label;

  CThemeFamily get family => switch (this) {
    standard => CThemeFamily.accent(),
    mono => CThemeFamily(
      light: CThemeData.light(accent: const Color(0xFF18181B)),
      dark: CThemeData.dark(accent: const Color(0xFFFCFCFC)),
    ),
  };
}

/// Accents to try on any design.
enum GalleryAccent {
  blue('Blue'),
  violet('Violet', Color(0xFF7C3AED)),
  pink('Pink', Color(0xFFEC4899)),
  orange('Orange', Color(0xFFF97316)),
  green('Green', Color(0xFF16A34A));

  new(this.label, [this._color]);

  final String label;

  /// Null for Camber's own blue, which has a brighter shade for dark mode.
  final Color? _color;

  Color on(Brightness brightness) =>
      _color ??
      switch (brightness) {
        Brightness.light => CColors.light().accent,
        Brightness.dark => CColors.dark().accent,
      };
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
      if (radius != null && radius >= 0 && radius <= 12) _radius = radius;
    }
    _design = GalleryTheme.values.asNameMap()[query['design']] ?? _design;
    themes.mode = CThemeMode.values.asNameMap()[query['mode']] ?? themes.mode;
    _apply(animate: false);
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
    if (radius != null && !(radius is num && radius >= 0 && radius <= 12)) {
      return;
    }
    _custom = color ?? _custom;
    if (radius is num) _radius = radius.toDouble();
    _apply(
      mode: CThemeMode.values.asNameMap()[mode],
      animate: radius == null || radius == themes.theme.light.radii.base,
    );
  }

  final CThemeController themes = CThemeController();

  GalleryTheme get design => _design;
  GalleryTheme _design = GalleryTheme.standard;
  set design(GalleryTheme value) {
    _design = value;
    _accent = null;
    _apply();
  }

  /// Null if the [design] has an accent that isn't in the list.
  GalleryAccent? get accent =>
      _accent ?? (_design == GalleryTheme.standard ? GalleryAccent.blue : null);
  GalleryAccent? _accent;
  set accent(GalleryAccent? value) {
    _accent = value;
    _apply();
  }

  double get radius => _radius;
  double _radius = 8;
  set radius(double value) {
    _radius = value;
    // Follows the finger, so there is nothing to animate.
    _apply(animate: false);
  }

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

  void _apply({bool animate = true, CThemeMode? mode}) {
    themes.update(
      animate: animate,
      mode: mode,
      theme: _design.family.map((theme) {
        final accent = _custom ?? _accent?.on(theme.brightness);
        final colored = accent == null ? theme : theme.withAccent(accent);
        final base = colored.colors.accent;
        return colored
            .copyWith(radii: CRadii(_radius))
            .withExtension(
              GalleryTokens(
                heroStart: base,
                heroEnd: mixOklab(base, const Color(0xFFFF4D8D), .55),
              ),
            );
      }),
    );
    notifyListeners();
  }

  static GallerySettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;

  @override
  void dispose() {
    themes.dispose();
    super.dispose();
  }
}

class SettingsScope extends InheritedNotifier<GallerySettings> {
  const new({required super.notifier, required super.child, super.key});
}
