---
title: Pull to refresh
group: Gestures
order: 1
description: "Reload a vertical scroll view by pulling down at the top."
example: refresh
demo: 0
---

## Usage

```dart
CRefresh(
  controller: refresh,
  onRefresh: loadMail,
  child: ListView(children: messages),
)
```

## Finish the refresh

Return a `Future<void>` that completes after loading and updating the content. The scroll view can hold less than a screen of rows.

## Provide a keyboard action

Keep a `CRefreshController` in state and wire a button to `refresh.refresh`. Calls during a refresh join the same operation. Localize `semanticLabel`.

## API

<Api name="CRefresh"/>

<Api name="CRefreshStyle"/>
