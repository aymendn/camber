---
title: Typography and fonts
group: Theming
order: 2
description: "Use the theme’s type scale to keep text sizes and line heights consistent across screens."
---

## Pick a size

`xs`, `sm`, `base`, `lg`, `xl` and `xxl` use 12, 14, 16, 18, 24 and 34 logical pixels. The styles inherit color. Add `.medium` or `.semibold` for emphasis.

```dart
Text('Billing', style: context.text.xl.semibold)
```

## Use your own font

Declare the font under `flutter.fonts` in the app’s `pubspec.yaml`, and use its name in the theme:

```dart
const CThemeData(
  font: 'Brand Sans',
  headingFont: 'Brand Display',
  codeFont: 'Brand Mono',
)
```

Without a font, iOS and macOS apps use the system font. Other platforms, including the web, use Inter, which comes with the package.

## Change a size

```dart
const CThemeData(
  typography: .new(xl: TextStyle(fontSize: 28, letterSpacing: -.5)),
)
```

Test long labels with larger system text before fixing a container’s height.

## API

<Api name="CTypography"/>
