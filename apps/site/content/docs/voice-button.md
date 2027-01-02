---
title: Voice button
group: AI
order: 10
description: "Toggle voice input with a sound-reactive pulse ring around a microphone button."
example: voice-button
demo: 0
---

## Usage

Place `CVoiceButton` in [CPromptInput](docs/prompt-input/)'s `trailing` slot or beside any composer. Your app handles microphone permissions, recording, audio level and speech-to-text.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildVoiceButton({
  required bool listening,
  required double level,
  required ValueChanged<bool>? onChanged,
}) => CVoiceButton(
  listening: listening,
  level: level,
  onChanged: onChanged,
);
```

## Reflect audio level

While `listening` is `true`, the button switches to a filled button with sound bars and rings that follow `level` (`0` to `1`). When reduced motion is on, they stay still instead of pulsing.

## Disable and label

Pass `onChanged: null` when voice input is unavailable. Set `label` to localize the screen-reader name; its toggled state is announced automatically.

## API

<Api name="CVoiceButton"/>

<Api name="CSize"/>

<Api name="CButtonStyle"/>
