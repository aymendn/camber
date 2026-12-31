# Chip

Mark a status, filter a list, or show something people picked.

## Usage

```dart
const CChip('Paid', color: .success)
```

## Filter a list

With `onPressed`, a chip is a button. `selected` turns it into a filter that is on or off.

```dart
CChip('Unread', selected: unread, onPressed: toggleUnread)
```

## Let people remove it

```dart
CChip('ana@example.com', onRemoved: removeAna)
```

## Arrange several chips

Use a `Wrap` with spacing so they can flow to another line. Choose `size: .sm` for a dense row and keep the meaning in the text.

## Turn it off

`enabled: false` fades a chip and ignores presses. `semanticLabel` replaces what screen readers say when the label alone is too short.

## API

### CChip

A small label for a status, category, filter or count.

Creates a chip. It can be pressed if `onPressed` is given.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | The text. |
| `variant`<br>`CVariant` | `CVariant.soft` | How much the chip stands out. |
| `color`<br>`CColor?` | `null` | The meaning of the chip. Gray by default, or the accent for `CVariant.filled`. |
| `size`<br>`CSize` | `CSize.md` | The size. |
| `leading`<br>`Widget?` | `null` | Shown before the label. |
| `trailing`<br>`Widget?` | `null` | Shown after the label. |
| `onPressed`<br>`VoidCallback?` | `null` | Called when pressed. |
| `onRemoved`<br>`VoidCallback?` | `null` | Shows a button to remove the chip, and is called when it is pressed. |
| `selected`<br>`bool?` | `null` | Whether it is chosen. Null for chips that can't be. |
| `enabled`<br>`bool` | `true` | Whether it can be used. It fades otherwise. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers instead of the `label`. |
| `style`<br>`CChipStyle?` | `null` | Changes the look of this chip only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CChipStyle

The look of a `CChip`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`CColor?` | `null` | The main color. Everything else about the paint follows from it. |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | Text and icons. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `radius`<br>`CRadius?` | `null` | The corners. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the label. |
| `text`<br>`TextStyle?` | `null` | The font of the label. |
| `hovered`<br>`CStateStyle?` | `null` | While a mouse is over it, if it can be pressed. |
| `pressed`<br>`CStateStyle?` | `null` | While it is held down. |
| `selected`<br>`CStateStyle?` | `null` | While it is chosen. |
| `sizes`<br>`Map<CSize, CChipStyle>?` | `null` | More changes for one size. |
| `variants`<br>`Map<CVariant, CChipStyle>?` | `null` | More changes for one variant. |


