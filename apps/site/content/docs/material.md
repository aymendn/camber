---
title: Using Material
group: Guides
order: 3
description: "Use Camber inside an existing Material app while keeping your navigator, screens and Material theme."
---

## Add one widget

Import `package:camber/camber.dart` alongside `package:flutter/material.dart`. Camber widgets work inside a Material `Scaffold` without a second app or navigator.

```dart
Scaffold(
  body: Center(
    child: CButton(
      onPressed: save,
      child: const Text('Save'),
    ),
  ),
)
```

## Match the active theme

Camber follows platform brightness by default. If your app has its own mode switch, use a context below `MaterialApp` to read the active colors and supply them to a section.

```dart
final scheme = Theme.of(context).colorScheme;
return CTheme(
  data: scheme.brightness == Brightness.dark
      ? CThemeData.dark(accent: scheme.primary)
      : CThemeData.light(accent: scheme.primary),
  child: settings,
);
```

Material widgets still read `Theme.of(context)`. Use `CTheme.of(context)` for [Camber tokens](docs/theming/).
