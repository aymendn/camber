# Code block

Display monospace code with a language header, horizontal scrolling and a one-tap copy button.

## Usage

Use `CCodeBlock` in a [CMessage](message.md) or [CArtifact](artifact.md) `source` tab, or let [CMarkdown](markdown.md) render fenced and indented code with it automatically.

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

### CCodeBlock

Code with the name of its language and a button that copies it.

Shows `code`.

| Parameter | Default | Description |
| --- | --- | --- |
| `code`<br>`String` | **Required** | The code, copied exactly as given. |
| `language`<br>`String?` | `null` | Shown in the header, such as `dart`. |
| `copyLabel`<br>`String` | `'Copy code'` | Read by screen readers for the copy button. |
| `copiedLabel`<br>`String` | `'Copied'` | Read by screen readers after copying. |
| `copyFailedLabel`<br>`String` | `"Couldn't copy"` | Read by screen readers if the clipboard is not available. |
| `onCopied`<br>`VoidCallback?` | `null` | Called after the code is on the clipboard. |
| `selectable`<br>`bool` | `true` | Whether the code can be selected. |
| `style`<br>`CCodeBlockStyle?` | `null` | Changes the look of this block only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CCodeBlockStyle

The look of a `CCodeBlock`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `container`<br>`CPartStyle?` | `null` | The box around everything. |
| `header`<br>`TextStyle?` | `null` | The name of the language. |
| `code`<br>`TextStyle?` | `null` | The code. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the code. |


