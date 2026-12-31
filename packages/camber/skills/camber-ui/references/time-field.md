# Time field

Pick a time of the day, with 12 or 24 hours like the device.

## Usage

```dart
CTimeField(
  label: 'Reminder',
  value: reminder,
  minuteStep: 5,
  onChanged: (value) => setState(() => reminder = value),
)
```

It opens wheels in a sheet on phones and in a popover on larger screens. The digits and arrow keys work too.

## Work with times

`CTime` is a time without a date. Put it on a day to get a `DateTime`:

```dart
const opening = CTime(9, 30);
final start = opening.on(DateTime(2027, 1, 31));
```

For a day and a time in one field, use `CDateField(time: true)`.

## Limit choices

```dart
CTimeField(
  label: 'Pickup',
  min: const CTime(9),
  max: const CTime(18),
  minuteStep: 15,
  value: pickup,
  onChanged: (value) => setState(() => pickup = value),
)
```

## Put it in the page

`CTimePicker` shows the wheels without a field:

```dart
CTimePicker(
  value: alarm,
  onChanged: (value) => setState(() => alarm = value),
)
```

## Pick a clock

It follows the device. `use24HourFormat` decides for everyone.

## API

### CTimeField

A field for a time of the day.

Creates a field. It is disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`CTime?` | **Required** | The chosen time, or null for none. |
| `onChanged`<br>`ValueChanged<CTime>?` | **Required** | Called with the newly chosen time. |
| `min`<br>`CTime?` | `null` | The earliest time that can be chosen. |
| `max`<br>`CTime?` | `null` | The latest time that can be chosen. |
| `minuteStep`<br>`int` | `1` | The minutes between two choices, such as 5 or 15. |
| `label`<br>`String?` | `null` | Shown above the field. |
| `description`<br>`String?` | `null` | Shown below the field unless there is an error. |
| `error`<br>`String?` | `null` | Explains the problem and highlights the field. |
| `validator`<br>`FormFieldValidator<CTime>?` | `null` | Returns what is wrong with the time, or null. See `CValidators`. |
| `onCleared`<br>`VoidCallback?` | `null` | Shows a button to choose nothing again, and is called when it is pressed. |
| `placeholder`<br>`String?` | `null` | Shown while nothing is chosen. |
| `leading`<br>`Widget?` | `null` | Shown before the time. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on the page. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `use24HourFormat`<br>`bool?` | `null` | Whether to count 24 hours. By default, it follows the device. |
| `presentation`<br>`CPresentation` | `CPresentation.adaptive` | Whether the picker opens next to the field or as a sheet. |
| `style`<br>`CTimeFieldStyle?` | `null` | Changes the look of this field only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CTimePicker

Wheels to pick a time of the day, in the page.

Creates a picker. It is disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`CTime` | **Required** | The chosen time. |
| `onChanged`<br>`ValueChanged<CTime>?` | **Required** | Called when a wheel stops at another time. |
| `min`<br>`CTime?` | `null` | The earliest time that can be chosen. |
| `max`<br>`CTime?` | `null` | The latest time that can be chosen. |
| `minuteStep`<br>`int` | `1` | The minutes between two choices, such as 5 or 15. |
| `rows`<br>`int` | `5` | How many numbers are visible in each wheel. An odd number. |
| `autofocus`<br>`bool` | `false` | Whether to take the keyboard focus when first shown. |
| `use24HourFormat`<br>`bool?` | `null` | Whether to count 24 hours. By default, it follows the device. |
| `style`<br>`CTimePickerStyle?` | `null` | Changes the look of this picker only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CTime

A time of the day, without a date.

Creates a time from an `hour` of 0 to 23 and a `minute`.

| Parameter | Default | Description |
| --- | --- | --- |
| `hour`<br>`int` | **Required** | The hour, from 0 to 23. |
| `minute`<br>`int` | `0` | The minute, from 0 to 59. |

#### CTime.of

The time of `date`.

| Parameter | Default | Description |
| --- | --- | --- |
| `date`<br>`DateTime` | **Required** |  |

#### CTime.now

The current time.



### CTimeFieldStyle

The look of a `CTimeField`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `field`<br>`CFieldStyle?` | `null` | The field. Every kind of field follows `CFieldStyle` in the theme. |
| `picker`<br>`CTimePickerStyle?` | `null` | The wheels that open. |



### CTimePickerStyle

The look of a `CTimePicker`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `item`<br>`CPartStyle?` | `null` | Each number. The one in the middle is `selected`. |
| `band`<br>`CPartStyle?` | `null` | The bar behind the chosen time. |
| `itemHeight`<br>`double?` | `null` | The height of a number. |


