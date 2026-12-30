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
CRadioGroup<int>(
  value: days,
  onChanged: (v) => setState(() => days = v),
  child: const Column(
    children: [
      CRadio(value: 1, label: Text('Tomorrow')),
      CRadio(value: 2, label: Text('In two days')),
    ],
  ),
)
```

## Connect the group

Match the type parameter of `CRadioGroup` to the values of every `CRadio` inside it. Put the selected value and callback on the group. Use `null` for no initial selection.

## Navigate the options

Tab into the group, then use the arrow keys to move between options. Disable one choice with `enabled: false` or the group with `onChanged: null`.

## API

<Api name="CRadioGroup"/>

<Api name="CRadio"/>

<Api name="CRadioStyle"/>
