import 'dart:math' as math;
import 'dart:ui';

/// Mixes [amount] (0 to 1) of [other] into [base], like CSS
/// `color-mix(in oklab, ...)`.
///
/// Oklab keeps mixes at an even perceived brightness, so a shade derived from
/// any color looks as deliberate as a hand-picked one. `Color.lerp` works on
/// raw sRGB values and turns muddy.
Color mixOklab(Color base, Color other, double amount) {
  final t = amount.clamp(0.0, 1.0);
  if (t == 0) return base;
  if (t == 1) return other;
  final alpha = base.a * (1 - t) + other.a * t;
  if (alpha == 0) return const Color(0x00000000);

  final (l1, a1, b1) = _toOklab(base);
  final (l2, a2, b2) = _toOklab(other);
  // Premultiplied, so a transparent color adds no hue of its own.
  final w1 = base.a * (1 - t) / alpha;
  final w2 = other.a * t / alpha;
  return _fromOklab(
    l1 * w1 + l2 * w2,
    a1 * w1 + a2 * w2,
    b1 * w1 + b2 * w2,
    alpha,
  );
}

/// The WCAG contrast ratio between two opaque colors, from 1 to 21.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

(double, double, double) _toOklab(Color color) {
  final r = _toLinear(color.r);
  final g = _toLinear(color.g);
  final b = _toLinear(color.b);
  final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

Color _fromOklab(double lightness, double a, double b, double alpha) {
  final l = _cube(lightness + 0.3963377774 * a + 0.2158037573 * b);
  final m = _cube(lightness - 0.1055613458 * a - 0.0638541728 * b);
  final s = _cube(lightness - 0.0894841775 * a - 1.2914855480 * b);
  return Color.from(
    alpha: alpha,
    red: _toGamma(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
    green: _toGamma(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
    blue: _toGamma(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s),
  );
}

double _toLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _toGamma(double c) {
  final value = c <= 0.0031308
      ? 12.92 * c
      : 1.055 * math.pow(c, 1 / 2.4).toDouble() - 0.055;
  return value.clamp(0.0, 1.0);
}

double _cbrt(double x) => x <= 0 ? 0 : math.pow(x, 1 / 3).toDouble();

double _cube(double x) => x * x * x;
