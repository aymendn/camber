# Command palette

Find an action by name or keyword and run it from the keyboard.

## Open a palette

```dart
final action = await CCommandPalette.show<String>(
  context,
  commands: const [
    CCommand('new', 'New document', keywords: ['create', 'file']),
    CCommand('save', 'Save changes', keywords: ['file']),
    CCommand('share', 'Copy link', keywords: ['share']),
  ],
);
if (action != null) runAction(action);
```

The first argument of each command is the value you get back. Use an enum instead of a string if your app already defines its actions. Closing the dialog without choosing returns `null`.

## Find a command

Every search word must appear in the label or keywords, in any order and regardless of case. Searching for `file new` finds only **New document**. Put common actions first because results keep their original order.

Use the up and down arrows to move through matches and Enter to choose. A shortcut displayed in `trailing` is a hint. Bind the shortcut in your app.

## Embed in a page

```dart
CCommandPalette<String>(
  placeholder: 'Find a project',
  commands: const [CCommand('atlas', 'Project Atlas')],
  onSelected: openProject,
)
```

## API

### CCommandPalette

Searchable actions with arrow-key navigation and Enter to choose.

Embeds a palette in a page.

| Parameter | Default | Description |
| --- | --- | --- |
| `commands`<br>`List<CCommand<T>>` | **Required** | Available commands in priority order. |
| `onSelected`<br>`ValueChanged<T>` | **Required** | Called on click or Enter. |
| `placeholder`<br>`String?` | `null` | Search prompt. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CCommand

A searchable action with a typed result.

Adds optional hidden search terms to a visible label.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T` | **Required** | Result of choosing this command. |
| `label`<br>`String` | **Required** | Visible name. |
| `keywords`<br>`List<String>` | `const []` | Other words that match this command. |
| `leading`<br>`Widget?` | `null` | Usually an icon. |
| `trailing`<br>`Widget?` | `null` | Usually a shortcut hint. |


