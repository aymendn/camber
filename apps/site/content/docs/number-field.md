---
title: Number field
group: Forms
order: 8
description: "Enter a number directly or adjust it with step buttons."
example: number-field
demo: 0
---

## Usage

```dart
CNumberField<int>(
  label: 'Guests',
  value: guests,
  min: 1,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
)
```

## Choose precision

Use `int` for whole quantities. Use `CNumberField<double>` with `decimals: 2` and `step: 0.25` for quarter units. Typed edits round and clamp to the bounds on submission or focus loss.

## Fit a row

`compact: true` hides the visible label. Provide `semanticLabel` so a screen reader can distinguish the quantity controls on different rows.

## API

<Api name="CNumberField"/>

<Api name="CNumberFieldStyle"/>
