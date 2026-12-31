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
      'Profile',
      description: 'Name, photo and email',
      leading: personIcon,
      onPressed: openProfile,
    ),
    CListItem('Sign out', color: .danger, onPressed: signOut),
  ],
)
```

Rows that open something get an arrow at the end. Turn it off with `chevron: false`.

## Put controls in a row

Use `trailing` for a value or a switch. If only the switch is interactive, leave out `onPressed`.

## Build your own row

`CListItem.custom` takes any widget as its content and keeps the spacing and press effect. `children` accepts all widgets, so a [swipe action](docs/swipe-actions/) can wrap a row.

## Long lists

A list builds all of its rows, which is right for settings. Use [`CScaffold.list`](docs/scaffold/) for hundreds of them.

## API

<Api name="CList"/>

<Api name="CListItem"/>

<Api name="CListStyle"/>
