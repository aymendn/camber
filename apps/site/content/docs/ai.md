---
title: AI chat
group: AI
order: 0
description: "Compose chat transcripts, prompt inputs, streaming Markdown, agent workflows and cited outputs with camber_ai."
example: ai
demo: 0
---

## Combine the widgets

Add `camber_ai` alongside `camber` inside a `CApp` or `CTheme`. Put [CConversation](docs/conversation/) in a bounded height, such as an `Expanded`, above [CPromptInput](docs/prompt-input/).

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

- **Transcript and turns**: [Conversation](docs/conversation/), [Message](docs/message/), [Message actions](docs/message-actions/), [Suggestion](docs/suggestion/) and [Streaming indicator](docs/streaming-indicator/)
- **Composer and input**: [Prompt input](docs/prompt-input/), [Attachment](docs/attachment/), [Attachments](docs/attachments/), [Model selector](docs/model-selector/) and [Voice button](docs/voice-button/)
- **Rich output**: [Markdown](docs/markdown/) and [Code block](docs/code-block/)
- **Agent activity and grounding**: [Tool call](docs/tool-call/), [Reasoning](docs/reasoning/), [Approval](docs/approval/), [Artifact](docs/artifact/), [Sources](docs/sources/) and [Citation](docs/citation/)

## What your app owns

Your app owns the model, streaming, file uploads, voice recording, tool runs and saving state. `camber_ai` owns the widgets: transcript layout, bottom-following scroll, Markdown, disclosures, focus and [theming](docs/theming/). No provider SDK is required.

## API

See each component page for full parameters, enums and style classes.

<Api name="CConversation"/>
