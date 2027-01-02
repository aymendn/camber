# Attachments

Arrange multiple attachments in wrapping tiles or a full-width vertical list.

## Usage

Group [CAttachment](attachment.md) items in `CAttachments` for [CPromptInput](prompt-input.md) or [CMessage](message.md).

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildAttachmentGroup({
  required List<({String id, String name, String size})> files,
  required ValueChanged<String> onRemove,
  CAttachmentLayout layout = CAttachmentLayout.wrap,
}) => CAttachments(
  layout: layout,
  children: [
    for (final file in files)
      CAttachment(
        file.name,
        key: ValueKey(file.id),
        description: file.size,
        onRemove: () => onRemove(file.id),
      ),
  ],
);
```

## Animate changes

Give each item a local key (such as `ValueKey`) so removed attachments fade out while the rest slide into place; reduced motion is honored.

## Choose the layout

`.wrap` (the default) lays out uniform tiles that wrap onto new rows. `.list` stacks full-width rows.

`CAttachments` grows to fit its children; inside `CPromptInput.attachments`, the composer caps its height and scrolls overflow.

## API

### CAttachments

Several `CAttachment`s, as tiles or as a list.

Creates a group of attachments.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | The attachments, usually each a `CAttachment`. |
| `layout`<br>`CAttachmentLayout` | `CAttachmentLayout.wrap` | How they are placed. |
| `spacing`<br>`double` | `CSpacing.sm` | The space between them. |
| `itemWidth`<br>`double` | `220` | The width of each one in `CAttachmentLayout.wrap`. Less if there is no room for it. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAttachmentLayout

How `CAttachments` places its children.

| Value | Meaning |
| --- | --- |
| `wrap` | Tiles of the same width, next to each other while there is room. |
| `list` | Rows as wide as possible, below each other. |

