---
title: Using go_router
group: Guides
order: 2
description: "Keep your route definitions and give each destination a Camber page transition."
---

## Return a page

Add `go_router` to your app and import `package:go_router/go_router.dart`. Use `pageBuilder` on the route and forward the router’s page key.

```dart
GoRoute(
  path: '/settings',
  pageBuilder: (context, state) => CPage<void>(
    key: state.pageKey,
    child: const Settings(),
  ),
)
```

## Share the theme

Keep `routerConfig` on your existing `MaterialApp.router` or `WidgetsApp.router`. Wrap its builder’s child in `CThemeRoot` so nested navigators share the controller.

```dart
MaterialApp.router(
  routerConfig: router,
  builder: (context, child) =>
      CThemeRoot(controller: themes, child: child!),
)
```

Use `context.push('/settings')` for a page that should pop back to the current screen. Set `transition` on [CPage](docs/page-transitions/) to override the platform default.
