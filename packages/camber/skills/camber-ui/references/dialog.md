# Dialog

Ask for a decision before the user continues.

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

The result is `true` only when the user agrees. Pass `onConfirm` to run async work before closing: while it runs, the confirm button shows a spinner, cancel is disabled and the dialog can't be dismissed. Add `leading` (such as a [CIconBadge](icon-badge.md)) and `centered: true` for a centered confirmation. When a `CButton` awaits a dialog in `onPressed`, pass `loading: false` so the trigger does not spin behind it.

## Show a status

```dart
await CDialog.status(
  context,
  title: 'Payment sent',
  description: 'A receipt is on its way.',
  color: .success,
);
```

`CDialog.status` centers a tinted [CIconBadge](icon-badge.md) above the title with one action button. Pass `leading` to replace the badge or `onConfirm` to run work before closing.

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

Set `transition` for one dialog, or `CMotion.dialog` in the [theme](motion.md) for all of them.

## Close it

`closeButton: true` adds a button in the corner. A dialog that is not `dismissible` stays when the user taps outside of it, presses Escape or goes back. For a list that scrolls by itself, set `childScrolls: true`.

Pass `useRootNavigator: false` to keep the dialog inside of a nested navigator.

## API

### CDialog

A question or a short task, on top of the page.

Creates the content. Open it with `show`.

| Parameter | Default | Description |
| --- | --- | --- |
| `leading`<br>`Widget?` | `null` | Shown above the title, usually a `CIconBadge`. |
| `title`<br>`String?` | `null` | What the dialog is about. |
| `description`<br>`String?` | `null` | More detail. |
| `child`<br>`Widget?` | `null` | Any other content. It scrolls if it doesn't fit. |
| `actions`<br>`List<Widget>` | `const []` | Buttons, in reading order. |
| `centered`<br>`bool` | `false` | Whether to center the icon, title, description and actions. |
| `closeButton`<br>`bool` | `false` | Whether there is a close button in the corner. |
| `childScrolls`<br>`bool` | `false` | Whether `child` scrolls by itself, like a list. It has to shrink to what it needs, or have a height. |
| `style`<br>`CDialogStyle?` | `null` | Changes the look of this dialog only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CDialogStyle

The look of a `CDialog`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The dialog itself. |
| `title`<br>`TextStyle?` | `null` | The font of the title. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |
| `barrier`<br>`CColor?` | `null` | The color over the page behind. Set it in the theme, because it is there before the dialog is. |
| `maxWidth`<br>`double?` | `null` | The width on large screens. |


