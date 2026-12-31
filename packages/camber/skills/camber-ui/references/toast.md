# Toast

Confirm an action with a short message that leaves the current screen usable.

## Usage

```dart
CToast.show(context, 'Changes saved', color: .success);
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

## API

### CToast

A short message on top of everything, for a few seconds.



### CToastAction

The button of a `CToast`. Pressing it also closes the toast.

Creates an action.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | What it does, in a word. |
| `onPressed`<br>`VoidCallback` | **Required** | Called when pressed. |



### CToastStyle

The look of a `CToast`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The toast itself. Its foreground is the color of the icon and title. |
| `title`<br>`TextStyle?` | `null` | The font of the title. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |
| `action`<br>`CButtonStyle?` | `null` | The button. |
| `maxWidth`<br>`double?` | `null` | The width on large screens. |


