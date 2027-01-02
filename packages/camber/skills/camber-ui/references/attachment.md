# Attachment

Display a file or image attachment with upload progress, error retry and remove actions.

## Usage

Put `CAttachment` inside [CAttachments](attachments.md) for a [CPromptInput](prompt-input.md) or [CMessage](message.md). Your app handles picking, uploading and removing files.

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

Customize the look with `CAttachmentStyle`, per widget or in the [theme](theming.md).

## API

### CAttachment

A file that goes with a message.

Creates an attachment called `name`.

| Parameter | Default | Description |
| --- | --- | --- |
| `name`<br>`String` | **Required** | The name of the file. |
| `description`<br>`String?` | `null` | Shown below the name, such as the size or the kind of file. |
| `image`<br>`ImageProvider?` | `null` | A small picture of the file. |
| `leading`<br>`Widget?` | `null` | Shown in place of the file icon, when there is no `image`. |
| `status`<br>`CAttachmentStatus` | `CAttachmentStatus.ready` | How far the file is. |
| `progress`<br>`double?` | `null` | The fraction that is uploaded, or null while unknown. Only used for `CAttachmentStatus.uploading`. |
| `error`<br>`String?` | `null` | What went wrong, in place of the `description`. Only used for `CAttachmentStatus.error`, where it is `CLabels.loadFailed` by default. |
| `onPressed`<br>`VoidCallback?` | `null` | Called when the file is pressed, usually to open a preview. |
| `onRemove`<br>`VoidCallback?` | `null` | Called by the remove button. Without it, there is no such button. |
| `onRetry`<br>`VoidCallback?` | `null` | Called by the retry button, which is only there for `CAttachmentStatus.error`. |
| `style`<br>`CAttachmentStyle?` | `null` | Changes the look of this attachment only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAttachmentStatus

How far a `CAttachment` is.

| Value | Meaning |
| --- | --- |
| `ready` | The file is there. |
| `uploading` | The file is on its way. See `CAttachment.progress`. |
| `error` | Something went wrong. See `CAttachment.error`. |


### CAttachmentStyle

The look of a `CAttachment`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `box`<br>`CPartStyle?` | `null` | The box around everything. |
| `preview`<br>`CPartStyle?` | `null` | The square with the picture or the icon. |
| `name`<br>`TextStyle?` | `null` | The font of the name. |
| `description`<br>`TextStyle?` | `null` | The font of the line below the name. |
| `gap`<br>`double?` | `null` | The space between the preview and the name. |
| `previewSize`<br>`double?` | `null` | The width and height of the preview. |


