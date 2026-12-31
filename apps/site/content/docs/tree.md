---
title: Tree
group: Display
order: 9
description: "Show rows inside of rows, such as files in folders."
example: tree
demo: 0
---

## Usage

```dart
CTree(
  value: file,
  onChanged: (value) => setState(() => file = value),
  initiallyOpen: const {'lib'},
  nodes: const [
    CTreeNode(
      'lib',
      value: 'lib',
      children: [CTreeNode('main.dart', value: 'lib/main.dart')],
    ),
  ],
)
```

The left and right arrow keys close and open a row.

## Load what is inside later

```dart
CTree(
  nodes: const [CTreeNode('Archive', value: 'archive', lazy: true)],
  onExpand: (folder) async => [
    for (final file in await api.files(folder)) CTreeNode(file, value: file),
  ],
)
```

`onExpand` runs when a `lazy` row is first opened. The row shows progress while it waits.

## API

<Api name="CTree"/>

<Api name="CTreeNode"/>

<Api name="CTreeStyle"/>
