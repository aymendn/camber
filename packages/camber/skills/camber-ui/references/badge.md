# Badge

Attach a count or status dot to an existing widget.

## Usage

```dart
CBadge(
  count: unread,
  semanticLabel: '$unread unread messages',
  child: inboxIcon,
)
```

## Choose a dot, a count or a word

Omit `count` for a dot, or set `label: 'New'` for a word. Use `visible` to hide it. A count of zero or less hides the badge automatically.

## Limit the width

Counts above `maxCount` display a plus sign. The default spoken count stays exact. Use `semanticLabel` for a localized description.

## API

### CBadge

Adds a count or dot to a corner without changing the child's size.

Creates a badge. Omit `count` for a dot.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The widget behind the badge. |
| `count`<br>`int?` | `null` | The number to show. Zero and negative counts hide the badge. |
| `maxCount`<br>`int` | `99` | Counts above this show a plus sign. |
| `visible`<br>`bool` | `true` | Whether to show the badge. |
| `label`<br>`String?` | `null` | A word instead of a number, such as "New". |
| `color`<br>`CColor` | `CColor.danger` | The badge color. |
| `alignment`<br>`AlignmentDirectional` | `AlignmentDirectional.topEnd` | The corner to use, relative to the reading direction. |
| `semanticLabel`<br>`String?` | `null` | Announced alongside the child. Defaults to the full count. |
| `style`<br>`CBadgeStyle?` | `null` | Changes the look of this badge only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CBadgeStyle

The look of a `CBadge`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `background`<br>`CColor?` | `null` | The dot or count background. |
| `foreground`<br>`CColor?` | `null` | The count. |
| `border`<br>`CBorder?` | `null` | The gap around the badge. It has the color of the page by default. |
| `text`<br>`TextStyle?` | `null` | The font of the count. |


