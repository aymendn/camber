import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher closeToColor(int argb) => isSameColorAs(Color(argb), threshold: .006);

void main() {
  group('mixOklab', () {
    test('matches CSS color-mix(in oklab)', () {
      const red = Color(0xFFFF0000);
      const blue = Color(0xFF0000FF);
      // color-mix(in oklab, red, blue)
      expect(mixOklab(red, blue, .5), closeToColor(0xFF8C53A2));
      expect(mixOklab(red, blue, 0), red);
      expect(mixOklab(red, blue, 1), blue);
    });

    test('a transparent color only lowers the opacity', () {
      const red = Color(0xFFFF0000);
      expect(
        mixOklab(red, const Color(0x000000FF), .5),
        closeToColor(0x80FF0000),
      );
    });
  });

  group('CColors', () {
    test('shades follow their seed', () {
      const purple = Color(0xFF7C3AED);
      final before = CColors.light();
      final after = before.copyWith(accent: purple);

      final tone = after.tone(CColor.accent);
      expect(tone.solid, purple);
      expect(tone.hover, mixOklab(purple, tone.foreground, .1));
      expect(tone.soft, purple.withValues(alpha: .15));
      expect(after.focus, purple);
      expect(after.tone(CColor.danger).solid, before.tone(CColor.danger).solid);
    });

    test('a new accent gets a new foreground, unless it is set', () {
      const yellow = Color(0xFFFFCF1A);
      const pink = Color(0xFFFFC0CB);
      final blue = CColors.light(accentForeground: pink);

      expect(blue.accentForeground, pink);
      expect(blue.copyWith(muted: pink).accentForeground, pink);
      expect(
        blue.copyWith(accent: yellow).accentForeground,
        CColors.foregroundFor(yellow),
      );
      expect(
        blue.copyWith(accent: yellow, accentForeground: pink).accentForeground,
        pink,
      );
    });

    test('any accent stays readable as text', () {
      for (final base in [CColors.light(), CColors.dark()]) {
        for (var hue = 0.0; hue < 360; hue += 15) {
          for (final lightness in [.1, .5, .9]) {
            final accent = HSLColor.fromAHSL(1, hue, 1, lightness).toColor();
            final tone = base.copyWith(accent: accent).tone(CColor.accent);
            expect(
              contrastRatio(tone.softForeground, base.surface),
              greaterThan(3.4),
              reason: '$accent on ${base.brightness}',
            );
            expect(
              contrastRatio(tone.foreground, tone.solid),
              greaterThan(2.9),
              reason: 'text on $accent',
            );
          }
        }
      }
    });
  });
}
