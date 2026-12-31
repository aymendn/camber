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

The result is `true` only when the user agrees.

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

## API

<Api name="CDialog"/>

<Api name="CDialogStyle"/>
