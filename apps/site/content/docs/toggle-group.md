---
title: Toggle group
group: Forms
order: 10
description: "A row of buttons that stay on, in any combination."
example: toggle-group
demo: 0
---

## Usage

```dart
CToggleGroup(
  value: days,
  onChanged: (value) => setState(() => days = value),
  options: const [
    COption('Mon', value: 1),
    COption('Tue', value: 2),
    COption('Wed', value: 3),
  ],
)
```

`value` is a `Set` with everything that is on.

## Show only icons

```dart
CToggleGroup(
  value: filters,
  onChanged: (value) => setState(() => filters = value),
  compact: true,
  options: const [
    COption('Starred', value: 'star', leading: Icon(starIcon)),
    COption('Liked', value: 'heart', leading: Icon(heartIcon)),
  ],
)
```

The labels become tooltips, and screen readers still read them.

## Choose something else

For exactly one choice, use [tabs](docs/tabs/) or a [radio group](docs/radio/).

## Allow at most one

`CToggleGroup.single` has one value or null. Pressing the one that is on turns it off:

```dart
CToggleGroup.single(
  value: align,
  onChanged: (value) => setState(() => align = value),
  variant: .outline,
  options: const [
    COption('Left', value: 'left'),
    COption('Right', value: 'right'),
  ],
)
```

`variant` is `.ghost`, `.soft` or `.outline`, and `axis: .vertical` puts the buttons below each other.

## API

<Api name="CToggleGroup"/>

<Api name="CToggleGroupStyle"/>

<Api name="CToggleGroupVariant"/>
