---
title: Menu
group: Overlays
order: 3
description: "Offer a short list of actions next to the control that opens it."
example: menu
demo: 0
---

## Usage

```dart
CMenu(
  builder: (_, menu) => CButton(
    onPressed: menu.toggle,
    child: const Text('Options'),
  ),
  items: [
    CMenuItem(onPressed: rename, child: const Text('Rename')),
    CMenuItem(onPressed: delete, danger: true,
      child: const Text('Delete')),
  ],
)
```

## Organize actions

Use `CMenuSection` for titled groups, `CMenuSeparator` for a break and `CSubmenu` for related choices. Set `onPressed: null` for an unavailable command.

## Keep a choice open

Use `selected` and `closeOnPress: false` for a toggle. Keep the trigger focusable so people can open the menu from the keyboard.

## API

<Api name="CMenu"/>

<Api name="CMenuItem"/>

<Api name="CMenuSection"/>

<Api name="CSubmenu"/>

<Api name="CMenuStyle"/>
