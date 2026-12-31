---
title: Radio
group: Forms
order: 6
description: "Show a short list of mutually exclusive choices side by side or in a column."
example: radio
demo: 0
---

## Usage

```dart
CRadioGroup(
  label: 'Delivery',
  value: days,
  onChanged: (value) => setState(() => days = value),
  options: const [
    COption('Tomorrow', value: 1, description: '€5'),
    COption('In two days', value: 2, description: 'Free'),
  ],
)
```

Use `null` as the value for no initial selection.

## Use your own layout

`CRadioGroup.custom` takes any child. Put a `CRadio` for every value somewhere below it:

```dart
CRadioGroup.custom(
  value: days,
  onChanged: (value) => setState(() => days = value),
  child: const Row(
    spacing: 16,
    children: [
      CRadio(value: 1, label: 'Tomorrow'),
      CRadio(value: 2, label: 'In two days'),
    ],
  ),
)
```

`CRadio.custom` is a whole card that can be picked.

## Navigate the options

Tab into the group, then use the arrow keys to move between options. Disable one choice with `enabled: false` or the group with `onChanged: null`.

## Next to each other

`axis: .horizontal` puts short options on one line, and wraps them when there is no more room.

## API

<Api name="CRadioGroup"/>

<Api name="COption"/>

<Api name="CRadio"/>

<Api name="CRadioGroupStyle"/>
