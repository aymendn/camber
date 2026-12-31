---
title: Date field
group: Dates
order: 2
description: "Choose dates from a field that opens a calendar in a sheet or popover."
example: date-field
demo: 0
---

## Usage

```dart
CDateField(
  label: 'Departure',
  value: departure,
  firstDate: DateTime.now(),
  onChanged: (value) => setState(() => departure = value),
)
```

It opens a calendar in a sheet on phones and in a popover on larger screens.

## Limit choices

Use `firstDate` and `lastDate` for bounds and `isUnavailable` for exceptions. With `onCleared`, there is a button to empty the field.

## Pick a pair

`CDateField.range` takes a `CDateRange`. The picker stays open until both days are chosen.

```dart
CDateField.range(
  label: 'Vacation',
  value: vacation,
  onChanged: (value) => setState(() => vacation = value),
)
```

## Add a time

```dart
CDateField(
  label: 'Starts',
  time: true,
  value: start,
  onChanged: (value) => setState(() => start = value),
)
```

For a time alone, use a [time field](docs/time-field/).

## API

<Api name="CDateField"/>

<Api name="CDateFieldStyle"/>
