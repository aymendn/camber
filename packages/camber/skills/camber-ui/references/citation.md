# Citation

Render a compact reference chip for inline citations or inside a sources group.

## Usage

Use `CCitation` inline inside a `WidgetSpan` or grouped in [CSources](sources.md). Your app decides how to open or preview the reference.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildCitedParagraph({required VoidCallback onOpenReport}) => Text.rich(
  TextSpan(
    children: [
      const TextSpan(
        text: 'Latency dropped 18% after moving to regional caches ',
      ),
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: CCitation(
          '1',
          semanticLabel: 'Cache rollout report',
          onPressed: onOpenReport,
        ),
      ),
      const TextSpan(text: '.'),
    ],
  ),
);
```

## Interactive or read-only

`CCitation` wraps a small [CChip](chip.md). Pass `onPressed` to make it interactive, or omit it for a static label. Set `semanticLabel` on short numbered references so screen readers announce the source title.

## API

### CCitation

A compact reference for a `WidgetSpan` or a `CSources` group.  The app decides how to open or inspect a citation.

Creates a citation with a short visible label.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | A source name or reference number. |
| `leading`<br>`Widget?` | `null` | Optional small icon or avatar. |
| `semanticLabel`<br>`String?` | `null` | Accessible name, useful for numbered references. |
| `onPressed`<br>`VoidCallback?` | `null` | Called when activated. Omit for a read-only reference. |
| `style`<br>`CChipStyle?` | `null` | Overrides for the citation chip. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CChipStyle

The look of a `CChip`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`CColor?` | `null` | The main color. Everything else about the paint follows from it. |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | Text and icons. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `radius`<br>`CRadius?` | `null` | The corners. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the label. |
| `text`<br>`TextStyle?` | `null` | The font of the label. |
| `hovered`<br>`CStateStyle?` | `null` | While a mouse is over it, if it can be pressed. |
| `pressed`<br>`CStateStyle?` | `null` | While it is held down. |
| `selected`<br>`CStateStyle?` | `null` | While it is chosen. |
| `sizes`<br>`Map<CSize, CChipStyle>?` | `null` | More changes for one size. |
| `variants`<br>`Map<CVariant, CChipStyle>?` | `null` | More changes for one variant. |


