---
title: Conversation
group: AI
order: 1
description: "Display a scrollable chat transcript that follows streaming messages and shows a jump button when scrolled away."
example: conversation
demo: 0
---

## Usage

Give `CConversation` a bounded height, such as an `Expanded` above [CPromptInput](docs/prompt-input/), and pass messages oldest first.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildConversation({
  required String threadId,
  required List<Widget> messages,
  required ValueChanged<String> onPrompt,
}) => CConversation(
  key: ValueKey(threadId),
  empty: Wrap(
    spacing: 8,
    runSpacing: 8,
    alignment: .center,
    children: [
      CSuggestion(
        'Summarize Q4 notes',
        onPressed: () => onPrompt('Summarize Q4 notes'),
      ),
      CSuggestion(
        'Draft a release update',
        onPressed: () => onPrompt('Draft a release update'),
      ),
    ],
  ),
  children: messages,
);
```

## Follow the latest message

While the reader stays at the bottom, `CConversation` keeps up with new messages, growing replies and keyboard height changes. Scrolling up pauses following and shows a jump button until they scroll back down or press it.

Give `CConversation` a new `Key` (such as `ValueKey(threadId)`) when switching threads so scroll position resets.

## Show an empty state

Pass `empty` for centered starter content—such as a `Wrap` of [CSuggestion](docs/suggestion/) chips—when `children` is empty.

## API

<Api name="CConversation"/>
