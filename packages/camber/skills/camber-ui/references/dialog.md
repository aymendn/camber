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

Set `transition` for one dialog, or `CMotion.dialog` in the [theme](motion.md) for all of them.

## API

### CDialog

A question or a short task, on top of the page.

Creates the content. Open it with `show`.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String?` | `null` | What the dialog is about. |
| `description`<br>`String?` | `null` | More detail. |
| `child`<br>`Widget?` | `null` | Any other content. It scrolls if it doesn't fit. |
| `actions`<br>`List<Widget>` | `const []` | Buttons, in reading order. |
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


