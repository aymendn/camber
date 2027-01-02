---
title: Prompt input
group: AI
order: 6
description: "Compose multiline prompts with keyboard submission, stop controls, attachments and toolbar slots."
example: prompt-input
demo: 0
---

## Usage

Place `CPromptInput` below an `Expanded` [CConversation](docs/conversation/). Your app reports the reply state through `status` and cancels in-flight work in `onStop`.

```dart
import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildComposer({
  required CPromptStatus status,
  required String model,
  required bool listening,
  required ValueChanged<String> onSubmitted,
  required VoidCallback onStop,
  required VoidCallback onAttach,
  required ValueChanged<String> onModelChanged,
  required ValueChanged<bool> onVoiceChanged,
}) => CPromptInput(
  status: status,
  onSubmitted: onSubmitted,
  onStop: onStop,
  leading: [
    CButton('Attach', size: .sm, variant: .ghost, onPressed: onAttach),
  ],
  trailing: [
    CModelSelector<String>(
      value: model,
      onChanged: onModelChanged,
      models: const [
        COption('Fast', value: 'fast', description: 'For everyday questions'),
        COption('Smart', value: 'smart', description: 'Thinks for longer'),
      ],
    ),
    CVoiceButton(listening: listening, onChanged: onVoiceChanged),
  ],
);
```

## Handle status and shortcuts

Set `status` to `.submitted` before the first token, `.streaming` while tokens arrive, `.ready` when done, and `.error` when a request fails. While `status.isBusy` is true, people can type the next prompt but cannot send it; the send button becomes a stop button when `onStop` is set (or shows a spinner without it), and Escape calls `onStop`.

On desktop, Enter sends and Shift+Enter adds a newline. On touch devices, Enter adds a newline. Change Enter with `submitOnEnter`. Ctrl+Enter and Cmd+Enter always send.

## Attach files and control sending

Pass [CAttachments](docs/attachments/) to `attachments` for a scrollable strip above the text, and pass `null` when empty so no space is left. Set `canSubmit` to allow attachment-only prompts or block sending while uploads run, and pass a `controller` when you need to restore a failed prompt.

## Style the composer

Customize the composer with `CPromptInputStyle`, per widget or in the [theme](docs/theming/).

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildStyledPrompt(ValueChanged<String> onSubmitted) => CPromptInput(
  onSubmitted: onSubmitted,
  style: const CPromptInputStyle(
    box: .new(radius: .xl),
    send: .new(color: .violet),
  ),
);
```

## API

<Api name="CPromptInput"/>

<Api name="CPromptStatus"/>

<Api name="CPromptInputStyle"/>
