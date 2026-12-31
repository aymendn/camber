# Tab view

Swipe between the views of your tabs.

## Usage

Give it the same value as the [tabs](tabs.md) above it:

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

### CTabView

The content below a `CTabs`. Swiping sideways goes to the next tab.

Creates the views.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T` | **Required** | The visible view. |
| `children`<br>`Map<T, Widget>` | **Required** | The view of each tab, in the same order as the tabs. |
| `onChanged`<br>`ValueChanged<T>?` | `null` | Called when the user swipes to another view. Only needed while `swipeable`. |
| `swipeable`<br>`bool` | `true` | Whether swiping changes the view. Turn it off for content that is dragged itself, such as a map. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


