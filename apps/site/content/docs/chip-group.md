---
title: Chip group
group: Forms
order: 13
description: "Choose one or several options with chips, wrapped or on a scrolling row."
example: chip-group
demo: 0
---

## Single choice

```dart
CChipGroup(
  label: 'Category',
  value: category,
  onChanged: (value) => setState(() => category = value),
  options: const [
    COption('All', value: 'all'),
    COption('Design', value: 'design'),
    COption('Code', value: 'code'),
  ],
)
```

Pass `onCleared` to let tapping the active chip clear the selection.

## Multiple choices

```dart
CChipGroup.multiple(
  label: 'Topics',
  value: topics,
  max: 3,
  validator: CValidators.required('Pick at least one'),
  onChanged: (next) => setState(() => topics = next),
  options: options,
)
```

When `max` is reached, unselected chips dim and stop responding while chosen ones can still be deselected. Both constructors validate inside a [CForm](docs/form/).

## Layout and async states

Use `layout: .scroll` for a single horizontal filter bar with automatic edge fades via [CScrollShadow](docs/scaffold/). Set `loading: true` to show a [CSkeletonGroup](docs/skeleton/) placeholder, or pass `optionsError` and `onRetry` for an inline retry action.

## API

<Api name="CChipGroup"/>

<Api name="CChipGroupLayout"/>

<Api name="CChipGroupStyle"/>
