---
title: Typography and fonts
group: Theming
order: 2
description: "Use the theme’s type scale to keep text sizes and line heights consistent across screens."
---

## Pick a size

`xs`, `sm`, `base`, `lg`, `xl` and `xxl` use 12, 14, 16, 18, 24 and 34 logical pixels. The styles inherit color. Add `.medium` or `.semibold` for emphasis.

```dart
Text('Billing', style: CTheme.of(context).typography.xl.semibold)
```

## Supply a font

Native iOS and macOS apps use the system font. Other platforms, including the web, use the bundled Inter family.

Declare your family and assets under `flutter.fonts` in the app’s `pubspec.yaml`. Use the same family name in `CTypography`. Include the weights you use, and add fallback families for scripts your primary font lacks.

```dart
themes.theme = themes.theme.map((t) => t.copyWith(
  typography: const CTypography(
    fontFamily: 'Brand Sans',
    fontFamilyFallback: ['Noto Sans'],
  ),
));
```

Test long labels with larger system text before fixing a container’s height.

## API

<Api name="CTypography"/>
