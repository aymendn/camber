---
title: Color picker
group: Forms
order: 11
description: "Choose a color by hue, saturation and brightness, with optional opacity."
example: color-picker
demo: 0
---

## Usage

Store a Flutter `Color` in your state, for example `Color accent = const Color(0xFF7654DF);`.

```dart
CColorPicker(
  value: accent,
  onChanged: (next) => setState(() => accent = next),
)
```

## Adjust the color

Choose a hue, then drag across the plane to increase saturation or up to increase brightness. The [sliders](docs/slider/) let keyboard users adjust the same values. Returning to gray preserves the hue so you can bring the color back by increasing saturation.

## Edit opacity

```dart
CColorPicker(
  value: tint,
  showAlpha: true,
  opacityLabel: 'Overlay opacity',
  onChanged: (next) => setState(() => tint = next),
)
```

With opacity visible, the first two digits of the hex readout are alpha, in Flutter's `#AARRGGBB` order. Hiding the slider preserves the current opacity. Pass `null` to `onChanged` to disable editing.

## API

<Api name="CColorPicker"/>
