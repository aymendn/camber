---
title: Tool call
group: AI
order: 13
description: "Show an agent tool's live status in a collapsible disclosure for inputs, results, errors or approvals."
example: tool-call
demo: 0
---

## Usage

Place `CToolCall` in an assistant [CMessage](docs/message/) to keep tool inputs, results, errors or a [CApproval](docs/approval/) collapsible. Give each call a stable `Key` when items can reorder.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildToolCall({
  required CToolStatus status,
  required String output,
}) => CToolCall(
  'Search workspace',
  key: const ValueKey('search-workspace'),
  status: status,
  child: CCodeBlock(output, language: 'json'),
);
```

## Show status

`CToolCall` wraps a bordered [CAccordion](docs/accordion/) with a spinner while `.running`, a check when `.completed`, a cross when `.failed` and a dot for the other states. Status changes are announced to screen readers.

Pass `statusLabel` to localize the status text, or `initiallyOpen: true` when details should start expanded.

To open the details yourself, such as when the tool needs approval, pass `open` and store what `onChanged` reports.

## API

<Api name="CToolCall"/>

<Api name="CToolStatus"/>

<Api name="CAccordionStyle"/>
