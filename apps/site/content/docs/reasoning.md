---
title: Reasoning
group: AI
order: 14
description: "Present a collapsible summary of an assistant's intermediate reasoning steps."
example: reasoning
demo: 0
---

## Usage

Place `CReasoning` above the main reply inside a [CMessage](docs/message/) to show a collapsible summary written by your app.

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

<Api name="CReasoning"/>

<Api name="CAccordionStyle"/>
