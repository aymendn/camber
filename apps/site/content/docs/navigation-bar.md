---
title: Navigation bar
group: App structure
order: 3
description: "Switch between two to five top-level sections of an app."
example: navigation-bar
demo: 0
---

## Usage

```dart
CNavigationBar(
  value: section,
  onChanged: (value) => setState(() => section = value),
  destinations: [
    CDestination('Inbox', value: 0, icon: inboxIcon, badge: unread),
    CDestination('Sent', value: 1, icon: sentIcon),
  ],
)
```

Put it into the `bottomBar` of a [scaffold](docs/scaffold/). On wide screens it becomes a rail at the side.

## Floating pill

Set `variant: .floating` to float the bar above the bottom edge with a hairline border and shadow:

```dart
CNavigationBar(
  value: section,
  variant: .floating,
  onChanged: (value) => setState(() => section = value),
  destinations: destinations,
)
```

## Keep selection in sync

Use distinct values and make sure the current one exists. `onChanged` also fires on reselection, so you can scroll the active view back to the top.

## Announce badges

Use `badge: 0` for a dot, a positive count for a number or `null` to hide it. `semanticLabel` replaces both the spoken title and count.

## Show fewer labels

`labelVisibility: .selected` shows only the label of the current section, and `.never` makes the bar lower. Screen readers read all of them either way.

## API

<Api name="CNavigationBar"/>

<Api name="CNavigationBarVariant"/>

<Api name="CDestination"/>

<Api name="CNavigationBarStyle"/>

<Api name="CLabelVisibility"/>
