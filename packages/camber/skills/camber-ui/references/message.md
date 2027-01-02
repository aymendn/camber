# Message

Display user bubbles and full-width assistant replies with optional avatars, headers, attachments and actions.

## Usage

Use `CMessage.user` for a trailing bubble and `CMessage.assistant` for a leading reply inside [CConversation](conversation.md).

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

User bubbles cap their width against the available space so short prompts stay compact. Assistant replies can use the full width for [CMarkdown](markdown.md), [CToolCall](tool-call.md) and [CArtifact](artifact.md).

## Identify the author

Screen readers announce `'You'` for `CMessage.user` and `'Assistant'` for `CMessage.assistant`. Change `semanticLabel` to localize it, or pass `null` when `header` already names the author.

## API

### CMessage

A turn in a chat. The app supplies the content and handles every action.  Use `CMessage.user` for a compact trailing bubble and `CMessage.assistant` for a leading reply with room for rich content.

#### CMessage.user

Creates a user message.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The message body, such as text, a rich response or `CStreamingIndicator`. |
| `avatar`<br>`Widget?` | `null` | A small picture beside the message, on the author's side. |
| `header`<br>`Widget?` | `null` | Optional name, time or other details above the message. |
| `attachments`<br>`Widget?` | `null` | Files or previews above the body, outside the bubble. |
| `actions`<br>`Widget?` | `null` | Controls below the body, usually `CMessageActions`. They fade in when they are added later, such as once a reply is complete. |
| `semanticLabel`<br>`String?` | `'You'` | Author announced by screen readers. Use null if `header` identifies them. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CMessage.assistant

Creates an assistant message.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The message body, such as text, a rich response or `CStreamingIndicator`. |
| `avatar`<br>`Widget?` | `null` | A small picture beside the message, on the author's side. |
| `header`<br>`Widget?` | `null` | Optional name, time or other details above the message. |
| `attachments`<br>`Widget?` | `null` | Files or previews above the body, outside the bubble. |
| `actions`<br>`Widget?` | `null` | Controls below the body, usually `CMessageActions`. They fade in when they are added later, such as once a reply is complete. |
| `semanticLabel`<br>`String?` | `'Assistant'` | Author announced by screen readers. Use null if `header` identifies them. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


