---
title: Select
group: Forms
order: 3
description: "Choose one value from a list without keeping every option on screen."
example: select
demo: 0
---

## Usage

```dart
CSelect<String>(
  label: 'Delivery',
  value: shipping,
  placeholder: 'Choose a method',
  options: const [
    CSelectOption(value: 'std', label: 'Standard'),
    CSelectOption(value: 'exp', label: 'Express'),
  ],
  onChanged: (v) => setState(() => shipping = v),
)
```

## Choose the presentation

`.adaptive` opens a sheet below 600 logical pixels and a menu on wider screens. Set `presentation` to `.menu` or `.sheet` to keep one layout across widths.

## Find an option

Keep values unique and use labels for display. Pass `null` as the value for an empty selection. For long lists, enable `searchable` and localize `searchPlaceholder` and `emptyLabel`.

Set `enabled: false` on an unavailable option. Pass `onChanged: null` to disable the whole control.

## API

<Api name="CSelect"/>

<Api name="CSelectOption"/>

<Api name="CSelectPresentation"/>

<Api name="CTextFieldStyle"/>

<Api name="CMenuStyle"/>
