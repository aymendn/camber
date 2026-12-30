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
CNavigationBar<int>(
  value: section,
  onChanged: (v) => setState(() => section = v),
  destinations: [
    CNavigationDestination(
      value: 0, icon: inboxIcon, label: 'Inbox',
    ),
    CNavigationDestination(
      value: 1, icon: sentIcon, label: 'Sent',
    ),
  ],
)
```

## Keep selection in sync

Use distinct values and make sure the current one exists. `onChanged` also fires on reselection, so you can scroll the active view back to the top.

## Announce badges

Use `badge: 0` for a dot, a positive count for a number or `null` to hide it. `semanticLabel` replaces both the spoken title and count.

## API

<Api name="CNavigationBar"/>

<Api name="CNavigationDestination"/>

<Api name="CNavigationBarStyle"/>
