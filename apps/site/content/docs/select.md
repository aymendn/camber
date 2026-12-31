---
title: Select
group: Forms
order: 3
description: "Choose one value or several from a list without keeping every option on screen."
example: select
demo: 0
---

## Usage

```dart
CSelect(
  label: 'Delivery',
  placeholder: 'Choose a method',
  value: shipping,
  options: const [
    COption('Standard', value: 'std', description: 'Four days'),
    COption('Express', value: 'exp', description: 'Tomorrow'),
  ],
  onChanged: (value) => setState(() => shipping = value),
)
```

It opens a sheet below 600 logical pixels and a menu on wider screens. Set `presentation` to `.menu` or `.sheet` to keep one of them.

## Pick more than one

```dart
CSelect.multiple(
  label: 'Toppings',
  value: toppings,
  max: 3,
  options: const [
    COption('Olives', value: 'olives'),
    COption('Basil', value: 'basil'),
  ],
  onChanged: (value) => setState(() => toppings = value),
)
```

## Find an option

`searchable: true` adds a search field that filters by label. To search on a server, set `onSearch`:

```dart
CSelect(
  label: 'City',
  value: city,
  options: const [],
  onSearch: (text) async => [
    for (final city in await api.cities(text)) COption(city, value: city),
  ],
  onChanged: (value) => setState(() => city = value),
)
```

## Handle loading and errors

If `onSearch` throws, the options panel shows `CLabels.loadFailed` with a retry button instead of an empty result.

When options are loaded outside the select, pass `loading`, `optionsError` and `onRetry`:

```dart
CSelect(
  label: 'Country',
  value: country,
  options: countries,
  loading: fetching,
  optionsError: loadError,
  onRetry: reloadCountries,
  onChanged: (value) => setState(() => country = value),
)
```

## Let people clear it

With `onCleared`, there is a button to empty the field. `footer` puts something below the options, such as a button to add one.

## Build your own options

`optionBuilder` draws an option in the list, and `selectedBuilder` what the field shows. `searchFilter` decides what fits a search, and `searchDebounce` how long to wait before `onSearch`. With many choices, `maxVisibleTags` shows the first ones and counts the rest.

## API

<Api name="CSelect"/>

<Api name="COption"/>

<Api name="CPresentation"/>

<Api name="CSelectStyle"/>
