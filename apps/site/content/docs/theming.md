---
title: Theming
group: Theming
order: 1
description: "Change one value for the whole app, or one detail of one button."
---

## Change the whole app

A `CThemeData` says what is different about your design. Leave out the rest.

```dart
CApp(
  theme: const CThemeData(
    accent: .orange,
    radius: 8,
    density: .comfortable,
    headingFont: 'Fraunces',
    motion: .lively,
  ),
  home: const HomePage(),
)
```

Every component works out its look from these values, so one change reaches all of them. `radius` is the radius of buttons and cards, and smaller parts scale with it.

Try values in the [playground](playground/) and press **Copy this theme** to get the code.

## Pick colors

A `CColor` is a name, one of your own colors, or one for each mode:

```dart
const CThemeData(
  accent: .violet,
  success: .new(0xFF0F766E),
  background: .adaptive(light: .new(0xFFFAF6F0), dark: .new(0xFF1A1410)),
)
```

Hover colors, soft backgrounds and readable text are worked out from the one you pick. Use `.from(color)` for a Flutter `Color`, such as `Colors.red`.

## Change only one mode

`light`, `dark` and `highContrast` take the same values, on top of the others.

```dart
const CThemeData(
  accent: .blue,
  dark: .new(accent: .teal, background: .black),
)
```

## Change all components of a kind

Add styles to the theme. Set only what is different, for every button or for some of them:

```dart
const CThemeData(
  styles: [
    CButtonStyle(
      radius: .full,
      sizes: {.lg: .new(height: 60)},
      variants: {.outline: .new(border: .new(.accent, width: 2))},
    ),
    CFieldStyle(radius: .sm),
    CCardStyle(shadow: .none, border: .new(.border)),
  ],
)
```

`CFieldStyle` changes all fields at once, and `CMenuStyle` all menus.

## Change one component

`color` is enough most of the time. `style` takes the same type as the theme, down to each state:

```dart
CButton(
  'Buy now',
  onPressed: buy,
  style: const .new(
    color: .pink,
    radius: .full,
    hovered: .new(scale: 1.03),
    pressed: .new(background: .black),
  ),
)
```

The styles are plain constants, so give one you use often a name.

## Change part of the screen

```dart
CTheme(
  data: const .new(accent: .violet, radius: 0),
  child: checkout,
)
```

Everything else keeps following the app. Dialogs and sheets opened from there look the same as the part they came from. `CTheme(mode: .dark, child: hero)` keeps a part dark.

## What wins

1. The component’s own look
2. `styles` in the theme, in order
3. Every `CTheme` around it, from the outside in
4. Its own parameters, such as `color`
5. Its `style`

Inside one style, the size wins over the general part, the variant over the size, and the state over all of them.

## Style the parts

Components with more than one part name them in their style. Every part is a `CPartStyle`, so there is one thing to learn:

```dart
CSwitch(
  value: on,
  onChanged: toggle,
  style: const .new(
    track: .new(
      background: .neutral,
      selected: .new(background: .success),
    ),
    thumb: .new(radius: .sm),
  ),
)
```

## Read the values

```dart
Text(
  'Order total',
  style: context.text.lg.semibold.copyWith(color: context.colors.muted),
)
```

`context.colors` has the final colors as Flutter colors, and `context.text` the text styles. `CTheme.of(context)` has everything.

## Add your own values

Put an object of your own type into `extensions`:

```dart
class ChartColors {
  const ChartColors({required this.gain, required this.loss});

  final CColor gain;
  final CColor loss;
}

const theme = CThemeData(
  extensions: [ChartColors(gain: .green, loss: .red)],
);
```

Read it with `CTheme.extension<ChartColors>(context).gain.resolve(context.colors)`.

## Haptics

Camber requests haptic feedback in Android and iOS apps by default. Use `CThemeData(haptics: .off)` to silence a screen or the whole app. Use `.on` to request feedback on other platforms too. The device decides whether to play it.

Selection controls request a selection click. Filled and soft buttons use a light impact. Danger buttons use a medium impact. Override one button with `haptic: .none`, `.selection`, `.light` or `.medium`. The theme can silence all four.

## API

<Api name="CThemeData"/>

<Api name="CTheme"/>

<Api name="CColor"/>

<Api name="CPartStyle"/>

<Api name="CStateStyle"/>

<Api name="CRadius"/>

<Api name="CBorder"/>

<Api name="CShadow"/>

<Api name="CDensity"/>

<Api name="CThemeRoot"/>
