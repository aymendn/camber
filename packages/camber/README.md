# Camber

> [!WARNING]
> **Work in progress.** Camber is in early development, so expect breaking changes.

A premium Flutter UI kit with polished, native-feeling components and fluid animations. Built from scratch, without Material or Cupertino.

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
