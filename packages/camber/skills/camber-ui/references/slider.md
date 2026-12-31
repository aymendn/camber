# Slider

Adjust a numeric setting over a range, such as volume or brightness.

## Usage

```dart
CSlider(
  label: 'Volume',
  value: volume,
  max: 100,
  divisions: 20,
  format: (value) => '${value.round()}%',
  onChanged: (value) => setState(() => volume = value),
)
```

## Choose the step

`divisions` counts intervals. Twenty divisions from 0 to 100 give steps of five. Omit it for continuous dragging. Arrow keys move one division, or one twentieth of a continuous range.

## Pick a range

```dart
CSlider.range(
  label: 'Price',
  value: (low, high),
  max: 500,
  onChanged: (value) => setState(() => (low, high) = value),
)
```

## Announce and save the value

Without a `label`, name the control with `semanticLabel`. Move expensive work such as saving to `onChangeEnd`.

## Show the steps

`ticks: true` marks every division. `error` and `validator` work as in any other field. Home, End, Page Up and Page Down move the slider from the keyboard.

## API

### CSlider

Picks a value by dragging.

Creates a slider. It is disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`double` | **Required** | The current value. |
| `onChanged`<br>`ValueChanged<double>?` | **Required** | Called while dragging. |
| `min`<br>`double` | `0` | The lowest value. |
| `max`<br>`double` | `1` | The highest value. |
| `divisions`<br>`int?` | `null` | Limits the slider to this many equal steps. |
| `ticks`<br>`bool` | `false` | Whether to mark each of the `divisions` on the track. |
| `onChangeStart`<br>`ValueChanged<double>?` | `null` | Called with the value from before when the user takes hold of a thumb. |
| `onChangeEnd`<br>`ValueChanged<double>?` | `null` | Called when a drag or tap ends. |
| `error`<br>`String?` | `null` | What is wrong with the value. Replaces the message of the `validator`. |
| `validator`<br>`FormFieldValidator<double>?` | `null` | Checks the value when the `CForm` around it is submitted. |
| `label`<br>`String?` | `null` | Shown above the slider. |
| `format`<br>`String Function(double value)?` | `null` | Turns a value into text. It is shown next to the `label`, and read by screen readers, which hear a percentage otherwise. |
| `color`<br>`CColor?` | `null` | The filled part. The accent by default. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers instead of the `label`. |
| `style`<br>`CSliderStyle?` | `null` | Changes the look of this slider only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CSlider.range

Creates a slider with two knobs, for the lowest and highest value.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`(double, double)` | **Required** |  |
| `onChanged`<br>`ValueChanged<(double, double)>?` | **Required** |  |
| `min`<br>`double` | `0` | The lowest value. |
| `max`<br>`double` | `1` | The highest value. |
| `divisions`<br>`int?` | `null` | Limits the slider to this many equal steps. |
| `ticks`<br>`bool` | `false` | Whether to mark each of the `divisions` on the track. |
| `onChangeStart`<br>`ValueChanged<(double, double)>?` | `null` |  |
| `onChangeEnd`<br>`ValueChanged<(double, double)>?` | `null` |  |
| `error`<br>`String?` | `null` | What is wrong with the value. Replaces the message of the `validator`. |
| `validator`<br>`FormFieldValidator<(double, double)>?` | `null` |  |
| `label`<br>`String?` | `null` | Shown above the slider. |
| `format`<br>`String Function(double value)?` | `null` | Turns a value into text. It is shown next to the `label`, and read by screen readers, which hear a percentage otherwise. |
| `color`<br>`CColor?` | `null` | The filled part. The accent by default. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers instead of the `label`. |
| `style`<br>`CSliderStyle?` | `null` | Changes the look of this slider only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSliderStyle

The look of a `CSlider`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `track`<br>`CPartStyle?` | `null` | The empty part. The height of its size is how thick the slider is. |
| `fill`<br>`CPartStyle?` | `null` | The filled part. |
| `thumb`<br>`CPartStyle?` | `null` | The knob. Its corners follow the `track` unless set. |
| `label`<br>`TextStyle?` | `null` | The font of the label. |


