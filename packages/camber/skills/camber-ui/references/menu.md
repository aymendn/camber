# Menu

Offer a short list of actions next to the control that opens it.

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

### CMenu

A list of actions that opens next to a button.

Creates a menu.

| Parameter | Default | Description |
| --- | --- | --- |
| `builder`<br>`CPopupBuilder` | **Required** | Builds what opens the menu, usually a button that calls `CPopupController.toggle`. |
| `items`<br>`List<Widget>` | **Required** | The content: `CMenuItem`, `CMenuSection`, `CSubmenu`, `CMenuSeparator` or any other widget. |
| `controller`<br>`CPopupController?` | `null` | Opens and closes the menu from elsewhere. |
| `side`<br>`CSide` | `CSide.bottom` | Which side to open on, if there is room. |
| `align`<br>`CAlign` | `CAlign.start` | How the menu lines up with the button. |
| `gap`<br>`double` | `6` | The space between the button and the menu. |
| `onOpen`<br>`VoidCallback?` | `null` | Called when the menu opens. |
| `onClose`<br>`VoidCallback?` | `null` | Called when the menu starts to close. |
| `style`<br>`CMenuStyle?` | `null` | Changes the look of this menu only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CContextMenu

A menu that opens where the user right-clicks or long-presses.

Adds a menu to `child`.

| Parameter | Default | Description |
| --- | --- | --- |
| `items`<br>`List<Widget>` | **Required** | The content, the same as in a `CMenu`. |
| `child`<br>`Widget` | **Required** | What the menu is about. |
| `controller`<br>`CPopupController?` | `null` | Opens and closes the menu from elsewhere. |
| `enabled`<br>`bool` | `true` | Whether the menu opens. |
| `onOpen`<br>`VoidCallback?` | `null` | Called when the menu opens. |
| `onClose`<br>`VoidCallback?` | `null` | Called when the menu starts to close. |
| `style`<br>`CMenuStyle?` | `null` | Changes the look of this menu only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CMenuItem

One action of a `CMenu`.

Creates an item. It is disabled while `onPressed` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | What it does. |
| `onPressed`<br>`VoidCallback?` | **Required** | Called when pressed, after the menu has started to close. |
| `leading`<br>`Widget?` | `null` | Shown before the label, usually an icon. |
| `description`<br>`String?` | `null` | Shown below the label. |
| `trailing`<br>`Widget?` | `null` | Shown at the end, such as a keyboard shortcut. |
| `shortcut`<br>`String?` | `null` | The keys that do the same, like `⌘C`. Shown at the end, but not listened to. |
| `selected`<br>`bool?` | `null` | Whether to show a check mark. Null for items that can't be checked. |
| `exclusive`<br>`bool` | `false` | Whether selecting this one deselects the others, as screen readers say. |
| `color`<br>`CColor?` | `null` | What the action means, such as `CColor.danger` for a destructive one. |
| `closeOnPress`<br>`bool` | `true` | Whether the menu closes when this is pressed. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CMenuSection

A titled group of items in a `CMenu`.

Creates a section.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | What the items have in common. |
| `items`<br>`List<Widget>` | **Required** | The items. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSubmenu

An item of a `CMenu` that unfolds more items below it.

Creates a submenu.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | What the items have in common. |
| `items`<br>`List<Widget>` | **Required** | The items inside. |
| `leading`<br>`Widget?` | `null` | Shown before the label, usually an icon. |
| `enabled`<br>`bool` | `true` | Whether it can be opened. |
| `open`<br>`bool` | `false` | Whether the items are visible at first. Changing it opens or closes them. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CMenuStyle

The look of a `CMenu`, and of the options of a select.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The box around the items. |
| `item`<br>`CPartStyle?` | `null` | Each item. It is `hovered` with the pointer and with the keyboard. |
| `section`<br>`TextStyle?` | `null` | The font of a section title. |
| `minWidth`<br>`double?` | `null` | The smallest width. |
| `maxWidth`<br>`double?` | `null` | The largest width. |
| `maxHeight`<br>`double?` | `null` | The largest height. The items scroll when they don't fit. |


