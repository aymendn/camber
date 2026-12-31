# Popover

Attach extra information or a small form to a trigger.

## Usage

```dart
CPopover(
  content: (context) => const Text('Arrives in two days.'),
  builder: (context, popup) =>
      CButton('Delivery details', onPressed: popup.toggle),
)
```

## Place the panel

Choose a preferred `side` and `align`. It flips when there is no room. Use `gap` to leave space between the trigger and the panel.

## Close after an action

From inside `content`, call `CPopupController.of(context).close()` after a choice. Give longer forms a [bottom sheet](bottom-sheet.md) so there is room for the keyboard.

## Taps outside

A tap outside only closes the panel. Set `consumeOutsideTaps: false` to let it reach what is below as well. For a list that scrolls by itself, set `childScrolls: true`.

## API

### CPopover

Any content in a small panel that opens next to a button.

Creates a popover.

| Parameter | Default | Description |
| --- | --- | --- |
| `builder`<br>`CPopupBuilder` | **Required** | Builds what opens the popover, usually a button that calls `CPopupController.toggle`. |
| `content`<br>`WidgetBuilder` | **Required** | Builds what is inside. |
| `controller`<br>`CPopupController?` | `null` | Opens and closes the popover from elsewhere. |
| `side`<br>`CSide` | `CSide.bottom` | Which side to open on, if there is room. |
| `align`<br>`CAlign` | `CAlign.center` | How the popover lines up with the button. |
| `gap`<br>`double` | `8` | The space between the button and the popover. |
| `takesFocus`<br>`bool` | `true` | Move keyboard focus into the panel when opened. |
| `consumeOutsideTaps`<br>`bool` | `true` | Whether a tap elsewhere only closes the panel. Otherwise it also reaches what is there. |
| `childScrolls`<br>`bool` | `false` | Whether the content scrolls by itself, like a list. It then has no padding around it. |
| `onOpen`<br>`VoidCallback?` | `null` | Called when it opens. |
| `onClose`<br>`VoidCallback?` | `null` | Called when it starts to close. |
| `style`<br>`CPopoverStyle?` | `null` | Changes the look of this popover only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSide

Which side of its trigger a popup opens on. It moves to the opposite side when there isn't enough room.

| Value | Meaning |
| --- | --- |
| `top` | Above. |
| `bottom` | Below. |
| `start` | Before, in reading direction. Goes below if neither side has room. |
| `end` | After, in reading direction. Goes below if neither side has room. |


### CAlign

How a popup lines up with its trigger, along the side it opens on.

| Value | Meaning |
| --- | --- |
| `start` | With the leading or top edge. |
| `center` | In the middle. |
| `end` | With the trailing or bottom edge. |


### CPopoverStyle

The look of a `CPopover`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The box around the content. |
| `maxWidth`<br>`double?` | `null` | The largest width. |
| `maxHeight`<br>`double?` | `null` | The largest height. The content scrolls when it doesn't fit. |


