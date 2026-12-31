---
title: Swipe actions
group: Gestures
order: 2
description: "Reveal row actions with a horizontal swipe."
example: swipe-actions
demo: 0
---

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

<Api name="CSwipeActions"/>

<Api name="CSwipeAction"/>

<Api name="CSwipeActionsStyle"/>
