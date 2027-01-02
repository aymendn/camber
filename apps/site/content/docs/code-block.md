---
title: Code block
group: AI
order: 12
description: "Display monospace code with a language header, horizontal scrolling and a one-tap copy button."
example: code-block
demo: 0
---

## Usage

Use `CCodeBlock` in a [CMessage](docs/message/) or [CArtifact](docs/artifact/) `source` tab, or let [CMarkdown](docs/markdown/) render fenced and indented code with it automatically.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildCodeBlock({required VoidCallback onCopied}) => CCodeBlock(
  'flutter pub add camber_ai',
  language: 'bash',
  onCopied: onCopied,
);
```

## Copy and scroll

The copy button writes `code` verbatim to the clipboard, calls `onCopied` on success, and briefly announces `copiedLabel` (or `copyFailedLabel` if clipboard access fails) in a live region.

Code always reads left-to-right in one monospace color and scrolls sideways without wrapping. Give `CCodeBlock` a bounded width.

## API

<Api name="CCodeBlock"/>

<Api name="CCodeBlockStyle"/>
