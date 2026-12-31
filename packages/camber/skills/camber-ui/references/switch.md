# Switch

Turn a setting on or off and apply the change immediately.

## Usage

```dart
CSwitch(
  label: 'Daily reminders',
  value: reminders,
  onChanged: (value) => setState(() => reminders = value),
)
```

## Keep the label stable

Use the setting name in both states. Tapping the label also toggles the switch. With no visible label, supply `semanticLabel` so people hear what the switch controls.

## Handle a pending update

Set `onChanged` to `null` while a change is pending. If saving fails, restore the prior value and explain the failure. For choices that wait for a form submission, use a [checkbox](checkbox.md).

## Use another label

`CSwitch.custom` takes any widget as its label. `size` changes how large the switch is.

## API

### CSwitch

Turns one setting on or off, effective immediately.

Creates a switch. It is disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`bool` | **Required** | Whether the switch is on. |
| `onChanged`<br>`ValueChanged<bool>?` | **Required** | Called with the new value. |
| `label`<br>`String?` | `null` | Shown at the start of the row. Pressing it also toggles the switch. |
| `description`<br>`String?` | `null` | Shown below the `label`. |
| `color`<br>`CColor?` | `null` | The track while on. The accent by default. |
| `size`<br>`CSize` | `CSize.md` | How large the switch is. The label stays as it is. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. Give one if there is no `label`. |
| `style`<br>`CSwitchStyle?` | `null` | Changes the look of this switch only. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CSwitch.custom

Creates a switch with your own content in place of the label.

| Parameter | Default | Description |
| --- | --- | --- |
| `_child`<br>`Widget` | **Required** |  |
| `value`<br>`bool` | **Required** | Whether the switch is on. |
| `onChanged`<br>`ValueChanged<bool>?` | **Required** | Called with the new value. |
| `color`<br>`CColor?` | `null` | The track while on. The accent by default. |
| `size`<br>`CSize` | `CSize.md` | How large the switch is. The label stays as it is. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. Give one if there is no `label`. |
| `style`<br>`CSwitchStyle?` | `null` | Changes the look of this switch only. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSwitchStyle

The look of a `CSwitch`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `track`<br>`CPartStyle?` | `null` | The background. It is `selected` while on. |
| `thumb`<br>`CPartStyle?` | `null` | What moves. Its size and corners follow the `track` unless set. |
| `label`<br>`TextStyle?` | `null` | The font of the label. |


