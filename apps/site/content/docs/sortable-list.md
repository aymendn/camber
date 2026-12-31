---
title: Sortable list
group: Gestures
order: 3
description: "Drag rows into a new order and get the updated list."
example: sortable-list
demo: 0
---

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

<Api name="CSortableList"/>

<Api name="CSortableGrip"/>

<Api name="CSortableListStyle"/>
