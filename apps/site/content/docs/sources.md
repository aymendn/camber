---
title: Sources
group: AI
order: 17
description: "Group citations or custom source rows inside a collapsible disclosure that hides when empty."
example: sources
demo: 0
---

## Usage

Place `CSources` below a reply inside [CMessage](docs/message/) with [CCitation](docs/citation/) chips or custom rows.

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

When `children` is empty, `CSources` takes no space, so you can always include it in a message layout. Otherwise it shows a collapsible [CAccordion](docs/accordion/) headed `'Sources (N)'` by default with children in a `Wrap`. Pass `open` and `onChanged` to control it yourself.

## API

<Api name="CSources"/>

<Api name="CAccordionStyle"/>
