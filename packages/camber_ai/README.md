# camber_ai

> [!WARNING]
> **Work in progress.** `camber_ai` is in early development and its widget APIs are being finalized. Check the library source and Dart doc comments for exact constructors and parameters.

AI chat, agent and generative UI widgets for Flutter that inherit the nearest Camber theme, typography, directionality and motion.

## Installation

Requires Flutter 3.47.0 or newer and Dart 3.13 or newer. Add both `camber` and `camber_ai` to your app. Inside this workspace use `camber: ^0.0.1` and `camber_ai: ^0.0.1`. For an external checkout use local path dependencies until publication.

```yaml
dependencies:
  camber: ^0.0.1
  camber_ai: ^0.0.1
```

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget chatView({
  required String reply,
  required CPromptStatus status,
  required ValueChanged<String> send,
  required VoidCallback stop,
}) => Column(
  children: [
    Expanded(
      child: CConversation(
        children: [
          if (reply.isNotEmpty)
            CMessage.assistant(child: CMarkdown(reply))
          else if (status.isBusy)
            const CStreamingIndicator(),
        ],
      ),
    ),
    CPromptInput(status: status, onSubmitted: send, onStop: stop),
  ],
);
```

Place this view inside a bounded `CApp` page. For a complete local demo, see the [gallery](../../apps/gallery/lib/pages/ai.dart). The [component guide](../../apps/site/content/docs/ai.md) covers the public API.

## Integration

- Keep history, network requests and cancellation in your app. Pass all text received so far to `CMarkdown`. Set `status` to `.submitted`, then `.streaming`, then `.ready` or `.error`. Preserve the partial reply on stop.
- `CConversation` follows new content until the reader scrolls away. It lays out every child, so page long histories in your app.
- Supply file metadata and progress to `CAttachment`. Handle picking, retries and cleanup in your app. `CVoiceButton` delegates microphone access and transcription to you.
- Set `CApproval.onChanged` to null while saving a decision. Verify authorization before running any tool. `CArtifact` displays only the widgets you provide.
- Check destinations in `CMarkdown.onLinkTap`. HTML displays as text and remote images as descriptions. Use `CCitation` for keyboard-accessible links.
