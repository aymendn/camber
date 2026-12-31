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

The code of the color can be typed or pasted, also in the short form `F80`. Hide the field with `showHex: false`. `label`, `description`, `error` and `validator` work like in any other field of a [form](form.md).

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

### CColorPicker

A color field with a saturation/value plane and keyboard-accessible sliders.

Edits `value` in HSV. Hidden opacity is preserved.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`Color` | **Required** | Selected sRGB color. |
| `onChanged`<br>`ValueChanged<Color>?` | **Required** | Receives live changes. Null disables editing. |
| `onChangeEnd`<br>`ValueChanged<Color>?` | `null` | Called once with the last color when a drag, tap or edit ends. A good moment to save. |
| `showAlpha`<br>`bool` | `false` | Allow editing opacity. |
| `showHex`<br>`bool` | `true` | Whether the code of the color can be read and typed, such as `#FF8800`. With `showAlpha`, it starts with the opacity: `#80FF8800`. |
| `swatches`<br>`List<Color>` | `const []` | Colors to pick with one tap. |
| `label`<br>`String?` | `null` | Shown above the picker. |
| `description`<br>`String?` | `null` | Shown below the picker, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the color. |
| `validator`<br>`FormFieldValidator<Color>?` | `null` | Returns what is wrong with the color, or null. See `CForm`. |
| `hueLabel`<br>`String?` | `null` | Hue slider label, instead of `CLabels.hue`. |
| `saturationLabel`<br>`String?` | `null` | Saturation slider label, instead of `CLabels.saturation`. |
| `brightnessLabel`<br>`String?` | `null` | Brightness slider label, instead of `CLabels.brightness`. |
| `opacityLabel`<br>`String?` | `null` | Opacity slider label, instead of `CLabels.opacity`. |
| `style`<br>`CColorPickerStyle?` | `null` | Changes the look of this picker only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CColorPickerStyle

The look of a `CColorPicker`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `plane`<br>`CPartStyle?` | `null` | The large field of colors. Only its radius and border are used. |
| `planeHeight`<br>`double?` | `null` | The height of the `plane`. |
| `thumb`<br>`CPartStyle?` | `null` | The circle in the `plane`. It shows the color unless it has a fill. |
| `swatch`<br>`CPartStyle?` | `null` | The preview, and each preset. Its fill is the color. |
| `slider`<br>`CSliderStyle?` | `null` | The sliders. Their track is the gradient. |
| `hex`<br>`CFieldStyle?` | `null` | The field for the code of the color. |
| `gap`<br>`double?` | `null` | The space between the parts. |


