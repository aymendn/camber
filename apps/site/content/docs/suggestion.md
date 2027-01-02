---
title: Suggestion
group: AI
order: 4
description: "Offer tappable starter prompts or follow-up questions in a pill-shaped button."
example: suggestion
demo: 0
---

## Usage

Put several `CSuggestion` buttons in a `Wrap`—inside [CConversation](docs/conversation/)'s `empty` slot or below a reply—to fill the composer or send a prompt.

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

<Api name="CSuggestion"/>
