---
title: Message actions
group: AI
order: 3
description: "Group compact action controls below a message and wrap them cleanly when horizontal space runs out."
example: message-actions
demo: 0
---

## Usage

Pass `CMessageActions` to [CMessage](docs/message/)'s `actions` slot for copy, retry or feedback buttons below a reply.

```dart
import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildMessageActions({
  required VoidCallback onCopy,
  required VoidCallback onRetry,
}) => CMessage.assistant(
  actions: CMessageActions(
    children: [
      CButton('Copy', size: .sm, variant: .ghost, onPressed: onCopy),
      CButton('Retry', size: .sm, variant: .ghost, onPressed: onRetry),
    ],
  ),
  child: const Text('Draft ready for review.'),
);
```

## Choose the controls

Actions wrap onto a second line when space runs out. Use small ghost [CButton](docs/button/) or `CButton.icon` buttons, and give every icon button a clear `label` for screen readers.

## API

<Api name="CMessageActions"/>
