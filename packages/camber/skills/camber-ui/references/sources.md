# Sources

Group citations or custom source rows inside a collapsible disclosure that hides when empty.

## Usage

Place `CSources` below a reply inside [CMessage](message.md) with [CCitation](citation.md) chips or custom rows.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildSources({required VoidCallback onOpenReport}) => CSources(
  initiallyOpen: true,
  children: [
    CCitation(
      '1',
      semanticLabel: 'Cache rollout report',
      onPressed: onOpenReport,
    ),
    const CCitation('Regional SLOs'),
  ],
);
```

## Collapse and hide when empty

When `children` is empty, `CSources` takes no space, so you can always include it in a message layout. Otherwise it shows a collapsible [CAccordion](accordion.md) headed `'Sources (N)'` by default with children in a `Wrap`. Pass `open` and `onChanged` to control it yourself.

## API

### CSources

A collapsible group of references. Empty groups take no space.

Creates a group from citations or custom source widgets.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | References, in reading order. Map app data to `CCitation` or custom rows. |
| `label`<br>`String?` | `null` | Localized header. Defaults to "Sources" with a count. |
| `initiallyOpen`<br>`bool` | `false` | Whether the references start expanded. |
| `open`<br>`bool?` | `null` | Whether the references are shown. With it, store what `onChanged` reports. |
| `onChanged`<br>`ValueChanged<bool>?` | `null` | Called when the header is pressed to open or close it. |
| `style`<br>`CAccordionStyle?` | `null` | Overrides for the disclosure. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAccordionStyle

The look of a `CAccordion`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `group`<br>`CPartStyle?` | `null` | The box around all items. |
| `header`<br>`CPartStyle?` | `null` | The title of each item. |
| `content`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. It lines up with the title by default. |
| `separator`<br>`CColor?` | `null` | The lines between items. Use `CColor.transparent` to remove them. |
| `text`<br>`TextStyle?` | `null` | The font of plain text in the content. |
| `variants`<br>`Map<CAccordionVariant, CAccordionStyle>?` | `null` | More changes for one variant. |


