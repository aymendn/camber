---
title: Markdown
group: AI
order: 11
description: "Render streaming Markdown replies with safe text-only HTML, selectable blocks, tables and keyboard-accessible links."
example: markdown
demo: 0
---

## Usage

Place `CMarkdown` in a bounded width, such as [CMessage](docs/message/)'s `CMessage.assistant`. While a reply streams, rebuild it with all text received so far so newly added text fades in while earlier text stays still; reduced motion disables the fade.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildMarkdownReply({
  required String text,
  required ValueChanged<String> onOpenUrl,
}) => CMarkdown(
  text,
  onLinkTap: (href) {
    final uri = Uri.tryParse(href);
    if (uri != null && uri.scheme == 'https') onOpenUrl(href);
  },
);
```

## Supported syntax and safety

Supports headings, paragraphs, line breaks, rules, bold, italic, strikethrough, inline code, nested lists, blockquotes, scrollable tables, links and fenced or indented code. Unfinished code fences render as code blocks while streaming; other unfinished syntax stays as typed until closed.

Raw HTML renders as plain text, images show only their description, and nothing is loaded from the network. Always check link destinations in `onLinkTap` (such as allowing only `https`) before opening them.

## Code blocks, selection and links

Code blocks render with [CCodeBlock](docs/code-block/) by default; pass `codeBuilder` to replace them, such as for syntax highlighting.

Text is selectable across blocks by default and joins an enclosing `SelectableRegion`. When `onLinkTap` is set, Tab moves focus between links and Enter opens the focused link.

## API

<Api name="CMarkdown"/>

<Api name="CMarkdownStyle"/>
