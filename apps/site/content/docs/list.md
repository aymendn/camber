---
title: List
group: Display
order: 7
description: "Group related rows under one heading with optional leading and trailing controls."
example: list
demo: 0
---

## Usage

```dart
CList(
  header: 'Account',
  children: [
    CListItem(
      title: const Text('Profile'),
      onPressed: openProfile,
    ),
  ],
)
```

## Design a row

Use `description` for supporting text. Pass `onPressed` for a whole-row action. If only a trailing switch is interactive, leave the row callback unset.

## Wrap individual rows

`children` accepts widgets, so a [swipe action](docs/swipe-actions/) can wrap a `CListItem`. Put the group in a scrolling parent if it might exceed the screen.

## API

<Api name="CList"/>

<Api name="CListItem"/>

<Api name="CListStyle"/>

