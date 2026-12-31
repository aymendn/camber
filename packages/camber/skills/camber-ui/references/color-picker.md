# Color picker

Choose a color by hue, saturation and brightness, with optional opacity.

## Usage

Store a Flutter `Color` in your state, for example `Color accent = const Color(0xFF7654DF);`.

```dart
CColorPicker(
  value: accent,
  onChanged: (next) => setState(() => accent = next),
)
```

## Adjust the color

Choose a hue, then drag across the plane to increase saturation or up to increase brightness. The [sliders](slider.md) let keyboard users adjust the same values. Returning to gray preserves the hue so you can bring the color back by increasing saturation.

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

### CColorPicker

A color field with a saturation/value plane and keyboard-accessible sliders.

Edits `value` in HSV. Hidden opacity is preserved.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`Color` | **Required** | Selected sRGB color. |
| `onChanged`<br>`ValueChanged<Color>?` | **Required** | Receives live changes. Null disables editing. |
| `showAlpha`<br>`bool` | `false` | Allow editing opacity. |
| `hueLabel`<br>`String` | `'Hue'` | Hue slider label. |
| `saturationLabel`<br>`String` | `'Saturation'` | Saturation slider label. |
| `brightnessLabel`<br>`String` | `'Brightness'` | Brightness slider label. |
| `opacityLabel`<br>`String` | `'Opacity'` | Opacity slider label. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


