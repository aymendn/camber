---
title: App bar
group: App structure
order: 2
description: "Give a page a title, a way back and a place for common actions."
example: app-bar
demo: 0
---

## Usage

```dart
const CAppBar(title: Text('Messages'))
```

## Add navigation

Use `CScaffold.appBar` for a fixed bar. Leave `leading` unset for automatic back navigation. Localize `semanticLabel` for the back button and put trailing controls in `actions`.

## Collapse a large title

Start a `CustomScrollView` with `CAppBar.sliver(title: const Text('Messages'))`. Follow it with `SliverSafeArea(top: false, sliver: list)` so the list avoids the bottom bar without a second top inset.

## API

<Api name="CAppBar"/>

<Api name="CAppBarStyle"/>
