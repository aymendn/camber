# Suggestion

Offer tappable starter prompts or follow-up questions in a pill-shaped button.

## Usage

Put several `CSuggestion` buttons in a `Wrap`—inside [CConversation](conversation.md)'s `empty` slot or below a reply—to fill the composer or send a prompt.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildSuggestions({required ValueChanged<String> onSelect}) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    CSuggestion(
      'Summarize this thread',
      onPressed: () => onSelect('Summarize this thread'),
    ),
    CSuggestion(
      'Explain the error',
      onPressed: () => onSelect('Explain the error'),
    ),
    const CSuggestion('Unavailable prompt', onPressed: null),
  ],
);
```

## Wait or disable

Return a `Future` from `onPressed` to show a spinner while it runs. Pass `onPressed: null` to disable a suggestion while another reply is on the way.

## API

### CSuggestion

A suggested prompt or follow-up. Place several in a `Wrap`.

Creates a suggestion. A null `onPressed` disables it.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | What the reader can ask. |
| `onPressed`<br>`FutureOr<void> Function()?` | **Required** | Lets the app fill the composer or send the prompt. May be async. |
| `leading`<br>`Widget?` | `null` | Optional icon before the prompt. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


