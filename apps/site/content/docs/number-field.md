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
CNumberField(
  label: 'Guests',
  value: guests,
  min: 1,
  max: 8,
  onChanged: (value) => setState(() => guests = value),
)
```

## Choose precision

Use an `int` for whole quantities. For a `double`, set `decimals: 2` and `step: 0.25` for quarter units. Typed numbers are rounded and kept inside the bounds when the user is done.

## Fit a row

`compact: true` hides the visible label. Provide `semanticLabel` so a screen reader can distinguish the quantity controls on different rows.

## API

<Api name="CNumberField"/>

<Api name="CNumberFieldStyle"/>
