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
  content: (context) => const Text('Arrives in two days.'),
  builder: (context, popup) =>
      CButton('Delivery details', onPressed: popup.toggle),
)
```

## Place the panel

Choose a preferred `side` and `align`. It flips when there is no room. Use `gap` to leave space between the trigger and the panel.

## Close after an action

From inside `content`, call `CPopupController.of(context).close()` after a choice. Give longer forms a [bottom sheet](docs/bottom-sheet/) so there is room for the keyboard.

## Taps outside

A tap outside only closes the panel. Set `consumeOutsideTaps: false` to let it reach what is below as well. For a list that scrolls by itself, set `childScrolls: true`.

## API

<Api name="CPopover"/>

<Api name="CSide"/>

<Api name="CAlign"/>

<Api name="CPopoverStyle"/>
