---
title: Table
group: Display
order: 8
description: "Show rows of data that can be sorted, selected and opened."
example: table
demo: 0
---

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

Pass a [CEmpty](docs/empty/) as `empty`.

## Show that rows are coming

While `loading` is true and there are no rows yet, the table shows their outlines.

## Change a header

`headerBuilder` replaces the label of a column, for example to add an icon. `maxLines` lets its cells wrap.

## API

<Api name="CTable"/>

<Api name="CColumn"/>

<Api name="CSort"/>

<Api name="CTableStyle"/>
