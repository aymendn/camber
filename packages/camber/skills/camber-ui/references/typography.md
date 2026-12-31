# Typography and fonts

Use the theme’s type scale to keep text sizes and line heights consistent across screens.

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

### CTypography

Changes the text sizes of a theme. Everything you leave out stays the same.

Creates a partial scale.

| Parameter | Default | Description |
| --- | --- | --- |
| `xs`<br>`TextStyle?` | `null` | Captions and small chips. |
| `sm`<br>`TextStyle?` | `null` | Descriptions. |
| `base`<br>`TextStyle?` | `null` | Body text and labels. |
| `lg`<br>`TextStyle?` | `null` | Card and dialog titles. |
| `xl`<br>`TextStyle?` | `null` | Section titles. |
| `xxl`<br>`TextStyle?` | `null` | Page titles. |


