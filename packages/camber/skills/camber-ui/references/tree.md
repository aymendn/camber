# Tree

Show rows inside of rows, such as files in folders.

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

### CTree

Rows inside of rows, such as files in folders.

Creates a tree.

| Parameter | Default | Description |
| --- | --- | --- |
| `nodes`<br>`List<CTreeNode<T>>` | **Required** | The rows at the top. |
| `value`<br>`T?` | `null` | The selected row. |
| `onChanged`<br>`ValueChanged<T>?` | `null` | Called with the row that was pressed. Without it, pressing a row with others inside only opens it. |
| `initiallyOpen`<br>`Set<T>` | `const {}` | The rows that start open. |
| `onExpand`<br>`Future<List<CTreeNode<T>>> Function(T value)?` | `null` | Finds the rows inside of one that is `lazy`, when it is first opened. |
| `style`<br>`CTreeStyle?` | `null` | Changes the look of this tree only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CTreeNode

One row of a `CTree`, with the rows inside of it.

Creates a row.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | The text of the row. |
| `value`<br>`T` | **Required** | What this row stands for. Different for every row in the tree. |
| `leading`<br>`Widget?` | `null` | Shown before the label, usually an icon. |
| `trailing`<br>`Widget?` | `null` | Shown at the end, such as a count. |
| `children`<br>`List<CTreeNode<T>>` | `const []` | The rows inside. |
| `lazy`<br>`bool` | `false` | Whether `CTree.onExpand` finds the `children` when the row is opened. |



### CTreeStyle

The look of a `CTree`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `item`<br>`CPartStyle?` | `null` | Each row. |
| `indent`<br>`double?` | `null` | How much further in each level starts. |


