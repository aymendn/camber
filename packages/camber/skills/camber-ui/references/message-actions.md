# Message actions

Group compact action controls below a message and wrap them cleanly when horizontal space runs out.

## Usage

Pass `CMessageActions` to [CMessage](message.md)'s `actions` slot for copy, retry or feedback buttons below a reply.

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

Actions wrap onto a second line when space runs out. Use small ghost [CButton](button.md) or `CButton.icon` buttons, and give every icon button a clear `label` for screen readers.

## API

### CMessageActions

A group of message controls that wraps when space runs out.

Creates a group of actions, typically small `CButton.icon` buttons.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | Controls in reading order. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


