---
title: Chip
group: Display
order: 4
description: "Mark a short category or status beside an item."
example: chip
demo: 0
---

## Usage

```dart
const CChip(
  color: .success,
  child: Text('Paid'),
)
```

## Set emphasis

The default `.soft` variant gives the label a quiet background. Choose `size: .sm` for a dense row and keep the meaning in the text.

## Arrange several chips

Use a `Wrap` with spacing so the labels can flow to another line. Chips display information. Use a [button](docs/button/) for an action.

## API

<Api name="CChip"/>

<Api name="CChipVariant"/>

<Api name="CChipStyle"/>
