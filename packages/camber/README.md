# Camber

> [!WARNING]
> **Work in progress.** Camber is in early development, so expect breaking changes.

A premium Flutter UI kit with polished, native-feeling components and fluid animations. Built from scratch, without Material or Cupertino.

## Getting started

Put a `CThemeRoot` above the navigator, then use the components anywhere below.

```dart
final themes = CThemeController();

WidgetsApp(
  builder: (context, child) => CThemeRoot(controller: themes, child: child!),
  // ...
);
```

```dart
CButton(
  onPressed: () => CThemeController.of(context).mode = CThemeMode.dark,
  child: const Text('Go dark'),
);
```

## Theming

Change the whole app:

```dart
themes.theme = CThemeFamily.accent(const Color(0xFF7C3AED));
```

Change one part of the screen. Everything else keeps following the app, and so do dialogs opened from there:

```dart
CTheme.override(
  (theme) => theme.withAccent(pink),
  child: const CheckoutCard(),
);
```

Change a component everywhere below, or only some of them:

```dart
CTheme.override(
  (theme) => theme
      .withStyle(const CButtonStyle(radius: 8))
      .withStyle(const CButtonStyle(height: 60), when: CSize.lg),
  child: const CheckoutCard(),
);
```

Change a single one:

```dart
CButton(
  style: const CButtonStyle(radius: 8),
  onPressed: save,
  child: const Text('Save'),
);
```

Styles are partial: whatever you leave out still comes from the theme.

## Font

Text is set in [Inter](https://rsms.me/inter), which comes with the package. iOS and macOS apps use San Francisco instead. To use your own font:

```dart
themes.theme = themes.theme.map(
  (theme) => theme.copyWith(
    typography: const CTypography(fontFamily: 'MyFont'),
  ),
);
```
