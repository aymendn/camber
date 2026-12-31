---
title: Checkbox
group: Forms
order: 5
description: "Let people select any number of independent options before submitting a form."
example: checkbox
demo: 0
---

## Usage

```dart
CCheckbox(
  label: 'Include receipts',
  value: receipts,
  onChanged: (value) => setState(() => receipts = value),
)
```

## Show a partial selection

For a “Select all” row, derive `value` from the children. Pass `true` when all are selected, `false` when none are selected and `null` for a mixed group. The callback receives a boolean.

## Require an answer

Inside of a [form](docs/form/), use a validator. Outside of one, set `error`.

```dart
CCheckbox(
  label: 'I agree to the terms',
  value: agreed,
  validator: CValidators.required(),
  onChanged: (value) => setState(() => agreed = value),
)
```

Use `CCheckbox.custom` for a label with links. A null `onChanged` disables the control.

## Ask for several things

A `CCheckboxGroup` has one label, one error and one value for all of its boxes:

```dart
CCheckboxGroup(
  label: 'Notify me about',
  value: topics,
  validator: CValidators.required('Pick at least one'),
  onChanged: (value) => setState(() => topics = value),
  options: const [
    COption('Comments', value: 'comments'),
    COption('Mentions', value: 'mentions'),
  ],
)
```

`controlLast: true` puts the boxes at the end of the line, as in a list of settings.

## API

<Api name="CCheckbox"/>

<Api name="CCheckboxStyle"/>

<Api name="CCheckboxGroup"/>

<Api name="CCheckboxGroupStyle"/>
