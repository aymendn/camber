---
title: Attachment
group: AI
order: 7
description: "Display a file or image attachment with upload progress, error retry and remove actions."
example: attachment
demo: 0
---

## Usage

Put `CAttachment` inside [CAttachments](docs/attachments/) for a [CPromptInput](docs/prompt-input/) or [CMessage](docs/message/). Your app handles picking, uploading and removing files.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildAttachments({
  required double progress,
  required VoidCallback onPreview,
  required VoidCallback onRemove,
  required VoidCallback onRetry,
}) => Column(
  mainAxisSize: .min,
  crossAxisAlignment: .start,
  spacing: 8,
  children: [
    CAttachment(
      'report.pdf',
      description: '2.4 MB',
      onPressed: onPreview,
      onRemove: onRemove,
    ),
    CAttachment(
      'demo.mp4',
      status: .uploading,
      progress: progress,
      onRemove: onRemove,
    ),
    CAttachment(
      'notes.txt',
      status: .error,
      error: 'File exceeds 10 MB',
      onRetry: onRetry,
      onRemove: onRemove,
    ),
  ],
);
```

## Show previews and states

Pass `image` for a thumbnail, or `leading` to replace the default file icon when there is no image.

Set `status` to `.uploading` with an optional `progress` from `0` to `1` (`null` shows an indeterminate ring). Set `status` to `.error` to show `error` in place of `description` in a live region, and pass `onRetry` for a retry button.

Pass `onPressed` to open a preview, and `onRemove` to show a remove button.

## Style attachments

Customize the look with `CAttachmentStyle`, per widget or in the [theme](docs/theming/).

## API

<Api name="CAttachment"/>

<Api name="CAttachmentStatus"/>

<Api name="CAttachmentStyle"/>
