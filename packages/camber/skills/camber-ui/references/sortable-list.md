# Sortable list

Drag rows into a new order and get the updated list.

## Usage

```dart
CSortableList<String>(
  items: chapters,
  itemKey: ValueKey.new,
  itemBuilder: (_, title) => Text(title),
  rowDecorator: (_, _, row) => CCard(
    style: const .new(padding: EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8)),
    child: row,
  ),
  onChanged: (next) => setState(() => chapters = next),
)
```

Drag the grip or press and hold a row. The row lifts as you drag and briefly highlights where it lands. The callback receives a new list in its final order. The original list stays unchanged.

## Keep row identity stable

The example assumes unique chapter titles. If titles can repeat or change, use a permanent ID such as `itemKey: (chapter) => ValueKey(chapter.id)`. A row's index changes when it moves.

## Choose how dragging starts

The grip starts a drag immediately. Swipe the row body to scroll, or set `longPress: false` to drag from the body immediately too. Pass a widget to `handle` to replace the grip or use `handle: null` to hide it. Set `handleSide: .start` to put it before the content. Setting `onChanged: null` disables sorting. The grip fades but stays, so rows keep their place and state.

Without a pointer, move the focus to a grip and press the up and down arrows, Home or End. Screen readers offer actions to move each row. Hiding the grip also removes the keyboard control.

## Customize the rows

Use `rowDecorator` to wrap the content and grip together. Rows have an 8 logical pixel gap between them by default. Set `spacing: 0` for flush rows and `padding` for space around the list.

Use `proxyDecorator` to draw your own lifted row. Set `dropDuration` to adjust the highlight after a move, or use `Duration.zero` to turn it off.

`onReorderStart` and `onReorderEnd` tell when a drag begins and where it ends. On a phone, lifting and moving a row gives the feedback in `haptic`.

## Fit the list

Use `Expanded` inside a bounded column to give the list the remaining height. For a short list inside a scrolling page, set `shrinkWrap: true` and `physics: const NeverScrollableScrollPhysics()`.

## API

### CSortableList

A controlled list with a drag handle.  Without a mouse or finger, rows move with the arrow keys, Home and End while their handle has the focus, and with the actions of a screen reader.

Supply a stable `itemKey` for each item, independent of its position.

| Parameter | Default | Description |
| --- | --- | --- |
| `items`<br>`List<T>` | **Required** | Current order. |
| `itemKey`<br>`Key Function(T)` | **Required** | Unique identity of an item. |
| `itemBuilder`<br>`Widget Function(BuildContext, T)` | **Required** | Builds the content beside the handle. |
| `onChanged`<br>`ValueChanged<List<T>>?` | **Required** | Receives a new list. Null disables sorting. |
| `handle`<br>`Widget?` | `const CSortableGrip()` | Drag immediately from this widget. Null hides the handle, and with it the way to sort with a keyboard. |
| `handleSide`<br>`CSide` | `CSide.end` | Where the `handle` is: `CSide.start` or `CSide.end`. |
| `spacing`<br>`double` | `8` | Vertical gap between rows, in logical pixels. |
| `rowDecorator`<br>`Widget Function(BuildContext, T, Widget)?` | `null` | Wraps the content and handle together, for example in a card. |
| `proxyDecorator`<br>`ReorderItemProxyDecorator?` | `null` | Replaces the lifted row's default outline, fill and shadow. |
| `dropDuration`<br>`Duration` | `const Duration(milliseconds: 550)` | How long the moved row stays highlighted. Use Duration.zero to disable. |
| `longPress`<br>`bool` | `true` | Require a long press on the row body. The handle always drags immediately. |
| `shrinkWrap`<br>`bool` | `false` | Measure the list by its contents. |
| `padding`<br>`EdgeInsetsGeometry` | `EdgeInsets.zero` | The space around all rows, which scrolls with them. |
| `physics`<br>`ScrollPhysics?` | `null` | How it scrolls. Use `NeverScrollableScrollPhysics` with `shrinkWrap` in a page that scrolls itself. |
| `controller`<br>`ScrollController?` | `null` | Controls scrolling. |
| `onReorderStart`<br>`ValueChanged<int>?` | `null` | Called with the index of a row when it is lifted. |
| `onReorderEnd`<br>`ValueChanged<int>?` | `null` | Called with the index where a row was dropped, before `onChanged`. |
| `haptic`<br>`CHaptic` | `CHaptic.selection` | The feedback when a row is lifted and when it moved. |
| `style`<br>`CSortableListStyle?` | `null` | Changes the look of this list only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSortableGrip

The default six-dot grip for `CSortableList`.

Creates a grip in the theme's muted color.

| Parameter | Default | Description |
| --- | --- | --- |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSortableListStyle

The look of a `CSortableList`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `proxy`<br>`CPartStyle?` | `null` | What is behind a row while it is dragged. |
| `highlight`<br>`CColor?` | `null` | Outlines the row while it is dragged, and where it lands. |
| `grip`<br>`CColor?` | `null` | The dots of the handle. |
| `radius`<br>`CRadius?` | `null` | The corners of the `proxy` and `highlight`. Use those of your rows. |


