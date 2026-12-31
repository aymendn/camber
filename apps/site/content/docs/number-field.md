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

## Leave it empty

`value` can be null. Then the field shows its `placeholder`, and the buttons start from zero or the smallest number. `prefixText` and `suffixText` stay around the number, such as a currency or a unit:

```dart
CNumberField<int>(
  label: 'Weight',
  value: weight,
  placeholder: '0',
  suffixText: 'kg',
  onCleared: () => setState(() => weight = null),
  onChanged: (value) => setState(() => weight = value),
)
```

## API

<Api name="CNumberField"/>

<Api name="CNumberFieldStyle"/>
