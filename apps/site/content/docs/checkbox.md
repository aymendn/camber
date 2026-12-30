---
title: Checkbox
group: Forms
order: 5
description: "Let people select any number of independent options before submitting a form."
example: checkbox
demo: 0
---

## Usage

```dart
CCheckbox(
  label: const Text('Include receipts'),
  value: receipts,
  onChanged: (v) => setState(() => receipts = v),
)
```

## Show a partial selection

For a “Select all” row, derive `value` from the children. Pass `true` when all are selected, `false` when none are selected and `null` for a mixed group. The callback receives a boolean.

## Explain errors

Set `invalid` and put the correction in `description`. Supply `semanticLabel` when the box has no visible label. A null `onChanged` disables the control.

## API

<Api name="CCheckbox"/>

<Api name="CCheckboxStyle"/>
