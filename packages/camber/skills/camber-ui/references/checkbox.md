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

## Ask for several things

A `CCheckboxGroup` has one label, one error and one value for all of its boxes:

```dart
CCheckboxGroup(
  label: 'Notify me about',
  value: topics,
  validator: CValidators.required('Pick at least one'),
  onChanged: (value) => setState(() => topics = value),
  options: const [
    COption('Comments', value: 'comments'),
    COption('Mentions', value: 'mentions'),
  ],
)
```

`controlLast: true` puts the boxes at the end of the line, as in a list of settings.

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
| `controlLast`<br>`bool` | `false` | Whether the box comes after the label, at the end of the line. |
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
| `controlLast`<br>`bool` | `false` | Whether the box comes after the label, at the end of the line. |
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



### CCheckboxGroup

Lets the user pick any number of options, all of them visible.

Creates a group. All options are disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`Set<T>` | **Required** | The options that are checked. |
| `onChanged`<br>`ValueChanged<Set<T>>?` | **Required** | Called with all options that are checked now. |
| `options`<br>`List<COption<T>>` | **Required** | What to choose from. |
| `label`<br>`String?` | `null` | Shown above the options. |
| `description`<br>`String?` | `null` | Shown below the options, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the current choice. |
| `validator`<br>`FormFieldValidator<Set<T>>?` | `null` | Returns what is wrong with the choice, or null. See `CValidators`. |
| `color`<br>`CColor?` | `null` | The boxes while checked. The accent by default. |
| `axis`<br>`Axis` | `Axis.vertical` | Whether the options are below or next to each other. Next to each other, they go on in the next line when there is no more room. |
| `controlLast`<br>`bool` | `false` | Whether each box comes after its label, at the end of the line. Only for options below each other. |
| `style`<br>`CCheckboxGroupStyle?` | `null` | Changes the look of this group only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CCheckboxGroupStyle

The look of a `CCheckboxGroup`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `checkbox`<br>`CCheckboxStyle?` | `null` | Each checkbox. |
| `gap`<br>`double?` | `null` | The space between options. |


