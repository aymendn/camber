---
title: Artifact
group: AI
order: 16
description: "Display a structured preview alongside an optional source tab in a bordered card."
example: artifact
demo: 0
---

## Usage

Wrap an app-built `preview` and an optional `source` widget (such as a [CCodeBlock](docs/code-block/)) in `CArtifact`. Give each artifact a stable `Key` so its selected tab survives rebuilds.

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

<Api name="CArtifact"/>

<Api name="CArtifactView"/>

<Api name="CCardStyle"/>
