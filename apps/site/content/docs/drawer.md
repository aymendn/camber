---
title: Drawer
group: Overlays
order: 6
description: "Open a panel from the side of the screen."
example: drawer
demo: 0
---

## Usage

```dart
CDrawer.show<void>(
  context,
  builder: (context) => CDrawer(
    title: 'Filters',
    actions: [CButton('Show 24 results', onPressed: apply)],
    child: const Filters(),
  ),
);
```

It can be dragged back to its side, and closes with the back button and Escape. The future completes with the value given to `Navigator.pop`.

## Choose the side

`side: .end` opens it from the other side. Both follow the reading direction. On phones, a [bottom sheet](docs/bottom-sheet/) is usually easier to reach.

## Scroll your own list

The content scrolls when it is too tall. Set `childScrolls: true` when `child` is a list that scrolls itself.

## Close it

A drawer has a close button as long as it is `dismissible`. Set `closeButton` to decide for yourself. With `draggable: false`, it does not follow a finger, which helps when something inside is dragged.

## API

<Api name="CDrawer"/>

<Api name="CDrawerStyle"/>
