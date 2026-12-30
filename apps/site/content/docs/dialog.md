---
title: Dialog
group: Overlays
order: 1
description: "Ask for a decision before the user continues."
example: dialog
demo: 0
---

## Usage

```dart
final remove = await showCDialog<bool>(
  context: context,
  builder: (context) => CDialog(
    title: const Text('Remove draft?'),
    actions: [
      CButton(
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Remove'),
      ),
    ],
  ),
);
```

## Handle dismissal

Only remove the draft if `remove == true`. Dismissing the route without a result returns `null`. Give the dialog a visible cancel action if you turn off `dismissible`.

## Keep the choice clear

Use `description` for the consequence and `child` for a custom control. Localize `barrierLabel` for screen readers.

## API

<Api name="showCDialog"/>

<Api name="CDialog"/>

<Api name="CDialogStyle"/>
