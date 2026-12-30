---
title: Button
group: Actions
order: 1
description: "Use a button to run an action, such as saving a draft or opening a dialog."
example: button
demo: 0
---

## Usage

```dart
CButton(
  onPressed: save,
  child: const Text('Save changes'),
)
```

## Choose the emphasis

Use `.primary` for the main action. Pair it with `.secondary` or `.ghost` for alternatives. Use `.danger` for a destructive action and name the consequence, such as “Delete file”.

## Prevent repeat presses

Pass `null` to `onPressed` when the action is unavailable. While a request runs, set `loading` to show a spinner and ignore presses without changing the button’s width.

```dart
CButton(
  loading: saving,
  onPressed: formIsValid ? save : null,
  expand: true,
  child: const Text('Save changes'),
)
```

## Label icon buttons

`CButton.icon` requires a semantic label. Describe the action so a screen reader can announce it. For a text button, put icons in `leading` or `trailing` and keep the visible label.

```dart
CButton.icon(
  icon: closeIcon,
  semanticLabel: 'Close preview',
  onPressed: close,
)
```

## API

<Api name="CButton"/>

<Api name="CButtonVariant"/>

<Api name="CSize"/>

<Api name="CButtonStyle"/>
