import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// A color: a fixed one, or a role that the theme fills in.
///
/// ```dart
/// CColor.red                                   // a palette color
/// CColor.accent                                // follows the theme
/// CColor(0xFF7C3AED)                           // your own
/// CColor.from(anyFlutterColor)
/// CColor.adaptive(light: .white, dark: .black) // one for each mode
/// ```
///
/// All of them can be `const`, and most places let you leave the class name
/// out: `color: .red`. To get a Flutter [Color] for your own drawing, use
/// `CColor.accent.of(context)`, or `context.colors.accent`.
@immutable
sealed class CColor {
  /// A color written as `0xAARRGGBB`.
  const factory(int argb) = _Fixed;

  /// Any Flutter [Color].
  const factory from(Color color) = _From;

  /// One color for light mode and one for dark mode.
  const factory adaptive({required CColor light, required CColor dark}) =
      _Adaptive;

  const new _();

  /// Undoes a color from a weaker style, so the component picks it again.
  static const CColor auto = _Auto();

  /// Nothing.
  static const CColor transparent = _Fixed(0x00000000);

  /// The brand color.
  static const CColor accent = _Token('accent', _accent);

  /// Gray, for anything without a special meaning.
  static const CColor neutral = _Token('neutral', _neutral);

  /// Something went well.
  static const CColor success = _Token('success', _success);

  /// Something needs attention.
  static const CColor warning = _Token('warning', _warning);

  /// Something failed or is destructive.
  static const CColor danger = _Token('danger', _danger);

  /// The page.
  static const CColor background = _Token('background', _background);

  /// Cards and other raised content.
  static const CColor surface = _Token('surface', _surface);

  /// Dialogs, sheets and menus.
  static const CColor overlay = _Token('overlay', _overlay);

  /// Text fields, checkboxes and radios.
  static const CColor field = _Token('field', _field);

  /// A translucent inset, such as the track of tabs.
  static const CColor fill = _Token('fill', _fill);

  /// Text and icons.
  static const CColor foreground = _Token('foreground', _foreground);

  /// Secondary text.
  static const CColor muted = _Token('muted', _muted);

  /// Outlines.
  static const CColor border = _Token('border', _border);

  /// Hairlines between content.
  static const CColor separator = _Token('separator', _separator);

  /// The scrim behind a dialog or sheet.
  static const CColor backdrop = _Token('backdrop', _backdrop);

  /// Black.
  static const CColor black = _Fixed(0xFF000000);

  /// White.
  static const CColor white = _Fixed(0xFFFFFFFF);

  /// Gray.
  static const CColor gray = _Fixed(0xFF71717A);

  /// Red.
  static const CColor red = _Fixed(0xFFE5484D);

  /// Orange.
  static const CColor orange = _Fixed(0xFFF76B15);

  /// Amber.
  static const CColor amber = _Fixed(0xFFF5A524);

  /// Yellow.
  static const CColor yellow = _Fixed(0xFFFDE047);

  /// Green.
  static const CColor green = _Fixed(0xFF30A46C);

  /// Teal.
  static const CColor teal = _Fixed(0xFF12A594);

  /// Blue.
  static const CColor blue = _Fixed(0xFF2954F5);

  /// Indigo.
  static const CColor indigo = _Fixed(0xFF4F46E5);

  /// Violet.
  static const CColor violet = _Fixed(0xFF7C3AED);

  /// Pink.
  static const CColor pink = _Fixed(0xFFDB2777);

  /// This color, more see-through. 0 is invisible, 1 changes nothing.
  CColor withOpacity(double opacity) => _Faded(this, opacity);

  /// The Flutter color at [context].
  Color of(BuildContext context) => resolve(CTheme.of(context).colors);

  /// The Flutter color in a theme with these [colors].
  Color resolve(CColors colors);
}

Color _accent(CColors c) => c.accent;
Color _neutral(CColors c) => c.neutral;
Color _success(CColors c) => c.success;
Color _warning(CColors c) => c.warning;
Color _danger(CColors c) => c.danger;
Color _background(CColors c) => c.background;
Color _surface(CColors c) => c.surface;
Color _overlay(CColors c) => c.overlay;

/// Internal. What [CColor.auto] stands for where a color is needed.
extension CColorOr on CColor {
  /// This color, or [usual] if it is [CColor.auto].
  CColor or(CColor usual) => this == CColor.auto ? usual : this;
}

Color _field(CColors c) => c.field;
Color _fill(CColors c) => c.fill;
Color _foreground(CColors c) => c.foreground;
Color _muted(CColors c) => c.muted;
Color _border(CColors c) => c.border;
Color _backdrop(CColors c) => c.backdrop;
Color _separator(CColors c) => c.separator;

class _Auto extends CColor {
  const new() : super._();

  @override
  Color resolve(CColors colors) => throw FlutterError(
    'CColor.auto has no color of its own.\n'
    'It only works in a style, where it brings back the default.',
  );

  @override
  String toString() => 'CColor.auto';
}

class _Fixed extends CColor {
  const new(this.argb) : super._();

  final int argb;

  @override
  Color resolve(CColors colors) => Color(argb);

  @override
  bool operator ==(Object other) => other is _Fixed && other.argb == argb;

  @override
  int get hashCode => argb.hashCode;

  @override
  String toString() =>
      'CColor(0x${argb.toRadixString(16).padLeft(8, '0').toUpperCase()})';
}

class _From extends CColor {
  const new(this.color) : super._();

  final Color color;

  @override
  Color resolve(CColors colors) => color;

  @override
  bool operator ==(Object other) => other is _From && other.color == color;

  @override
  int get hashCode => color.hashCode;

  @override
  String toString() => 'CColor.from($color)';
}

class _Token extends CColor {
  const new(this.name, this.read) : super._();

  final String name;
  final Color Function(CColors colors) read;

  @override
  Color resolve(CColors colors) => read(colors);

  @override
  bool operator ==(Object other) => other is _Token && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'CColor.$name';
}

class _Adaptive extends CColor {
  const new({required this.light, required this.dark}) : super._();

  final CColor light;
  final CColor dark;

  @override
  Color resolve(CColors colors) =>
      (colors.brightness == Brightness.dark ? dark : light).resolve(colors);

  @override
  bool operator ==(Object other) =>
      other is _Adaptive && other.light == light && other.dark == dark;

  @override
  int get hashCode => Object.hash(light, dark);

  @override
  String toString() => 'CColor.adaptive(light: $light, dark: $dark)';
}

class _Faded extends CColor {
  const new(this.base, this.opacity) : super._();

  final CColor base;
  final double opacity;

  @override
  Color resolve(CColors colors) {
    final color = base.resolve(colors);
    return color.withValues(alpha: color.a * opacity);
  }

  @override
  bool operator ==(Object other) =>
      other is _Faded && other.base == base && other.opacity == opacity;

  @override
  int get hashCode => Object.hash(base, opacity);

  @override
  String toString() => '$base.withOpacity($opacity)';
}
