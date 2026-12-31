# Toast

Confirm an action with a short message that leaves the current screen usable.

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

### CToast

A short message on top of everything, for a few seconds.



### CToastVariant

How a `CToast` is filled.

| Value | Meaning |
| --- | --- |
| `surface` | Raised on the overlay surface, with a colored icon and title. |
| `soft` | Tinted with its color, for stronger status recognition. |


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
| `variant`<br>`CToastVariant?` | `null` | The default fill style of toasts in this theme. |
| `panel`<br>`CPartStyle?` | `null` | The toast itself. Its foreground is the color of the icon and title. |
| `title`<br>`TextStyle?` | `null` | The font of the title. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |
| `action`<br>`CButtonStyle?` | `null` | The button. |
| `maxWidth`<br>`double?` | `null` | The width on large screens. |
| `maxToasts`<br>`int?` | `null` | Maximum number of open toasts at one edge. Older toasts close when a new one arrives past this limit. |


