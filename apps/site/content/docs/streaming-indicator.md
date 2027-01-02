---
title: Streaming indicator
group: AI
order: 5
description: "Show animated dots with a live-region announcement while an assistant prepares or streams a reply."
example: streaming-indicator
demo: 0
---

## Usage

Show `CStreamingIndicator` inside a [CMessage](docs/message/) before the first token arrives, or below partial text while a reply is still coming in.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildStreamingTurn({required String reply}) => CMessage.assistant(
  child: reply.isEmpty
      ? const CStreamingIndicator(label: 'Drafting summary')
      : CMarkdown(reply),
);
```

## Announce progress

Pass `label` for short visible text beside the dots. Screen readers announce `semanticLabel` in a live region, falling back to `label` or `'Generating response'`.

## API

<Api name="CStreamingIndicator"/>
