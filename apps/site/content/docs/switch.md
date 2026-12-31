---
title: Switch
group: Forms
order: 4
description: "Turn a setting on or off and apply the change immediately."
example: switch
demo: 1
---

## Usage

```dart
CSwitch(
  label: 'Daily reminders',
  value: reminders,
  onChanged: (value) => setState(() => reminders = value),
)
```

## Keep the label stable

Use the setting name in both states. Tapping the label also toggles the switch. With no visible label, supply `semanticLabel` so people hear what the switch controls.

## Handle a pending update

Set `onChanged` to `null` while a change is pending. If saving fails, restore the prior value and explain the failure. For choices that wait for a form submission, use a [checkbox](docs/checkbox/).

## Use another label

`CSwitch.custom` takes any widget as its label. `size` changes how large the switch is.

## API

<Api name="CSwitch"/>

<Api name="CSwitchStyle"/>
