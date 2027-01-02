# Streaming indicator

Show animated dots with a live-region announcement while an assistant prepares or streams a reply.

## Usage

Show `CStreamingIndicator` inside a [CMessage](message.md) before the first token arrives, or below partial text while a reply is still coming in.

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

### CStreamingIndicator

Three moving dots while an assistant prepares or streams a reply.

Creates an indicator with an optional visible status.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String?` | `null` | Optional text beside the dots. |
| `semanticLabel`<br>`String?` | `null` | Accessible status. Defaults to `label` or “Generating response”. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


