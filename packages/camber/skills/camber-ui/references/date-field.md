# Date field

Choose dates from a field that opens a calendar in a sheet or popover.

## Usage

```dart
CDateField(
  label: 'Departure',
  value: departure,
  firstDate: DateTime.now(),
  onChanged: (value) => setState(() => departure = value),
)
```

It opens a calendar in a sheet on phones and in a popover on larger screens.

## Limit choices

Use `firstDate` and `lastDate` for bounds and `isUnavailable` for exceptions. With `onCleared`, there is a button to empty the field.

## Pick a pair

`CDateField.range` takes a `CDateRange`. The picker stays open until both days are chosen.

```dart
CDateField.range(
  label: 'Vacation',
  value: vacation,
  onChanged: (value) => setState(() => vacation = value),
)
```

## Add a time

```dart
CDateField(
  label: 'Starts',
  time: true,
  value: start,
  onChanged: (value) => setState(() => start = value),
)
```

For a time alone, use a [time field](time-field.md).

## Write dates your way

`format` turns a date into the text of the field. `minuteStep` limits the minutes when there is a time, and `presentation` picks a menu or a sheet on every device.

## API

### CDateField

A field that opens a calendar in a sheet on phones or a popover elsewhere.

Picks a day. A null callback disables the field.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`DateTime?` | **Required** | The chosen day. |
| `onChanged`<br>`ValueChanged<DateTime>?` | **Required** | Called when a day is chosen. |
| `firstDate`<br>`DateTime?` | `null` | The earliest allowed day, inclusive. |
| `lastDate`<br>`DateTime?` | `null` | The latest allowed day, inclusive. |
| `isUnavailable`<br>`bool Function(DateTime day)?` | `null` | Days that cannot be chosen or crossed. |
| `time`<br>`bool` | `false` | Whether to pick a time of the day as well. The value then has both. |
| `minuteStep`<br>`int` | `1` | The minutes between two choices, when there is a `time`. |
| `label`<br>`String?` | `null` | Shown above the field. |
| `description`<br>`String?` | `null` | Shown below the field unless there is an error. |
| `error`<br>`String?` | `null` | Explains the problem and highlights the field. |
| `validator`<br>`FormFieldValidator<DateTime>?` | `null` | Returns what is wrong with the date, or null. See `CValidators`. |
| `onCleared`<br>`VoidCallback?` | `null` | Shows a button to choose nothing again, and is called when it is pressed. |
| `placeholder`<br>`String?` | `null` | Shown while nothing is chosen. |
| `leading`<br>`Widget?` | `null` | Shown before the date. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on the page. |
| `focusNode`<br>`FocusNode?` | `null` | Controls keyboard focus on the field. |
| `format`<br>`String Function(DateTime day)?` | `null` | Writes a day in the field, in place of `CLabels.date`. With `time`, it writes that too. |
| `presentation`<br>`CPresentation` | `CPresentation.adaptive` | Whether the calendar opens next to the field or as a sheet. |
| `style`<br>`CDateFieldStyle?` | `null` | Changes the look of this field only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CDateField.range

Picks both ends of a range before closing the calendar.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`CDateRange?` | **Required** | The chosen range. |
| `onChanged`<br>`ValueChanged<CDateRange>?` | **Required** | Called when both days have been chosen. |
| `firstDate`<br>`DateTime?` | `null` | The earliest allowed day, inclusive. |
| `lastDate`<br>`DateTime?` | `null` | The latest allowed day, inclusive. |
| `isUnavailable`<br>`bool Function(DateTime day)?` | `null` | Days that cannot be chosen or crossed. |
| `label`<br>`String?` | `null` | Shown above the field. |
| `description`<br>`String?` | `null` | Shown below the field unless there is an error. |
| `error`<br>`String?` | `null` | Explains the problem and highlights the field. |
| `validator`<br>`FormFieldValidator<CDateRange>?` | `null` |  |
| `onCleared`<br>`VoidCallback?` | `null` | Shows a button to choose nothing again, and is called when it is pressed. |
| `placeholder`<br>`String?` | `null` | Shown while nothing is chosen. |
| `leading`<br>`Widget?` | `null` | Shown before the date. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on the page. |
| `focusNode`<br>`FocusNode?` | `null` | Controls keyboard focus on the field. |
| `format`<br>`String Function(DateTime day)?` | `null` | Writes a day in the field, in place of `CLabels.date`. With `time`, it writes that too. |
| `presentation`<br>`CPresentation` | `CPresentation.adaptive` | Whether the calendar opens next to the field or as a sheet. |
| `style`<br>`CDateFieldStyle?` | `null` | Changes the look of this field only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CDateFieldStyle

The look of a `CDateField`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `field`<br>`CFieldStyle?` | `null` | The field. Every kind of field follows `CFieldStyle` in the theme. |
| `calendar`<br>`CCalendarStyle?` | `null` | The calendar that opens. |
| `timePicker`<br>`CTimePickerStyle?` | `null` | The wheels below it, when there is a time. |


