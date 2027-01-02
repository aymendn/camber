# Markdown

Render streaming Markdown replies with safe text-only HTML, selectable blocks, tables and keyboard-accessible links.

## Usage

Place `CMarkdown` in a bounded width, such as [CMessage](message.md)'s `CMessage.assistant`. While a reply streams, rebuild it with all text received so far so newly added text fades in while earlier text stays still; reduced motion disables the fade.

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

Code blocks render with [CCodeBlock](code-block.md) by default; pass `codeBuilder` to replace them, such as for syntax highlighting.

Text is selectable across blocks by default and joins an enclosing `SelectableRegion`. When `onLinkTap` is set, Tab moves focus between links and Enter opens the focused link.

## API

### CMarkdown

Shows a model's Markdown reply, including one that is still arriving.

Shows `data`.

| Parameter | Default | Description |
| --- | --- | --- |
| `data`<br>`String` | **Required** | All the Markdown received so far. |
| `onLinkTap`<br>`ValueChanged<String>?` | `null` | Called with the destination of a pressed link. Without it, links can't be pressed or focused.  With a keyboard, Tab moves between links and Enter opens one.  The destination comes from the model and is not checked. Allow only the schemes you expect, such as `https`, before you open it. |
| `codeBuilder`<br>`CCodeBuilder?` | `null` | Replaces `CCodeBlock`, for example to highlight syntax. |
| `selectable`<br>`bool` | `true` | Whether text can be selected. |
| `style`<br>`CMarkdownStyle?` | `null` | Changes the look of this text only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CMarkdownStyle

The look of a `CMarkdown`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `text`<br>`TextStyle?` | `null` | The body font. Its color also applies to headings and lists. |
| `link`<br>`TextStyle?` | `null` | Links. The accent by default, or the color of the surrounding text when that is not the theme's own, such as in a colored message bubble. |
| `spacing`<br>`double?` | `null` | The space between blocks. |


