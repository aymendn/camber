---
title: Message
group: AI
order: 2
description: "Display user bubbles and full-width assistant replies with optional avatars, headers, attachments and actions."
example: message
demo: 0
---

## Usage

Use `CMessage.user` for a trailing bubble and `CMessage.assistant` for a leading reply inside [CConversation](docs/conversation/).

```dart
import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildExchange({required VoidCallback onRetry}) => Column(
  mainAxisSize: .min,
  crossAxisAlignment: .stretch,
  spacing: 16,
  children: [
    const CMessage.user(
      attachments: CAttachments(
        children: [CAttachment('q4-notes.pdf', description: '1.2 MB')],
      ),
      child: Text('Summarize the Q4 rollout notes.'),
    ),
    CMessage.assistant(
      avatar: const CAvatar('Camber', size: .sm),
      header: const Text('Assistant'),
      semanticLabel: null,
      actions: CMessageActions(
        children: [
          CButton('Retry', size: .sm, variant: .ghost, onPressed: onRetry),
        ],
      ),
      child: const CMarkdown('Three milestones shipped on schedule.'),
    ),
  ],
);
```

## Add slots

Both constructors take `avatar` on the author's side, `header` above the message, `attachments` above the body (outside the user bubble) and `actions` below it.

User bubbles cap their width against the available space so short prompts stay compact. Assistant replies can use the full width for [CMarkdown](docs/markdown/), [CToolCall](docs/tool-call/) and [CArtifact](docs/artifact/).

## Identify the author

Screen readers announce `'You'` for `CMessage.user` and `'Assistant'` for `CMessage.assistant`. Change `semanticLabel` to localize it, or pass `null` when `header` already names the author.

## API

<Api name="CMessage"/>
