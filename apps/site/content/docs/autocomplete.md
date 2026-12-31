---
title: Autocomplete
group: Forms
order: 9
description: "Suggest options while people type, and still accept any text."
example: autocomplete
demo: 0
---

## Usage

```dart
CAutocomplete(
  label: 'City',
  onSearch: (text) async => [
    for (final city in await api.cities(text)) COption(city, value: city),
  ],
  onSelected: (value) => setState(() => city = value),
)
```

`onSearch` can be async. Answers that arrive late are ignored, so the list always fits the text.

## Take any text

`onChanged` reports what was typed, also when it is not one of the suggestions. To choose only from what exists, use a [select](docs/select/) with `searchable`.

## Search later

Suggestions start with the first letter. Raise `minLength` when short texts match too much.

## Control the search

`debounce` is how long it waits after the last key. When nothing fits, it says so, and a failed search can be tried again. `clearable: true` adds a button that empties the field.

## API

<Api name="CAutocomplete"/>

<Api name="CAutocompleteStyle"/>
