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
  value: volume,
  min: 0,
  max: 100,
  divisions: 20,
  semanticLabel: 'Volume',
  format: (v) => '${v.round()} percent',
  onChanged: (v) => setState(() => volume = v),
)
```

## Choose the step

`divisions` counts intervals. Twenty divisions from 0 to 100 give steps of five. Omit it for continuous dragging. Arrow keys move one division, or one twentieth of a continuous range.

## Announce and save the value

Name the control with `semanticLabel` and include units in `format`. Update the displayed value in `onChanged` and move expensive work such as saving to `onChangeEnd`.

## API

<Api name="CSlider"/>

<Api name="CSliderStyle"/>
