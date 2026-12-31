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
  onChanged: (value) => setState(() => day = value),
  isUnavailable: (day) => day.weekday == DateTime.sunday,
)
```

## Select a range

A `CDateRange` is a record with a `start` and an `end`. The user can choose either end first. A range cannot cross an unavailable day.

```dart
CCalendar.range(
  value: stay,
  firstDate: DateTime.now(),
  onChanged: (value) => setState(() => stay = value),
)
```

## Translate it

Calendars and date fields take their words from the `CLabels` in the [theme](docs/theming/). `firstWeekday` changes the order of the days.

```dart
const CThemeData(
  extensions: [CLabels(firstWeekday: DateTime.monday, today: 'Heute')],
)
```

## Navigate by keyboard

Move with the arrow keys and select with Enter or Space. Page Up and Page Down change months. Hold Shift to change years. Alt+Up opens the month or year chooser.

## Draw your own days

`dayBuilder` gets each day and its number, for example to put a price below it. `displayedMonth` and `onMonthChanged` control which month is shown.

## API

<Api name="CCalendar"/>

<Api name="CLabels"/>

<Api name="CCalendarStyle"/>
