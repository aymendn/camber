---
title: Dialog
group: Overlays
order: 1
description: "Ask for a decision before the user continues."
example: dialog
demo: 0
---

## Ask a question

```dart
final delete = await CDialog.confirm(
  context,
  title: 'Delete this project?',
  description: 'All of its files are deleted too.',
  confirm: 'Delete',
  color: .danger,
);
```

The result is `true` only when the user agrees. Pass `onConfirm` to run async work before closing: while it runs, the confirm button shows a spinner, cancel is disabled and the dialog can't be dismissed. Add `leading` (such as a [CIconBadge](docs/icon-badge/)) and `centered: true` for a centered confirmation. When a `CButton` awaits a dialog in `onPressed`, pass `loading: false` so the trigger does not spin behind it.

## Show a status

```dart
await CDialog.status(
  context,
  title: 'Payment sent',
  description: 'A receipt is on its way.',
  color: .success,
);
```

`CDialog.status` centers a tinted [CIconBadge](docs/icon-badge/) above the title with one action button. Pass `leading` to replace the badge or `onConfirm` to run work before closing.

## Show anything

```dart
final name = await CDialog.show<String>(
  context,
  builder: (context) => CDialog(
    title: 'New folder',
    actions: [
      CButton('Create', onPressed: () => Navigator.pop(context, folder)),
    ],
    child: CTextField(label: 'Name', onChanged: (text) => folder = text),
  ),
);
```

Closing it without a choice returns `null`. With `dismissible: false`, only your buttons close it.

## Change how it arrives

Set `transition` for one dialog, or `CMotion.dialog` in the [theme](docs/motion/) for all of them.

## Close it

`closeButton: true` adds a button in the corner. A dialog that is not `dismissible` stays when the user taps outside of it, presses Escape or goes back. For a list that scrolls by itself, set `childScrolls: true`.

Pass `useRootNavigator: false` to keep the dialog inside of a nested navigator.

## API

<Api name="CDialog"/>

<Api name="CDialogStyle"/>
