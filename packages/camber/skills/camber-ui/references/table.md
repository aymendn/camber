# Table

Show rows of data that can be sorted, selected and opened.

## Usage

```dart
CTable<Order>(
  rows: orders,
  onRowPressed: open,
  columns: [
    CColumn('Order', cell: (order) => Text(order.id)),
    CColumn(
      'Total',
      align: .end,
      sortBy: (order) => order.total,
      cell: (order) => Text('\$${order.total}'),
    ),
  ],
)
```

Write the type of a row, as in `CTable<Order>`, so that Dart knows it in the columns.

## Sort

A column with `sortBy` can be sorted by pressing its header: up, then down, then back to the order of `rows`. To sort on your server, take over with `sort` and `onSort`, which gets null for no order:

```dart
CTable<Order>(
  rows: orders,
  columns: columns,
  sort: sort,
  onSort: (value) => load(sort: value),
)
```

## Select rows

```dart
CTable<Order>(
  rows: orders,
  columns: columns,
  selected: selected,
  onSelected: (rows) => setState(() => selected = rows),
)
```

## Show many rows

In an `Expanded` or another limited height, the rows scroll below the header and only the visible ones are built. When the columns need more room than there is, the table scrolls sideways.

## Say why it is empty

Pass a [CEmpty](empty.md) as `empty`.

## Show that rows are coming

While `loading` is true and there are no rows yet, the table shows their outlines.

## Change a header

`headerBuilder` replaces the label of a column, for example to add an icon. `maxLines` lets its cells wrap.

## API

### CTable

Rows of data in columns, which can be sorted and selected.

Creates a table.

| Parameter | Default | Description |
| --- | --- | --- |
| `rows`<br>`List<T>` | **Required** | The data, one object for each row. |
| `columns`<br>`List<CColumn<T>>` | **Required** | What to show of each row. |
| `onRowPressed`<br>`ValueChanged<T>?` | `null` | Called when a row is pressed. |
| `selected`<br>`Set<T>?` | `null` | The chosen rows. |
| `onSelected`<br>`ValueChanged<Set<T>>?` | `null` | Adds checkboxes, and is called with all chosen rows. |
| `sort`<br>`CSort?` | `null` | How the rows are sorted at first. With `onSort`, how they are now. |
| `onSort`<br>`ValueChanged<CSort?>?` | `null` | Called when the user wants another order, if you sort the rows yourself, for example on a server. By default the table sorts them. |
| `empty`<br>`Widget?` | `null` | Shown when there are no rows, usually a `CEmpty`. |
| `loading`<br>`bool` | `false` | Whether the rows are on their way. Shows their outlines if there are none yet. |
| `controller`<br>`ScrollController?` | `null` | Controls the scroll position of the rows. |
| `style`<br>`CTableStyle?` | `null` | Changes the look of this table only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CColumn

One column of a `CTable`.

Creates a column.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | The name of the column. Leave it empty for a column of buttons. |
| `cell`<br>`Widget Function(T row)` | **Required** | Builds the cell of a row. Text gets a single line. |
| `sortBy`<br>`Comparable<Object?> Function(T row)?` | `null` | What to sort by. With it, pressing the label sorts the rows. |
| `width`<br>`double?` | `null` | A fixed width. By default, columns share the room. |
| `flex`<br>`int` | `1` | The share of the room this column gets. |
| `minWidth`<br>`double` | `96` | The least width when sharing. Where that is too much for all columns, the table scrolls sideways. |
| `align`<br>`CAlign` | `CAlign.start` | Where the content sits in the column. |
| `maxLines`<br>`int?` | `1` | How many lines a text can have before it is cut off. Null for all. |
| `headerBuilder`<br>`WidgetBuilder?` | `null` | Replaces the `label` in the header, for example with an icon. Give what has no text a label for screen readers. |



### CSort

How a `CTable` is sorted.

Sorts by a column, counted from 0.

| Parameter | Default | Description |
| --- | --- | --- |
| `column`<br>`int` | **Required** | The index of the column. |
| `descending`<br>`bool` | `false` | Whether the largest value comes first. |



### CTableStyle

The look of a `CTable`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The box around everything. |
| `header`<br>`CPartStyle?` | `null` | The row with the names of the columns. |
| `row`<br>`CPartStyle?` | `null` | Every other row. It is `selected` while it is chosen. |
| `cell`<br>`CPartStyle?` | `null` | Each cell, also in the header. Only its padding and text are used. |
| `separator`<br>`CColor?` | `null` | The lines between rows. |


