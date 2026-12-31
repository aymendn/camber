---
title: Slider
group: Forms
order: 7
description: "Adjust a numeric setting over a range, such as volume or brightness."
example: slider
demo: 0
---

## Usage

```dart
CSlider(
  label: 'Volume',
  value: volume,
  max: 100,
  divisions: 20,
  format: (value) => '${value.round()}%',
  onChanged: (value) => setState(() => volume = value),
)
```

## Choose the step

`divisions` counts intervals. Twenty divisions from 0 to 100 give steps of five. Omit it for continuous dragging. Arrow keys move one division, or one twentieth of a continuous range.

## Pick a range

```dart
CSlider.range(
  label: 'Price',
  value: (low, high),
  max: 500,
  onChanged: (value) => setState(() => (low, high) = value),
)
```

## Announce and save the value

Without a `label`, name the control with `semanticLabel`. Move expensive work such as saving to `onChangeEnd`.

## Show the steps

`ticks: true` marks every division. `error` and `validator` work as in any other field. Home, End, Page Up and Page Down move the slider from the keyboard.

## API

<Api name="CSlider"/>

<Api name="CSliderStyle"/>
