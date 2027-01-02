# Prompt input

Compose multiline prompts with keyboard submission, stop controls, attachments and toolbar slots.

## Usage

Place `CPromptInput` below an `Expanded` [CConversation](conversation.md). Your app reports the reply state through `status` and cancels in-flight work in `onStop`.

```dart
import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildComposer({
  required CPromptStatus status,
  required String model,
  required bool listening,
  required ValueChanged<String> onSubmitted,
  required VoidCallback onStop,
  required VoidCallback onAttach,
  required ValueChanged<String> onModelChanged,
  required ValueChanged<bool> onVoiceChanged,
}) => CPromptInput(
  status: status,
  onSubmitted: onSubmitted,
  onStop: onStop,
  leading: [
    CButton('Attach', size: .sm, variant: .ghost, onPressed: onAttach),
  ],
  trailing: [
    CModelSelector<String>(
      value: model,
      onChanged: onModelChanged,
      models: const [
        COption('Fast', value: 'fast', description: 'For everyday questions'),
        COption('Smart', value: 'smart', description: 'Thinks for longer'),
      ],
    ),
    CVoiceButton(listening: listening, onChanged: onVoiceChanged),
  ],
);
```

## Handle status and shortcuts

Set `status` to `.submitted` before the first token, `.streaming` while tokens arrive, `.ready` when done, and `.error` when a request fails. While `status.isBusy` is true, people can type the next prompt but cannot send it; the send button becomes a stop button when `onStop` is set (or shows a spinner without it), and Escape calls `onStop`.

On desktop, Enter sends and Shift+Enter adds a newline. On touch devices, Enter adds a newline. Change Enter with `submitOnEnter`. Ctrl+Enter and Cmd+Enter always send.

## Attach files and control sending

Pass [CAttachments](attachments.md) to `attachments` for a scrollable strip above the text, and pass `null` when empty so no space is left. Set `canSubmit` to allow attachment-only prompts or block sending while uploads run, and pass a `controller` when you need to restore a failed prompt.

## Style the composer

Customize the composer with `CPromptInputStyle`, per widget or in the [theme](theming.md).

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildStyledPrompt(ValueChanged<String> onSubmitted) => CPromptInput(
  onSubmitted: onSubmitted,
  style: const CPromptInputStyle(
    box: .new(radius: .xl),
    send: .new(color: .violet),
  ),
);
```

## API

### CPromptInput

Where the user writes to a model.

Creates a prompt input.

| Parameter | Default | Description |
| --- | --- | --- |
| `onSubmitted`<br>`ValueChanged<String>` | **Required** | Called with the prompt, without spaces around it.  The text is empty if `canSubmit` allowed that. |
| `status`<br>`CPromptStatus` | `CPromptStatus.ready` | What the conversation is doing. |
| `onStop`<br>`VoidCallback?` | `null` | Called to stop the reply. While there is one, this button takes the place of the send button.  Without it, the send button shows a spinner instead. |
| `controller`<br>`TextEditingController?` | `null` | Holds the text. You only need one to change the text from outside, such as to put a prompt back that failed. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus of the text. |
| `onChanged`<br>`ValueChanged<String>?` | `null` | Called on every edit by the user. |
| `placeholder`<br>`String` | `'Ask anything'` | Shown while there is no text. |
| `error`<br>`String?` | `null` | What went wrong, shown below. Also highlights the box, as does `CPromptStatus.error`. |
| `attachments`<br>`Widget?` | `null` | Shown above the text, usually `CAttachments`. Scrolls when there are many. Use null when there are none, so that no space is left for them. |
| `leading`<br>`List<Widget>` | `const []` | Shown below the text at the start, such as a button to attach a file. |
| `trailing`<br>`List<Widget>` | `const []` | Shown below the text before the send button, such as a `CModelSelector` or a `CVoiceButton`. Goes to the next line if there is no room. |
| `canSubmit`<br>`bool?` | `null` | Whether the prompt can be sent, apart from the `status`. By default, when there is text.  Use true to allow a prompt with only attachments, and false while they are uploading. |
| `clearOnSubmit`<br>`bool` | `true` | Whether to empty the text when it is sent, just before `onSubmitted`. |
| `submitOnEnter`<br>`bool?` | `null` | Whether Enter sends. By default it does, except on phones and tablets. |
| `enabled`<br>`bool` | `true` | Whether the input can be used. A reply can be stopped either way. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `maxLines`<br>`int` | `8` | How many lines to show before scrolling. Fewer on a low screen, such as a phone on its side. |
| `semanticLabel`<br>`String` | `'Message'` | What the text is, for screen readers. |
| `sendLabel`<br>`String` | `'Send message'` | What the send button does, for screen readers. |
| `stopLabel`<br>`String` | `'Stop response'` | What the stop button does, for screen readers. |
| `style`<br>`CPromptInputStyle?` | `null` | Changes the look of this input only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CPromptStatus

What the conversation around a `CPromptInput` is doing.

| Value | Meaning |
| --- | --- |
| `ready` | Waiting for a prompt. |
| `submitted` | A prompt was sent, and no reply has started yet. |
| `streaming` | The reply is coming in. |
| `error` | The last prompt failed. Another one can be sent. |


### CPromptInputStyle

The look of a `CPromptInput`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `box`<br>`CPartStyle?` | `null` | The box around everything. A border for `focused` replaces the focus ring. |
| `text`<br>`TextStyle?` | `null` | The font of the prompt. |
| `placeholder`<br>`CColor?` | `null` | The color of the placeholder. |
| `send`<br>`CButtonStyle?` | `null` | The button that sends and stops. |
| `gap`<br>`double?` | `null` | The space between the attachments, the text and the buttons. |


