# Reasoning

Present a collapsible summary of an assistant's intermediate reasoning steps.

## Usage

Place `CReasoning` above the main reply inside a [CMessage](message.md) to show a collapsible summary written by your app.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildReasoning() => const CReasoning(
  label: 'Thought for 4 seconds',
  child: Text(
    'Checked repository permissions and recent deploys before drafting the summary.',
  ),
);
```

## Start expanded

`CReasoning` starts collapsed. Set `initiallyOpen: true` to show it immediately, such as while reasoning is still streaming, and update `label` for localized text or elapsed time.

To close it when the answer starts, pass `open` and store what `onChanged` reports.

## API

### CReasoning

A collapsible summary written for the user by the app.

Creates a reasoning summary.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The summary content. |
| `label`<br>`String` | `'Reasoning'` | Header text, for example "Thought for 6 seconds". |
| `leading`<br>`Widget?` | `null` | Optional status icon before the label. |
| `initiallyOpen`<br>`bool` | `false` | Whether the summary starts expanded. |
| `open`<br>`bool?` | `null` | Whether the summary is shown. With it, store what `onChanged` reports. |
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


