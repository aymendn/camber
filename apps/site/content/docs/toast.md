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
CToast.show(context, 'Changes saved', color: .success);
CToast.show(context, 'Payment failed', variant: .soft, color: .danger);
```

## Limit stacked toasts

Set `maxToasts` on `CToastStyle` in your theme to close older toasts automatically when new ones arrive:

```dart
const CThemeData(styles: [CToastStyle(variant: .soft, maxToasts: 3)])
```

## Offer a way back

```dart
CToast.show(
  context,
  'Message deleted',
  action: .new('Undo', onPressed: restore),
);
```

## Update an operation

Keep what `show` returns. A toast that is `loading` stays until you change or close it.

```dart
final toast = CToast.show(context, 'Uploading…', loading: true);
await upload();
toast.update('Uploaded', color: .success);
```

## Give people time

The default duration is four seconds, and `null` keeps the toast. One with an action stays while a screen reader is on. Outside of a widget, use `navigatorKey.currentContext!`.

`CToast.custom` shows any widget.

## Place and clear them

`align` moves a toast to a side on wide screens. `CToast.dismissAll(context)` closes all of them, for example when someone signs out. On touch screens, a tap opens the stack.

## API

<Api name="CToast"/>

<Api name="CToastVariant"/>

<Api name="CToastAction"/>

<Api name="CToastStyle"/>
