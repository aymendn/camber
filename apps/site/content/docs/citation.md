---
title: Citation
group: AI
order: 18
description: "Render a compact reference chip for inline citations or inside a sources group."
example: citation
demo: 0
---

## Usage

Use `CCitation` inline inside a `WidgetSpan` or grouped in [CSources](docs/sources/). Your app decides how to open or preview the reference.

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

`CCitation` wraps a small [CChip](docs/chip/). Pass `onPressed` to make it interactive, or omit it for a static label. Set `semanticLabel` on short numbered references so screen readers announce the source title.

## API

<Api name="CCitation"/>

<Api name="CChipStyle"/>
