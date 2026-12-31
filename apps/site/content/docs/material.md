---
title: Using Material
group: Guides
order: 3
description: "Use Camber inside an existing Material app while keeping your navigator, screens and Material theme."
---

## Add one widget

Import `package:camber/camber.dart` alongside `package:flutter/material.dart`. Camber widgets work inside a Material `Scaffold` without any setup.

```dart
Scaffold(
  body: Center(
    child: CButton('Save', onPressed: save),
  ),
)
```

## Share the colors

Camber follows the device’s light and dark mode by default. Put a `CThemeRoot` in the builder of your app to pass on your own colors and mode:

```dart
MaterialApp(
  theme: theme,
  builder: (context, child) {
    final material = Theme.of(context);
    return CThemeRoot(
      mode: material.brightness == Brightness.dark ? .dark : .light,
      theme: CThemeData(accent: .from(material.colorScheme.primary)),
      child: child!,
    );
  },
)
```

Material widgets still read `Theme.of(context)`. Use `CTheme.of(context)` for [Camber’s values](docs/theming/).
