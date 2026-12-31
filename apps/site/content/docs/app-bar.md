---
title: App bar
group: App structure
order: 2
description: "Give a page a title, a way back and a place for common actions."
example: app-bar
demo: 0
---

## Usage

Most pages only need `title` and `actions` on the [scaffold](docs/scaffold/). Pass an app bar for more control:

```dart
CScaffold(
  appBar: CAppBar('Lisbon', cover: photo, actions: [share]),
  children: details,
)
```

## Size the title

The first page of a flow starts with a large title that folds into the bar. Pages after it have a compact one. Set `size` to `.large` or `.compact` to decide yourself.

## Add more to the bar

- `bottom` stays below the title while scrolling, for a search field or tabs.
- `cover` fills the open bar and fades out while scrolling. The title and buttons turn white on top of it.
- `CAppBar.custom` takes any widget as the title, such as a logo.

A back button appears when there is a page to go back to. Localize it with `semanticLabel`, or replace it with `leading`.

## Use your own scroll view

Start a `CustomScrollView` with `CAppBar.sliver('Messages')`. Follow it with `SliverSafeArea(top: false, sliver: list)`.

## Say more about the page

`description` adds a short line below the title, such as "Online". `onBack` replaces what the back button does, and shows it even on the first page. `actionsSpacing` puts space between the actions.

A bar also works without a scaffold. It is then as tall as it needs to be, with its `bottom` below it.

## API

<Api name="CAppBar"/>

<Api name="CAppBarStyle"/>

<Api name="CTitleSize"/>
