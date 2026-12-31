---
title: Tab view
group: Navigation
order: 2
description: "Swipe between the views of your tabs."
example: tab-view
demo: 0
---

## Usage

Give it the same value as the [tabs](docs/tabs/) above it:

```dart
CTabs(value: tab, onChanged: select, tabs: tabs),
Expanded(
  child: CTabView(
    value: tab,
    onChanged: select,
    children: const {'photos': Photos(), 'albums': Albums()},
  ),
),
```

Each view is built when it is first shown, then keeps its state and scroll position. Jumping past several tabs does not flash the ones in between.

## Give it a height

The view fills the height it gets. Put it in an `Expanded` or a `SizedBox` when it is in a column.

## Turn off swiping

Set `swipeable: false` for content that is dragged itself, such as a map. `onChanged` is not needed then.

## Change the tabs

Views can come and go. The visible one stays where it is, with its state.

## API

<Api name="CTabView"/>
