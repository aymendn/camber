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

## API

<Api name="CCheckbox"/>

<Api name="CCheckboxStyle"/>
