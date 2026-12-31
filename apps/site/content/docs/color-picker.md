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

`onChanged` is called for every step of a drag. Use `onChangeEnd` to save the color once the drag, tap or edit is over.

## Type a code or tap a preset

```dart
CColorPicker(
  label: 'Brand color',
  swatches: const [Color(0xFF2563EB), Color(0xFF16A34A)],
  value: brand,
  onChanged: (next) => setState(() => brand = next),
  onChangeEnd: save,
)
```

The code of the color can be typed or pasted, also in the short form `F80`. Hide the field with `showHex: false`. `label`, `description`, `error` and `validator` work like in any other field of a [form](docs/form/).

## Edit opacity

```dart
CColorPicker(
  value: tint,
  showAlpha: true,
  opacityLabel: 'Overlay opacity',
  onChanged: (next) => setState(() => tint = next),
)
```

With opacity visible, the first two digits of the hex field are alpha, in Flutter's `#AARRGGBB` order. Hiding the slider preserves the current opacity. Pass `null` to `onChanged` to disable editing.

## Translate it

The labels of the sliders come from `CLabels`, so translate them once for the whole app. `hueLabel` and the others change them in one place.

## API

<Api name="CColorPicker"/>

<Api name="CColorPickerStyle"/>
