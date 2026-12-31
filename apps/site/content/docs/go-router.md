---
title: Using go_router
group: Guides
order: 2
description: "Keep your route definitions and give each destination a Camber page transition."
---

## Set up the app

Add `go_router` to your app and pass your router to `CApp.router`.

```dart
CApp.router(
  routerConfig: router,
  theme: const CThemeData(accent: .violet),
)
```

## Return a page

Use `pageBuilder` on the route and forward the router’s page key.

```dart
GoRoute(
  path: '/settings',
  pageBuilder: (context, state) => CPage<void>(
    key: state.pageKey,
    child: const Settings(),
  ),
)
```

Use `context.push('/settings')` for a page that should pop back to the current screen. Set `transition` on [CPage](docs/page-transitions/) to change how it arrives.
