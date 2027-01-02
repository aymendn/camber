# AI chat

Compose chat transcripts, prompt inputs, streaming Markdown, agent workflows and cited outputs with camber_ai.

## Combine the widgets

Add `camber_ai` alongside `camber` inside a `CApp` or `CTheme`. Put [CConversation](conversation.md) in a bounded height, such as an `Expanded`, above [CPromptInput](prompt-input.md).

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildAiChat({
  required String threadId,
  required String reply,
  required CPromptStatus status,
  required ValueChanged<String> onSubmitted,
  required VoidCallback onStop,
}) => Column(
  children: [
    Expanded(
      child: CConversation(
        key: ValueKey(threadId),
        empty: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: .center,
          children: [
            CSuggestion(
              'Summarize this page',
              onPressed: () => onSubmitted('Summarize this page'),
            ),
            CSuggestion(
              'List open questions',
              onPressed: () => onSubmitted('List open questions'),
            ),
          ],
        ),
        children: [
          if (reply.isNotEmpty)
            CMessage.assistant(child: CMarkdown(reply))
          else if (status.isBusy)
            const CMessage.assistant(
              child: CStreamingIndicator(label: 'Thinking'),
            ),
        ],
      ),
    ),
    CPromptInput(status: status, onSubmitted: onSubmitted, onStop: onStop),
  ],
);
```

## Components

- **Transcript and turns**: [Conversation](conversation.md), [Message](message.md), [Message actions](message-actions.md), [Suggestion](suggestion.md) and [Streaming indicator](streaming-indicator.md)
- **Composer and input**: [Prompt input](prompt-input.md), [Attachment](attachment.md), [Attachments](attachments.md), [Model selector](model-selector.md) and [Voice button](voice-button.md)
- **Rich output**: [Markdown](markdown.md) and [Code block](code-block.md)
- **Agent activity and grounding**: [Tool call](tool-call.md), [Reasoning](reasoning.md), [Approval](approval.md), [Artifact](artifact.md), [Sources](sources.md) and [Citation](citation.md)

## What your app owns

Your app owns the model, streaming, file uploads, voice recording, tool runs and saving state. `camber_ai` owns the widgets: transcript layout, bottom-following scroll, Markdown, disclosures, focus and [theming](theming.md). No provider SDK is required.

## API

See each component page for full parameters, enums and style classes.

### CConversation

A scrollable transcript that follows the latest message as it grows.  Give it a bounded height, for example with `Expanded` above a composer. Scrolling away pauses following until the reader returns to the bottom or presses the jump button. Use a different key when switching threads.  Messages added at the end spring in. Everything that was there from the start is just there. Give the messages keys to load older ones above them.

Creates a conversation from messages in reading order.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | App-owned messages, oldest first. All children are laid out together. |
| `empty`<br>`Widget?` | `null` | Shown in the center when there are no messages. |
| `padding`<br>`EdgeInsetsGeometry` | `const EdgeInsets.all(16)` | Space around the transcript. |
| `spacing`<br>`double` | `24` | Vertical space between messages. |
| `maxWidth`<br>`double` | `768` | Maximum line width of the transcript, excluding `padding`. |
| `jumpLabel`<br>`String` | `'Jump to latest'` | Accessible name of the button that resumes following. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


