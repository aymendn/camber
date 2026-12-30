---
title: Card
group: Display
order: 3
description: "Group related content on a shared surface."
example: card
demo: 0
---

## Usage

```dart
CCard(
  onPressed: openInvoice,
  child: const Text('Invoice 1042'),
)
```

## Make the surface interactive

Set `onPressed` when the whole card opens one destination. Leave it unset for a container with separate buttons.

## Nest surfaces

Use `.secondary` or `.tertiary` to distinguish levels. Adjust the inset with `CCardStyle(padding: EdgeInsets.all(20))`.

## API

<Api name="CCard"/>

<Api name="CCardVariant"/>

<Api name="CCardStyle"/>
