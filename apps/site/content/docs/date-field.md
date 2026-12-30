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
  onChanged: (v) => setState(() => departure = v),
)
```

## Limit choices

Use `firstDate` and `lastDate` for bounds and `isUnavailable` for exceptions. Explain a failed validation with `error`.

## Pick a pair

Use `CDateField.range` with a nullable `CDateRange`. The picker stays open until both endpoints are chosen. The field and [calendar](docs/calendar/) share `CDateLabels`. Change `calendarStyle` separately from the field’s `style`.

## API

<Api name="CDateField"/>

<Api name="CCalendarStyle"/>

<Api name="CTextFieldStyle"/>
