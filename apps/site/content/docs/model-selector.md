---
title: Model selector
group: AI
order: 9
description: "Let users pick an AI model from a compact pill button and popover menu."
example: model-selector
demo: 0
---

## Usage

Pass `COption<T>` entries to `CModelSelector` and update your state in `onChanged`. It fits in [CPromptInput](docs/prompt-input/)'s `trailing` slot or a chat header.

```dart
import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildModelSelector({
  required String? model,
  required ValueChanged<String> onChanged,
}) => CModelSelector<String>(
  value: model,
  onChanged: onChanged,
  models: const [
    COption('Fast', value: 'fast', description: 'For everyday questions'),
    COption('Smart', value: 'smart', description: 'Thinks for longer'),
    COption('Deep', value: 'deep', description: 'Multi-step analysis'),
  ],
);
```

## Place the menu

By default the [menu](docs/menu/) opens above the button aligned to the end (`side: .top`, `align: .end`), which fits a bottom composer. Change `side` and `align` when placing it in a top bar.

## Handle empty and disabled states

When `value` is `null` or not in `models`, the button shows `label`. Pass `onChanged: null` to disable the button, or `enabled: false` on individual options. Screen readers announce `label`, the chosen model and whether the menu is open.

## API

<Api name="CModelSelector"/>

<Api name="COption"/>

<Api name="CSide"/>

<Api name="CAlign"/>

<Api name="CButtonStyle"/>

<Api name="CMenuStyle"/>
