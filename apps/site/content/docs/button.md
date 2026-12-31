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
CButton('Save changes', onPressed: save)
```

## Choose the weight

`.filled` is for the main action. Pair it with `.soft`, `.outline` or `.ghost` for the others.

```dart
CButton('Cancel', variant: .soft, onPressed: cancel)
```

## Change the color

Any color works with every variant. Text, hover and press colors follow. For a destructive action, use `.danger` and name the consequence.

```dart
CButton('Delete file', color: .danger, onPressed: delete)
```

## Wait for something

When `onPressed` returns a future, the button shows a spinner and ignores presses until it is done. Its width stays the same. Set `loading` to control that yourself, and pass `null` to `onPressed` to disable the button.

```dart
CButton('Save changes', onPressed: () => api.save())
```

`CButton.submit('Sign in')` submits the [form](docs/form/) around it.

## Add icons

```dart
CButton('Continue', trailing: arrowIcon, onPressed: next)
```

`CButton.icon` is only an icon. Its label is for screen readers, so describe the action.

```dart
CButton.icon(closeIcon, label: 'Close preview', onPressed: close)
```

## Style every detail

```dart
CButton(
  'Upgrade',
  onPressed: upgrade,
  style: const .new(
    color: .violet,
    radius: .full,
    padding: .symmetric(horizontal: 28),
    hovered: .new(scale: 1.02),
    pressed: .new(scale: .95),
  ),
)
```

Put the same style into the [theme](docs/theming/) to change every button.

## Press feedback

The label fades into a spinner while an action runs. It keeps its width and accessible name. Use `haptic: .none` to silence a button or set the [theme](docs/theming/) for the whole app.

## Explain a button

`hoverLabel` shows a few more words while a mouse rests on the button. `onLongPress` adds a second action. Since nobody can see that one, offer it somewhere else too.

## API

<Api name="CButton"/>

<Api name="CVariant"/>

<Api name="CSize"/>

<Api name="CButtonStyle"/>
