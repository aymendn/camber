# Voice button

Toggle voice input with a sound-reactive pulse ring around a microphone button.

## Usage

Place `CVoiceButton` in [CPromptInput](prompt-input.md)'s `trailing` slot or beside any composer. Your app handles microphone permissions, recording, audio level and speech-to-text.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildVoiceButton({
  required bool listening,
  required double level,
  required ValueChanged<bool>? onChanged,
}) => CVoiceButton(
  listening: listening,
  level: level,
  onChanged: onChanged,
);
```

## Reflect audio level

While `listening` is `true`, the button switches to a filled button with sound bars and rings that follow `level` (`0` to `1`). When reduced motion is on, they stay still instead of pulsing.

## Disable and label

Pass `onChanged: null` when voice input is unavailable. Set `label` to localize the screen-reader name; its toggled state is announced automatically.

## API

### CVoiceButton

A button that turns voice input on and off.

Creates a voice button. It is disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `listening`<br>`bool` | **Required** | Whether the app is listening. |
| `onChanged`<br>`ValueChanged<bool>?` | **Required** | Called with whether to listen from now on. |
| `level`<br>`double` | `0` | How loud it is, from 0 to 1. Moves the rings around the button and the bars inside it while `listening`. |
| `label`<br>`String` | `'Voice input'` | What the button does, for screen readers, which also say if it is on. |
| `size`<br>`CSize` | `CSize.sm` | 40, 48 or 56 high. |
| `style`<br>`CButtonStyle?` | `null` | Changes the look of this button only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSize

The sizes shared by components, such as `CButton(size: .sm)`.

| Value | Meaning |
| --- | --- |
| `sm` | Compact. |
| `md` | The default. |
| `lg` | Prominent. |


### CButtonStyle

The look of a `CButton`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`CColor?` | `null` | The main color. Everything else about the paint follows from it. |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | The label and icons. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `shadow`<br>`CShadow?` | `null` | The elevation. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.lg` by default. |
| `height`<br>`double?` | `null` | The height. Grows if large text needs more room. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. |
| `gap`<br>`double?` | `null` | The space between the icon and the label. |
| `iconSize`<br>`double?` | `null` | The size of icons. |
| `text`<br>`TextStyle?` | `null` | The font of the label. |
| `hovered`<br>`CStateStyle?` | `null` | While a mouse is over it. |
| `focused`<br>`CStateStyle?` | `null` | While it has the keyboard focus. |
| `pressed`<br>`CStateStyle?` | `null` | While it is held down. |
| `disabled`<br>`CStateStyle?` | `null` | While it can't be pressed. |
| `sizes`<br>`Map<CSize, CButtonStyle>?` | `null` | More changes for one size. |
| `variants`<br>`Map<CVariant, CButtonStyle>?` | `null` | More changes for one variant. |


