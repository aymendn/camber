---
title: Popover
group: Overlays
order: 4
description: "Attach extra information or a small form to a trigger."
example: popover
demo: 0
---

## Usage

```dart
CPopover(
  builder: (_, popup) => CButton(
    onPressed: popup.toggle,
    child: const Text('Delivery details'),
  ),
  content: (_) => const Text('Arrives in two days.'),
)
```

## Place the panel

Choose a preferred `side` and `align`. Use `gap` to leave space between the trigger and the panel. Test near the screen edges.

## Close after an action

From inside `content`, call `CPopupController.of(context).close()` after a choice. Give longer forms a [bottom sheet](docs/bottom-sheet/) so there is room for the keyboard.

## API

<Api name="CPopover"/>

<Api name="CPopupSide"/>

<Api name="CPopupAlign"/>

<Api name="CPopoverStyle"/>
