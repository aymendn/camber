# Drawer

Open a panel from the side of the screen.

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

`side: .end` opens it from the other side. Both follow the reading direction. On phones, a [bottom sheet](bottom-sheet.md) is usually easier to reach.

## Scroll your own list

The content scrolls when it is too tall. Set `childScrolls: true` when `child` is a list that scrolls itself.

## Close it

A drawer has a close button as long as it is `dismissible`. Set `closeButton` to decide for yourself. With `draggable: false`, it does not follow a finger, which helps when something inside is dragged.

## API

### CDrawer

A panel from the side of the screen, for navigation or filters.

Creates the content. Open it with `show`.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String?` | `null` | What the drawer is about. |
| `description`<br>`String?` | `null` | More detail. |
| `child`<br>`Widget?` | `null` | Any other content. It scrolls if it doesn't fit. |
| `actions`<br>`List<Widget>` | `const []` | Buttons at the bottom, from top to bottom. They fill the width. |
| `closeButton`<br>`bool?` | `null` | Whether to show a button that closes the drawer. By default, there is one if the drawer is dismissible. |
| `childScrolls`<br>`bool` | `false` | Whether `child` scrolls by itself, such as a `ListView`. It then goes up to the edges of the drawer. |
| `style`<br>`CDrawerStyle?` | `null` | Changes the look of this drawer only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CDrawerStyle

The look of a `CDrawer`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The panel itself. Its radius is for the corners away from the edge of the screen. |
| `title`<br>`TextStyle?` | `null` | The font of the title. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |
| `barrier`<br>`CColor?` | `null` | The color over the page behind. Set it in the theme, because it is there before the drawer is. |
| `width`<br>`double?` | `null` | The width, if the screen is wide enough. A part of the page always stays visible. |


