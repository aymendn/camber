---
title: Resizable panels
group: App structure
order: 5
description: "Let people divide space between two panes by dragging a divider."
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

Give the split a bounded width and height. The first pane starts with 30% of the space remaining after the divider. Minimum sizes are in logical pixels. If both minimums cannot fit, the panes shrink in proportion to those minimums.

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

Use `initialFraction` for a starting position the widget manages. To restore a saved position, supply `fraction` and update it from `onChanged`. Nest a second split inside either pane for a third panel.

## Resize with the keyboard

Focus the divider and press the arrow keys along the split axis. Each press moves it by 16 logical pixels, within the size limits. In a horizontal split the first pane follows the reading direction.

## API

<Api name="CResizablePanels"/>
