---
title: Resizable panels
group: App structure
order: 5
description: "Let people divide space between panels by dragging the dividers between them."
example: resizable-panels
demo: 0
---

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

<Api name="CResizablePanels"/>

<Api name="CResizablePanel"/>

<Api name="CResizablePanelsController"/>

<Api name="CResizablePanelsStyle"/>
