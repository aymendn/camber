import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/color_math.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Every shade of one [CColor], derived from a single color.
@immutable
class CTone {
  /// Creates a tone. Usually read from [CColors.tone] instead.
  const new({
    required this.solid,
    required this.foreground,
    required this.hover,
    required this.soft,
    required this.softHover,
    required this.softForeground,
  });

  /// The full-strength fill.
  final Color solid;

  /// Text and icons on [solid].
  final Color foreground;

  /// [solid] while hovered or pressed.
  final Color hover;

  /// A translucent tint for quiet fills.
  final Color soft;

  /// [soft] while hovered or pressed.
  final Color softHover;

  /// Text and icons on [soft], or on the page itself.
  final Color softForeground;
}

/// The semantic colors of a theme.
///
/// Only the *seeds* are stored. Hover, soft and foreground shades are derived
/// from them, so changing [accent] alone updates everything built on it, and a
/// partial override can never leave a stale shade behind.
@immutable
class CColors {
  /// Creates a color set from scratch. Most themes start from [CColors.light]
  /// or [CColors.dark] and change a few values.
  new({
    required this.brightness,
    required this.background,
    required this.foreground,
    required this.surface,
    required this.surfaceSecondary,
    required this.surfaceTertiary,
    required this.overlay,
    required this.backdrop,
    required this.field,
    required this.segment,
    required this.muted,
    required this.border,
    required this.separator,
    required this.accent,
    required this.neutral,
    required this.success,
    required this.warning,
    required this.danger,
    this._accentForeground,
  });

  /// The default light colors.
  new light({this.accent = const Color(0xFF2954F5), this._accentForeground})
    : brightness = Brightness.light,
      background = const Color(0xFFF5F5F5),
      foreground = _ink,
      surface = const Color(0xFFFFFFFF),
      surfaceSecondary = const Color(0xFFEFEFF0),
      surfaceTertiary = const Color(0xFFEAEAEB),
      overlay = const Color(0xFFFFFFFF),
      backdrop = const Color(0x33000000),
      field = const Color(0xFFFFFFFF),
      segment = const Color(0xFFFFFFFF),
      muted = const Color(0xFF71717A),
      border = const Color(0xFFDEDEE0),
      separator = const Color(0xFFDEDEE0),
      neutral = const Color(0xFFEBEBEC),
      success = const Color(0xFF17C964),
      warning = const Color(0xFFF5A524),
      danger = const Color(0xFFFF383C);

  /// The default dark colors.
  new dark({this.accent = const Color(0xFF3F6DFF), this._accentForeground})
    : brightness = Brightness.dark,
      background = const Color(0xFF060607),
      foreground = _snow,
      surface = const Color(0xFF18181B),
      surfaceSecondary = const Color(0xFF232325),
      surfaceTertiary = const Color(0xFF262728),
      overlay = const Color(0xFF18181B),
      backdrop = const Color(0x80000000),
      field = const Color(0xFF18181B),
      segment = const Color(0xFF46464C),
      muted = const Color(0xFF9F9FA9),
      border = const Color(0xFF28282C),
      separator = const Color(0xFF2E2E32),
      neutral = const Color(0xFF27272A),
      success = const Color(0xFF17C964),
      warning = const Color(0xFFF7B750),
      danger = const Color(0xFFDB3B3E);

  static const _ink = Color(0xFF18181B);
  static const _snow = Color(0xFFFCFCFC);

  /// Whether this is a light or a dark color set.
  final Brightness brightness;

  /// The page background.
  final Color background;

  /// Text and icons on [background], [surface] and [overlay].
  final Color foreground;

  /// Cards and other raised content.
  final Color surface;

  /// A quieter surface, for content nested in a [surface].
  final Color surfaceSecondary;

  /// The quietest surface.
  final Color surfaceTertiary;

  /// Dialogs, sheets and menus.
  final Color overlay;

  /// The scrim behind an [overlay].
  final Color backdrop;

  /// The fill of text fields, checkboxes and radios.
  final Color field;

  /// The selected segment in tabs.
  final Color segment;

  /// Secondary text and placeholders.
  final Color muted;

  /// Outlines.
  final Color border;

  /// Hairlines between content.
  final Color separator;

  /// The brand color.
  final Color accent;

  /// The gray fill behind neutral controls.
  final Color neutral;

  /// Something went well.
  final Color success;

  /// Something needs attention.
  final Color warning;

  /// Something failed or is destructive.
  final Color danger;

  final Color? _accentForeground;

  /// Text and icons on [accent]. Picked for contrast unless set explicitly.
  Color get accentForeground => _accentForeground ?? foregroundFor(accent);

  /// The keyboard focus ring.
  Color get focus => accent;

  /// A translucent inset for tab tracks and secondary fields. It keeps the same
  /// step on any background.
  Color get fill =>
      foreground.withValues(alpha: brightness == Brightness.dark ? .09 : .045);

  /// The outline of empty checkboxes and radios. Stronger than [border],
  /// because without it there would be nothing to see on a [surface].
  Color get controlBorder =>
      foreground.withValues(alpha: brightness == Brightness.dark ? .24 : .18);

  final Map<CColor, CTone> _tones = {};

  /// All shades of [color]. Works for roles and for any other color.
  CTone tone(CColor color) =>
      _tones.putIfAbsent(color, () => _deriveTone(color));

  /// Text that is readable on [background]: the theme's own [foreground] on
  /// grays and pale colors, and near-white or near-black on strong ones.
  Color on(Color background) {
    if (background == accent) return accentForeground;
    final seen = Color.alphaBlend(background, surface);
    final strong = HSVColor.fromColor(seen).saturation > .4;
    return !strong && contrastRatio(foreground, seen) >= 4.5
        ? foreground
        : foregroundFor(seen);
  }

  /// Near-white or near-black, whichever reads better on [color].
  ///
  /// White is preferred on saturated mid-tones, the way most brands use it.
  static Color foregroundFor(Color color) =>
      contrastRatio(_snow, color) >= 3 ? _snow : _ink;

  CTone _deriveTone(CColor color) {
    if (color == CColor.neutral) {
      return CTone(
        solid: neutral,
        foreground: foreground,
        hover: mixOklab(neutral, foreground, .06),
        soft: neutral.withValues(alpha: neutral.a * .5),
        softHover: neutral.withValues(alpha: neutral.a * .8),
        softForeground: foreground,
      );
    }
    final solid = color.resolve(this);
    final on = color == CColor.accent ? accentForeground : foregroundFor(solid);
    final inkAmount = switch (color) {
      CColor.success => .3,
      CColor.warning => .35,
      _ => .2,
    };
    return CTone(
      solid: solid,
      foreground: on,
      hover: mixOklab(solid, on, .1),
      soft: solid.withValues(alpha: solid.a * .15),
      softHover: solid.withValues(alpha: solid.a * .22),
      softForeground: _readable(solid, inkAmount),
    );
  }

  /// Mixes [foreground] into [color] until it reads as text on [surface], so
  /// that even a pale accent stays legible.
  Color _readable(Color color, double inkAmount) {
    var amount = inkAmount;
    var result = mixOklab(color, foreground, amount);
    while (amount < 1 && contrastRatio(result, surface) < 3.5) {
      amount += .05;
      result = mixOklab(color, foreground, amount);
    }
    return result;
  }

  /// A copy with some seeds replaced.
  ///
  /// Changing [accent] without [accentForeground] picks a new readable
  /// foreground instead of keeping the old one.
  CColors copyWith({
    Brightness? brightness,
    Color? background,
    Color? foreground,
    Color? surface,
    Color? surfaceSecondary,
    Color? surfaceTertiary,
    Color? overlay,
    Color? backdrop,
    Color? field,
    Color? segment,
    Color? muted,
    Color? border,
    Color? separator,
    Color? accent,
    Color? accentForeground,
    Color? neutral,
    Color? success,
    Color? warning,
    Color? danger,
  }) => CColors(
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    foreground: foreground ?? this.foreground,
    surface: surface ?? this.surface,
    surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
    surfaceTertiary: surfaceTertiary ?? this.surfaceTertiary,
    overlay: overlay ?? this.overlay,
    backdrop: backdrop ?? this.backdrop,
    field: field ?? this.field,
    segment: segment ?? this.segment,
    muted: muted ?? this.muted,
    border: border ?? this.border,
    separator: separator ?? this.separator,
    accent: accent ?? this.accent,
    accentForeground:
        accentForeground ?? (accent == null ? _accentForeground : null),
    neutral: neutral ?? this.neutral,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
  );

  List<Object?> get _seeds => [
    brightness,
    background,
    foreground,
    surface,
    surfaceSecondary,
    surfaceTertiary,
    overlay,
    backdrop,
    field,
    segment,
    muted,
    border,
    separator,
    accent,
    _accentForeground,
    neutral,
    success,
    warning,
    danger,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CColors && listEquals(other._seeds, _seeds);

  @override
  int get hashCode => Object.hashAll(_seeds);
}
