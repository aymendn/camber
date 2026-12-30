# Camber

A mobile-first Flutter UI kit with crisp curves and spring motion, built without Material or Cupertino.

> **Early development.** Only the theme foundation exists so far. Components come next, starting with the bottom sheet.

```dart
CamberTheme(
  data: const CamberThemeData.dark(),
  child: Builder(
    builder: (context) => ColoredBox(
      color: CamberTheme.of(context).colors.background,
    ),
  ),
);
```
