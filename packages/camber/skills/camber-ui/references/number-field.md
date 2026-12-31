# Number field

Enter a number directly or adjust it with step buttons.

## Usage

```dart
CNumberField(
  label: 'Guests',
  value: guests,
  min: 1,
  max: 8,
  onChanged: (value) => setState(() => guests = value),
)
```

## Choose precision

Use an `int` for whole quantities. For a `double`, set `decimals: 2` and `step: 0.25` for quarter units. Typed numbers are rounded and kept inside the bounds when the user is done.

## Fit a row

`compact: true` hides the visible label. Provide `semanticLabel` so a screen reader can distinguish the quantity controls on different rows.

## Leave it empty

`value` can be null. Then the field shows its `placeholder`, and the buttons start from zero or the smallest number. `prefixText` and `suffixText` stay around the number, such as a currency or a unit:

```dart
CNumberField<int>(
  label: 'Weight',
  value: weight,
  placeholder: '0',
  suffixText: 'kg',
  onCleared: () => setState(() => weight = null),
  onChanged: (value) => setState(() => weight = value),
)
```

## API

### CNumberField

A number you can type or adjust in steps. Typed edits are rounded and clamped when submitted or when focus leaves the field.

Creates a number field. Use a `step` representable at `decimals`.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T?` | **Required** | The current number. |
| `onChanged`<br>`ValueChanged<T>?` | **Required** | Receives a committed number. Null disables the field. |
| `min`<br>`num?` | `null` | Lower limit and Home key destination. |
| `max`<br>`num?` | `null` | Upper limit and End key destination. |
| `step`<br>`num` | `1` | Amount per press. Page Up and Page Down take ten steps. |
| `decimals`<br>`int` | `0` | Decimal places to keep and display. |
| `label`<br>`String?` | `null` | Text above the field. |
| `description`<br>`String?` | `null` | Help below the field. |
| `error`<br>`String?` | `null` | Replaces `description` when invalid. |
| `validator`<br>`FormFieldValidator<T>?` | `null` | Returns what is wrong with the number, or null. See `CValidators`. |
| `semanticLabel`<br>`String?` | `null` | Read instead of `label`. Useful in compact mode. |
| `compact`<br>`bool` | `false` | Gives an inline quantity control a short width and hides the label. |
| `readOnly`<br>`bool` | `false` | Whether the number can only be read and selected. |
| `placeholder`<br>`String?` | `null` | Shown while there is no value. |
| `prefixText`<br>`String?` | `null` | Text in front of the number, such as `€`. |
| `suffixText`<br>`String?` | `null` | Text behind the number, such as `kg`. |
| `onSubmitted`<br>`ValueChanged<T>?` | `null` | Called with the number when the user presses Enter or the key on the keyboard for it. By default, Enter submits the form on a computer. |
| `onCleared`<br>`VoidCallback?` | `null` | Lets the user empty the field, and is called when they do. Set the value to null then. Without it, an empty field goes back to the last number. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on its surface. |
| `focusNode`<br>`FocusNode?` | `null` | Controls keyboard focus. |
| `style`<br>`CNumberFieldStyle?` | `null` | Changes the look of this field only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CNumberFieldStyle

The look of a `CNumberField`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `field`<br>`CFieldStyle?` | `null` | The field. Every kind of field follows `CFieldStyle` in the theme. |
| `button`<br>`CPartStyle?` | `null` | The minus and plus buttons. |
| `compactWidth`<br>`double?` | `null` | The preferred width in compact mode. |


