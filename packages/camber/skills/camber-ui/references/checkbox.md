# Checkbox

Let people select any number of independent options before submitting a form.

## Usage

```dart
CCheckbox(
  label: 'Include receipts',
  value: receipts,
  onChanged: (value) => setState(() => receipts = value),
)
```

## Show a partial selection

For a “Select all” row, derive `value` from the children. Pass `true` when all are selected, `false` when none are selected and `null` for a mixed group. The callback receives a boolean.

## Require an answer

Inside of a [form](form.md), use a validator. Outside of one, set `error`.

```dart
CCheckbox(
  label: 'I agree to the terms',
  value: agreed,
  validator: CValidators.required(),
  onChanged: (value) => setState(() => agreed = value),
)
```

Use `CCheckbox.custom` for a label with links. A null `onChanged` disables the control.

## API

### CCheckbox

Selects any number of options, or confirms something.

Creates a checkbox. It is disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`bool?` | **Required** | Whether the box is checked. Null means partly checked. |
| `onChanged`<br>`ValueChanged<bool>?` | **Required** | Called with the new value. |
| `label`<br>`String?` | `null` | Shown next to the box. Pressing it also toggles the box. |
| `description`<br>`String?` | `null` | Shown below the `label`. |
| `error`<br>`String?` | `null` | What is wrong. Also highlights the box. |
| `validator`<br>`FormFieldValidator<bool>?` | `null` | Returns what is wrong with the value, or null. See `CValidators`. |
| `color`<br>`CColor?` | `null` | The box while checked. The accent by default. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. Give one if there is no `label`. |
| `style`<br>`CCheckboxStyle?` | `null` | Changes the look of this checkbox only. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CCheckbox.custom

Creates a checkbox with any widget as its label.

| Parameter | Default | Description |
| --- | --- | --- |
| `_child`<br>`Widget` | **Required** |  |
| `value`<br>`bool?` | **Required** | Whether the box is checked. Null means partly checked. |
| `onChanged`<br>`ValueChanged<bool>?` | **Required** | Called with the new value. |
| `error`<br>`String?` | `null` | What is wrong. Also highlights the box. |
| `validator`<br>`FormFieldValidator<bool>?` | `null` | Returns what is wrong with the value, or null. See `CValidators`. |
| `color`<br>`CColor?` | `null` | The box while checked. The accent by default. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. Give one if there is no `label`. |
| `style`<br>`CCheckboxStyle?` | `null` | Changes the look of this checkbox only. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CCheckboxStyle

The look of a `CCheckbox`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `box`<br>`CPartStyle?` | `null` | The box. It is `selected` while checked. |
| `check`<br>`CColor?` | `null` | The check mark. Readable on the box by default. |
| `label`<br>`TextStyle?` | `null` | The font of the label. |


