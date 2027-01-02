# Conversation

Display a scrollable chat transcript that follows streaming messages and shows a jump button when scrolled away.

## Usage

Give `CConversation` a bounded height, such as an `Expanded` above [CPromptInput](prompt-input.md), and pass messages oldest first.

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

Pass `empty` for centered starter content—such as a `Wrap` of [CSuggestion](suggestion.md) chips—when `children` is empty.

## API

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


