---
title: Attachments
group: AI
order: 8
description: "Arrange multiple attachments in wrapping tiles or a full-width vertical list."
example: attachments
demo: 0
---

## Usage

Group [CAttachment](docs/attachment/) items in `CAttachments` for [CPromptInput](docs/prompt-input/) or [CMessage](docs/message/).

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

<Api name="CAttachments"/>

<Api name="CAttachmentLayout"/>
