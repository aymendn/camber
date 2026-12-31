---
title: Time field
group: Dates
order: 3
description: "Pick a time of the day, with 12 or 24 hours like the device."
example: time-field
demo: 0
---

## Usage

```dart
CTimeField(
  label: 'Reminder',
  value: reminder,
  minuteStep: 5,
  onChanged: (value) => setState(() => reminder = value),
)
```

It opens wheels in a sheet on phones and in a popover on larger screens. The digits and arrow keys work too.

## Work with times

`CTime` is a time without a date. Put it on a day to get a `DateTime`:

```dart
const opening = CTime(9, 30);
final start = opening.on(DateTime(2027, 1, 31));
```

For a day and a time in one field, use `CDateField(time: true)`.

## Limit choices

```dart
CTimeField(
  label: 'Pickup',
  min: const CTime(9),
  max: const CTime(18),
  minuteStep: 15,
  value: pickup,
  onChanged: (value) => setState(() => pickup = value),
)
```

## Put it in the page

`CTimePicker` shows the wheels without a field:

```dart
CTimePicker(
  value: alarm,
  onChanged: (value) => setState(() => alarm = value),
)
```

## Pick a clock

It follows the device. `use24HourFormat` decides for everyone.

## API

<Api name="CTimeField"/>

<Api name="CTimePicker"/>

<Api name="CTime"/>

<Api name="CTimeFieldStyle"/>

<Api name="CTimePickerStyle"/>
