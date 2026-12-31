# Radio

Show a short list of mutually exclusive choices side by side or in a column.

## Usage

```dart
CRadioGroup(
  label: 'Delivery',
  value: days,
  onChanged: (value) => setState(() => days = value),
  options: const [
    COption('Tomorrow', value: 1, description: '€5'),
    COption('In two days', value: 2, description: 'Free'),
  ],
)
```

Use `null` as the value for no initial selection.

## Use your own layout

`CRadioGroup.custom` takes any child. Put a `CRadio` for every value somewhere below it:

```dart
CRadioGroup.custom(
  value: days,
  onChanged: (value) => setState(() => days = value),
  child: const Row(
    spacing: 16,
    children: [
      CRadio(value: 1, label: 'Tomorrow'),
      CRadio(value: 2, label: 'In two days'),
    ],
  ),
)
```

`CRadio.custom` is a whole card that can be picked.

## Navigate the options

Tab into the group, then use the arrow keys to move between options. Disable one choice with `enabled: false` or the group with `onChanged: null`.

## Next to each other

`axis: .horizontal` puts short options on one line, and wraps them when there is no more room.

## API

### CRadioGroup

Lets the user pick one of a few options, all of them visible.

Creates a group. All options are disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T?` | **Required** | The selected option, or null for none. |
| `onChanged`<br>`ValueChanged<T>?` | **Required** | Called with the newly selected option. |
| `options`<br>`List<COption<T>>` | **Required** | What to choose from. |
| `label`<br>`String?` | `null` | Shown above the options. |
| `description`<br>`String?` | `null` | Shown below the options, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the current choice. |
| `validator`<br>`FormFieldValidator<T>?` | `null` | Returns what is wrong with the choice, or null. See `CValidators`. |
| `color`<br>`CColor?` | `null` | The circle of the chosen option. The accent by default. |
| `axis`<br>`Axis` | `Axis.vertical` | Whether the options are below or next to each other. Next to each other, they go on in the next line when there is no more room. |
| `style`<br>`CRadioGroupStyle?` | `null` | Changes the look of this group only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CRadioGroup.custom

Creates a group with any layout. Put a `CRadio` for each option somewhere inside of `_child`.

| Parameter | Default | Description |
| --- | --- | --- |
| `_child`<br>`Widget` | **Required** |  |
| `value`<br>`T?` | **Required** | The selected option, or null for none. |
| `onChanged`<br>`ValueChanged<T>?` | **Required** | Called with the newly selected option. |
| `label`<br>`String?` | `null` | Shown above the options. |
| `description`<br>`String?` | `null` | Shown below the options, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the current choice. |
| `validator`<br>`FormFieldValidator<T>?` | `null` | Returns what is wrong with the choice, or null. See `CValidators`. |
| `color`<br>`CColor?` | `null` | The circle of the chosen option. The accent by default. |
| `style`<br>`CRadioGroupStyle?` | `null` | Changes the look of this group only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### COption

One thing to choose from, in a select, radio group, toggle group or autocomplete.

Creates an option.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | The text to show, search and read out. |
| `value`<br>`T` | **Required** | What this option stands for. |
| `description`<br>`String?` | `null` | Shown below the label, while choosing. |
| `leading`<br>`Widget?` | `null` | Shown before the label, such as an icon or flag. |
| `enabled`<br>`bool` | `true` | Whether this option can be chosen. |



### CRadio

One option in a `CRadioGroup.custom`.

Creates an option.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T` | **Required** | What this option stands for. |
| `leading`<br>`Widget?` | `null` | An icon or avatar before the label. |
| `label`<br>`String?` | `null` | Shown next to the circle. Pressing it also selects the option. |
| `description`<br>`String?` | `null` | Shown below the `label`. |
| `enabled`<br>`bool` | `true` | Whether this option can be selected. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CRadio.custom

Creates an option with any widget as its label.

| Parameter | Default | Description |
| --- | --- | --- |
| `_child`<br>`Widget` | **Required** |  |
| `value`<br>`T` | **Required** | What this option stands for. |
| `enabled`<br>`bool` | `true` | Whether this option can be selected. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CRadioGroupStyle

The look of a `CRadioGroup` and the options in it.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `circle`<br>`CPartStyle?` | `null` | The circle. It is `selected` for the chosen option. |
| `dot`<br>`CColor?` | `null` | The dot of the chosen option. Readable on the circle by default. |
| `label`<br>`TextStyle?` | `null` | The font of the label of each option. |
| `gap`<br>`double?` | `null` | The space between options. |


