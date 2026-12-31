import 'package:camber/camber.dart';
import 'package:camber/src/primitives/surface.dart' show CLook;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _pink = Color(0xFFDB2777);
const _violet = Color(0xFF7C3AED);

const _hover = CPressState(hover: 1);
const _press = CPressState(hover: 1, press: 1);

/// What a button looks like, by the same steps as the real one.
CLook _button({
  CThemeData theme = const CThemeData(),
  Brightness brightness = Brightness.light,
  CSize size = CSize.md,
  CVariant variant = CVariant.filled,
  CColor? color,
  CButtonStyle? style,
  CPressState state = CPressState.idle,
}) {
  final values = CThemeValues(brightness, layers: [theme]);
  final s = values.style(const CButtonStyle(), style, [
    size,
    variant,
  ], CButtonStyle(color: color));
  return CLook.resolve(
    variant.resolve(
      values.colors,
      color: s.color,
      own: CPartStyle(
        background: s.background,
        foreground: s.foreground,
        border: s.border,
        hovered: s.hovered,
        focused: s.focused,
        pressed: s.pressed,
        disabled: s.disabled,
      ),
    ),
    values,
    state,
  );
}

void main() {
  final colors = CThemeValues(Brightness.light).colors;

  test('one color brings its own hover and readable text', () {
    final yellow = _button(color: .yellow);
    expect(yellow.foreground.computeLuminance(), lessThan(.1));
    expect(
      _button(color: .yellow, state: _hover).background,
      isNot(yellow.background),
    );
  });

  test('a color on a widget wins from a background in the theme', () {
    const theme = CThemeData(
      styles: [
        CButtonStyle(
          background: .surface,
          hovered: .new(background: .pink),
        ),
      ],
    );
    expect(_button(theme: theme).background, colors.surface);
    expect(_button(theme: theme, state: _hover).background, _pink);
    expect(_button(theme: theme, color: .violet).background, _violet);
  });

  test('what is closer drops every weaker hover, however it was written', () {
    for (final weak in const [
      CButtonStyle(hovered: .new(color: .pink)),
      CButtonStyle(hovered: .new(background: .pink)),
    ]) {
      final theme = CThemeData(styles: [weak]);
      expect(
        _button(theme: theme, state: _hover).background,
        isNot(_button(state: _hover).background),
      );
      for (final strong in const [
        CButtonStyle(color: .violet),
        CButtonStyle(background: .violet),
      ]) {
        expect(
          _button(theme: theme, style: strong, state: _hover).background,
          _button(style: strong, state: _hover).background,
        );
      }
    }
  });

  test('a press without its own fill keeps the one of hover', () {
    const style = CButtonStyle(
      hovered: .new(background: .pink),
      pressed: .new(scale: .9),
    );
    final look = _button(style: style, state: _press);
    expect(look.background, _pink);
    expect(look.scale, .9);
  });

  test('sizes and variants change only their own', () {
    const theme = CThemeData(
      styles: [
        CButtonStyle(
          height: 50,
          sizes: {.lg: .new(height: 60)},
          variants: {
            .ghost: .new(radius: .none, sizes: {.sm: .new(height: 20)}),
          },
        ),
      ],
    );
    final values = CThemeValues(Brightness.light, layers: const [theme]);
    CButtonStyle at(CSize size, CVariant variant) =>
        values.style(const CButtonStyle(), null, [size, variant]);
    expect(at(.md, .filled).height, 50);
    expect(at(.lg, .filled).height, 60);
    expect(at(.lg, .ghost).radius, CRadius.none);
    expect(at(.md, .filled).radius, isNull);
    expect(at(.sm, .ghost).height, 20);
  });

  test('a chosen text color survives a new background, until auto', () {
    const theme = CThemeData(styles: [CButtonStyle(foreground: .red)]);
    expect(
      _button(
        theme: theme,
        style: const .new(background: .yellow),
      ).foreground,
      CColor.red.resolve(colors),
    );
    expect(
      _button(
        theme: theme,
        style: const .new(background: .yellow, foreground: .auto),
      ).foreground.computeLuminance(),
      lessThan(.1),
    );
  });

  test('a disabled button does not react', () {
    const disabled = {WidgetState.disabled};
    expect(
      _button(state: const CPressState(states: disabled, hover: 1, press: 1))
          .background,
      _button().background,
    );
    expect(
      _button(state: const CPressState(states: disabled)).opacity,
      closeTo(.5, .01),
    );
  });

  test('any Flutter color works, and colors of the theme can be faded', () {
    expect(
      _button(color: const .from(Color(0xFF123456))).background,
      const Color(0xFF123456),
    );
    expect(
      _button(style: .new(background: CColor.accent.withOpacity(.5)))
          .background
          .a,
      closeTo(.5, .01),
    );
  });

  test('a color reads the same as a meaning and as a background', () {
    for (final color in const <CColor>[.danger, .red, .violet, .yellow]) {
      expect(
        _button(style: .new(background: color)).foreground,
        _button(color: color).foreground,
        reason: '$color',
      );
    }
  });

  test('text stays readable in every variant, color and mode', () {
    for (final brightness in Brightness.values) {
      final page = CThemeValues(brightness).colors.surface;
      for (final variant in CVariant.values) {
        for (final color in <CColor?>[
          null,
          .accent,
          .neutral,
          .danger,
          .success,
          .warning,
          .yellow,
          .black,
          .white,
        ]) {
          for (final state in const [CPressState.idle, _hover, _press]) {
            final look = _button(
              brightness: brightness,
              variant: variant,
              color: color,
              state: state,
            );
            final behind = Color.alphaBlend(look.background, page);
            expect(
              contrastRatio(look.foreground, behind),
              greaterThan(2.9),
              reason: '$variant $color $brightness ${state.hover}',
            );
          }
        }
      }
    }
  });
}
