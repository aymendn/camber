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
  items: [
    CMenuItem('Rename', onPressed: rename),
    CMenuItem('Delete', color: .danger, onPressed: delete),
  ],
  builder: (context, menu) => CButton('Options', onPressed: menu.toggle),
)
```

## Organize actions

```dart
CMenuSection('Sort by', [
  CMenuItem('Name', selected: byName, onPressed: sortByName),
  CMenuItem('Date', selected: !byName, onPressed: sortByDate),
])
```

`CMenuSection` titles a group, `CMenuSeparator` draws a line and `CSubmenu` holds related choices. Set `onPressed: null` for an unavailable command.

## Keep a choice open

Use `selected` and `closeOnPress: false` for a toggle. Keep the trigger focusable so people can open the menu from the keyboard.

## Open it with a right click

`CContextMenu` opens at the pointer, or after holding a finger on its child. It takes the same items:

```dart
CContextMenu(
  items: [
    CMenuItem('Open', onPressed: open),
    CMenuItem('Delete', color: .danger, onPressed: delete),
  ],
  child: FileCard(file),
)
```

Nobody sees that it is there, so offer the same actions somewhere else too.

## Shortcuts and submenus

`shortcut` shows keys next to an item, such as `Ctrl C`. It is only a hint, so listen for the keys yourself. Use `exclusive: true` when only one of several `selected` items can be on. `onOpen` and `onClose` tell you about the menu.

## API

<Api name="CMenu"/>

<Api name="CContextMenu"/>

<Api name="CMenuItem"/>

<Api name="CMenuSection"/>

<Api name="CSubmenu"/>

<Api name="CMenuStyle"/>
