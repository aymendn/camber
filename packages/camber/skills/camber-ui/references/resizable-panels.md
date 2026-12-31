# Resizable panels

Let people divide space between panels by dragging the dividers between them.

## Split a workspace

```dart
const SizedBox(
  height: 320,
  child: CResizablePanels(
    initialFraction: .3,
    minFirst: 100,
    minSecond: 160,
    semanticLabel: 'File browser width',
    first: Text('Files'),
    second: Text('Editor'),
  ),
)
```

Give the split a bounded width and height. The first pane starts with 30% of the space remaining after the divider. Minimum sizes are in logical pixels. If both minimums cannot fit, the panes shrink in proportion to those minimums. `maxFirst` and `maxSecond` set the largest sizes.

## Remember the split

```dart
CResizablePanels(
  axis: Axis.vertical,
  fraction: editorShare,
  onChanged: (next) => setState(() => editorShare = next),
  first: editor,
  second: console,
)
```

Use `initialFraction` for a starting position the widget manages. To restore a saved position, supply `fraction` and update it from `onChanged`. `onChangeEnd` is a good time to save it.

## Use more panels, or pixels

`CResizablePanels.multi` takes any number of panels, each with its own limits:

```dart
CResizablePanels.multi(
  panels: [
    CResizablePanel(
      initialSize: 180,
      minSize: 120,
      maxSize: 280,
      collapsible: true,
      child: files,
    ),
    CResizablePanel(minSize: 200, child: editor),
    CResizablePanel(initialSize: 200, fixed: true, child: inspector),
  ],
)
```

- With `initialSize`, a panel starts at that many pixels and keeps its size when the window changes. The others divide the rest by their `flex`.
- With `fixed: true`, it always has that size.
- With `collapsible: true`, it closes when dragged well below `minSize`, to `collapsedSize`.

Nest a split with another `axis` inside a panel for layouts such as a code editor.

## Move panels from a button

```dart
CButton('Files', onPressed: () => panels.toggle(0))
```

Keep a `CResizablePanelsController` in state and pass it as `controller`. It can also `collapse`, `expand`, `resize` and `reset`, and knows the current `sizes`.

## Resize with the keyboard

Focus the divider and press the arrow keys along the split axis. Each press moves it by 16 logical pixels, or 64 with Shift, within the size limits. Home and End move it all the way. In a horizontal split the first pane follows the reading direction. Pressing a divider twice puts it back.

## Change the divider

`CResizablePanelsStyle` changes the pill and the space around it, and `divider` adds a line along the whole length. `handleBuilder` draws your own handle.

## API

### CResizablePanels

Panels that share their space, with dividers to drag between them.

Creates two panels.  Use `initialFraction` for local state or `fraction` for external state.

| Parameter | Default | Description |
| --- | --- | --- |
| `first`<br>`Widget` | **Required** | Panel at the start or top. |
| `second`<br>`Widget` | **Required** | Panel at the end or bottom. |
| `axis`<br>`Axis` | `Axis.horizontal` | Direction of layout and movement. |
| `initialFraction`<br>`double` | `.5` | Starting share of usable space for the first panel. |
| `fraction`<br>`double?` | `null` | Controlled share of usable space, from zero to one. |
| `onChanged`<br>`ValueChanged<double>?` | `null` | Receives the new share after applying the size limits. |
| `onChangeStart`<br>`ValueChanged<double>?` | `null` | Called with the share when a drag starts. |
| `onChangeEnd`<br>`ValueChanged<double>?` | `null` | Called with the share when a drag or another change is over. A good time to save it. |
| `minFirst`<br>`double` | `0` | Minimum logical pixels for the first panel. |
| `maxFirst`<br>`double` | `double.infinity` | Maximum logical pixels for the first panel. |
| `minSecond`<br>`double` | `0` | Minimum logical pixels for the second panel. |
| `maxSecond`<br>`double` | `double.infinity` | Maximum logical pixels for the second panel. If both maximums together don't fill the space, the second panel takes the rest. |
| `enabled`<br>`bool` | `true` | Whether the dividers can be moved. |
| `handleBuilder`<br>`Widget Function(BuildContext context, CPressState state)?` | `null` | Draws your own handle in the middle of each divider. |
| `semanticLabel`<br>`String?` | `null` | Accessible name of the dividers. `CLabels.resize` by default. |
| `controller`<br>`CResizablePanelsController?` | `null` | Moves the panels from outside. |
| `style`<br>`CResizablePanelsStyle?` | `null` | Changes the look of these dividers only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CResizablePanels.multi

Creates any number of panels, each with its own limits.

| Parameter | Default | Description |
| --- | --- | --- |
| `panels`<br>`List<CResizablePanel>` | **Required** | All panels of `CResizablePanels.multi`, in reading order. |
| `axis`<br>`Axis` | `Axis.horizontal` | Direction of layout and movement. |
| `onSizesChanged`<br>`ValueChanged<List<double>>?` | `null` | Receives the size of every panel in logical pixels, on each change. |
| `onSizesChangeEnd`<br>`ValueChanged<List<double>>?` | `null` | Like `onSizesChanged`, but only when a change is over. |
| `enabled`<br>`bool` | `true` | Whether the dividers can be moved. |
| `handleBuilder`<br>`Widget Function(BuildContext context, CPressState state)?` | `null` | Draws your own handle in the middle of each divider. |
| `semanticLabel`<br>`String?` | `null` | Accessible name of the dividers. `CLabels.resize` by default. |
| `controller`<br>`CResizablePanelsController?` | `null` | Moves the panels from outside. |
| `style`<br>`CResizablePanelsStyle?` | `null` | Changes the look of these dividers only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CResizablePanel

One of the panels in `CResizablePanels.multi`.

Creates a panel that takes a share of the space, or `initialSize` pixels.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The content. |
| `flex`<br>`double` | `1` | The share of the space that is left after all panels with an `initialSize`. |
| `initialSize`<br>`double?` | `null` | The size to start with, in logical pixels. The panel keeps its size when the space around it changes, instead of its share. |
| `minSize`<br>`double` | `0` | The smallest size, in logical pixels. |
| `maxSize`<br>`double` | `double.infinity` | The largest size, in logical pixels. |
| `fixed`<br>`bool` | `false` | Whether the size always stays `initialSize`. Dividers next to it move the closest panels that can change. |
| `collapsible`<br>`bool` | `false` | Whether the panel closes when dragged well below `minSize`. |
| `collapsedSize`<br>`double` | `0` | The size while collapsed, such as the width of a row of icons. |
| `initiallyCollapsed`<br>`bool` | `false` | Whether a `collapsible` panel starts collapsed. |



### CResizablePanelsController

Changes the panels of a `CResizablePanels` from outside, for example from a button.



### CResizablePanelsStyle

The look of the dividers of `CResizablePanels`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `handle`<br>`CPartStyle?` | `null` | The pill to drag. It is `pressed` while dragged. |
| `divider`<br>`CPartStyle?` | `null` | The line along the whole divider. Invisible by default. |
| `gripWidth`<br>`double?` | `null` | The space between two panels. |
| `handleLength`<br>`double?` | `null` | The long side of the pill. Zero hides it. |
| `handleThickness`<br>`double?` | `null` | The short side of the pill. |
| `dividerThickness`<br>`double?` | `null` | The width of the line. |


