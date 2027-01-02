# Artifact

Display a structured preview alongside an optional source tab in a bordered card.

## Usage

Wrap an app-built `preview` and an optional `source` widget (such as a [CCodeBlock](code-block.md)) in `CArtifact`. Give each artifact a stable `Key` so its selected tab survives rebuilds.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildArtifact({
  required Widget chartPreview,
  CArtifactView? view,
  ValueChanged<CArtifactView>? onChanged,
}) => CArtifact(
  'Latency trend',
  key: const ValueKey('latency-trend'),
  preview: chartPreview,
  source: const CCodeBlock(
    'SELECT region, p95_ms FROM requests;',
    language: 'sql',
  ),
  value: view,
  onChanged: onChanged,
);
```

## Switch views

Only the active view stays mounted once the switch has settled, and `CArtifact` never evaluates source text. Omit `source` to hide the tabs and always show `preview`.

Leave `value` as `null` to let `CArtifact` manage the tab (starting on `.preview`), or pass `value` and `onChanged` to control it yourself.

## API

### CArtifact

A result with an optional source tab. Only the selected widget is mounted, apart from the moment when one makes way for the other.  Both views are supplied by the app. Camber never evaluates source text. Use a stable key per artifact to keep its selected tab across rebuilds.

Creates an artifact, initially showing the preview.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | Name of the result. |
| `preview`<br>`Widget` | **Required** | A trusted widget built by the app. |
| `source`<br>`Widget?` | `null` | Source display. Omit it to hide the tabs and always show `preview`. |
| `value`<br>`CArtifactView?` | `null` | Supply this to control the active view from the app. |
| `onChanged`<br>`ValueChanged<CArtifactView>?` | `null` | Reports a tab selection. When `value` is set, rebuild with the new value. |
| `previewLabel`<br>`String` | `'Preview'` | Label for the preview tab. |
| `sourceLabel`<br>`String` | `'Source'` | Label for the source tab. |
| `style`<br>`CCardStyle?` | `null` | Overrides for the artifact card. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CArtifactView

The visible part of a `CArtifact`.

| Value | Meaning |
| --- | --- |
| `preview` | An app-built result. |
| `source` | Its source, as displayed by the app. |


### CCardStyle

The look of a `CCard`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | Text and icons. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `shadow`<br>`CShadow?` | `null` | The elevation. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.lg` by default. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. |
| `title`<br>`TextStyle?` | `null` | The font of the title. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |
| `hovered`<br>`CStateStyle?` | `null` | While a mouse is over it, if it can be pressed. |
| `focused`<br>`CStateStyle?` | `null` | While it has the keyboard focus. |
| `pressed`<br>`CStateStyle?` | `null` | While it is held down. |
| `selected`<br>`CStateStyle?` | `null` | While it is chosen. |
| `disabled`<br>`CStateStyle?` | `null` | While it can't be pressed. |
| `variants`<br>`Map<CCardVariant, CCardStyle>?` | `null` | More changes for one variant. |


