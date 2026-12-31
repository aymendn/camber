# Swipe actions

Reveal row actions with a horizontal swipe.

## Usage

```dart
CSwipeActions(
  key: ValueKey(message.id),
  end: [
    CSwipeAction(
      'Archive',
      icon: archiveIcon,
      dismisses: true,
      onPressed: archive,
    ),
    CSwipeAction('Delete', icon: trashIcon, color: .danger, onPressed: delete),
  ],
  child: const CListItem('Receipt'),
)
```

## Order actions carefully

A full swipe activates the first action on that side. Put a reversible action first. With `dismisses: true`, the callback runs after the exit animation. Remove the item from your data then and use stable keys.

## Use the keyboard

Focus the row and press Left or Right to reveal actions. Tab to a button or press Escape to close. Give each icon a clear action label.

## API

### CSwipeActions

Reveals buttons behind a row. A full swipe activates the first on that side.

Creates a swipeable row.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The row at rest. |
| `start`<br>`List<CSwipeAction>` | `const []` | Buttons at the reading start, outermost first. |
| `end`<br>`List<CSwipeAction>` | `const []` | Buttons at the reading end, outermost first. |
| `style`<br>`CSwipeActionsStyle?` | `null` | Changes the look of these buttons only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSwipeAction

One button revealed by a `CSwipeActions` row.

Creates a swipe action.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | The caption and screen reader action. |
| `icon`<br>`Widget` | **Required** | Shown above the caption. |
| `onPressed`<br>`VoidCallback` | **Required** | Called on activation, after the exit animation if `dismisses` is true. |
| `color`<br>`CColor` | `CColor.accent` | The button fill and its contrasting foreground. |
| `dismisses`<br>`bool` | `false` | Slide out and collapse the row. Remove it in `onPressed`. |



### CSwipeActionsStyle

The look of a `CSwipeActions` row.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `actionWidth`<br>`double?` | `null` | Preferred width of each open button. |
| `label`<br>`TextStyle?` | `null` | The caption below each icon. |


