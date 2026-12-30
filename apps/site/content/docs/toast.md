---
title: Toast
group: Feedback
order: 1
description: "Confirm an action with a short message that leaves the current screen usable."
example: toast
demo: 0
---

## Usage

```dart
showCToast(
  context: context,
  toast: const CToast(
    color: .success,
    title: Text('Changes saved'),
  ),
);
```

## Update an operation

Keep the returned `CToastEntry`. Start with `duration: null` and a toast with `loading: true`. Call `entry.update(const CToast(title: Text('Uploaded')))` when finished or `entry.close()` to remove it.

## Give people time

The default duration is four seconds. An action stays available while a screen reader is on. For persistent messages, include `closeButton: true` and localize `closeLabel`.

## API

<Api name="showCToast"/>

<Api name="CToast"/>

<Api name="CToastPosition"/>

<Api name="CToastStyle"/>
