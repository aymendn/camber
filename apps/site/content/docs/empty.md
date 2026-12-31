---
title: Empty
group: Feedback
order: 6
description: "Say why there is nothing here, and what to do about it."
example: empty
demo: 0
---

## Usage

```dart
CEmpty(
  'No orders yet',
  description: 'They show up here as soon as someone buys something.',
  icon: const Icon(boxIcon),
  actions: [CButton('Share your shop', onPressed: share)],
)
```

## Use it in a list

```dart
CScaffold.list(
  title: 'Orders',
  itemCount: orders.length,
  itemBuilder: (context, i) => OrderRow(orders[i]),
  empty: const CEmpty('No orders yet'),
)
```

It also fits the `empty` of a [table](docs/table/).

## API

<Api name="CEmpty"/>

<Api name="CEmptyStyle"/>
