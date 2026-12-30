---
title: Calendar
group: Dates
order: 1
description: "Pick a single day or an inclusive date range on a month grid."
example: calendar
demo: 0
---

## Usage

```dart
CCalendar(
  value: day,
  onChanged: (v) => setState(() => day = v),
  isUnavailable: (d) => d.weekday == DateTime.sunday,
)
```

## Select a range

Store a nullable `CDateRange`, a record with `start` and `end` dates. The user can choose either end first. The callback receives a complete range. A selection cannot cross an unavailable day. Choosing beyond one starts a new range.

```dart
CCalendar.range(
  value: stay,
  firstDate: DateTime.now(),
  onChanged: (v) => setState(() => stay = v),
)
```

## Localize the grid

Install `CDateLabels` as a theme extension for both calendars and date fields. Supply twelve month names, full and short weekday names starting with Monday, navigation labels and a number formatter. `firstWeekday` changes the display order.

```dart
CTheme.override(
  (t) => t.withExtension(
    const CDateLabels(firstWeekday: DateTime.monday),
  ),
  child: calendar,
)
```

## Navigate by keyboard

Move with the arrow keys and select with Enter or Space. Page Up and Page Down change months. Hold Shift to change years. Alt+Up opens the month or year chooser.

## API

<Api name="CCalendar"/>

<Api name="CDateLabels"/>

<Api name="CCalendarStyle"/>
