---
title: Breadcrumb
group: Navigation
order: 3
description: "Show where a page is, and the way back up."
example: breadcrumb
demo: 0
---

## Usage

```dart
CBreadcrumb(
  items: [
    CCrumb('Projects', onPressed: openProjects),
    CCrumb('Camber', onPressed: openProject),
    const CCrumb('Settings'),
  ],
)
```

The last item is the current page, so it needs no `onPressed`.

## Shorten a long path

With more than `maxVisible` items, the ones in the middle move into a menu.

## Icons and separators

```dart
CBreadcrumb(
  separator: const Text('/'),
  items: [
    CCrumb('Home', leading: const Icon(houseIcon), onPressed: goHome),
    const CCrumb('Orders'),
  ],
)
```

## API

<Api name="CBreadcrumb"/>

<Api name="CCrumb"/>

<Api name="CBreadcrumbStyle"/>
