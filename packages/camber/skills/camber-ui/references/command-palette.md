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

Every search word must appear in the label, description or keywords, in any order and regardless of case. Searching for `file new` finds only **New document**. Put common actions first because results keep their original order.

Use the up and down arrows to move through matches and Enter to choose. Home and End go to the first and last command while the search field is empty. `shortcut` is only a hint at the end of the row. Bind the keys in your app.

## Group commands

```dart
CCommandPalette<String>(
  commands: const [
    CCommand('copy', 'Copy link', group: 'Page', shortcut: '⌘L'),
    CCommand('publish', 'Publish', group: 'Page', enabled: false),
    CCommand('delete', 'Delete page', group: 'Page', color: .danger),
    CCommand('theme', 'Dark mode', group: 'App', description: 'For this device'),
  ],
  onSelected: run,
)
```

Commands with the same `group` are listed together under its title, in the order the groups first appear. Commands that are not `enabled` stay visible, but the keyboard skips them.

## Search on a server

```dart
CCommandPalette<String>(
  commands: actions,
  onSearch: (query) async => [
    for (final name in await api.people(query))
      CCommand(name, name, group: 'People'),
  ],
  onSelected: open,
)
```

`onSearch` runs when typing pauses, and answers that come too late are dropped. What it finds comes after your matching `commands`. Without any result there is a short text, which `empty` replaces.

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
| `onSelected`<br>`ValueChanged<T>` | **Required** | Called on click or Enter. |
| `commands`<br>`List<CCommand<T>>` | `const []` | Available commands in priority order. |
| `onSearch`<br>`CCommandSearch<T>?` | `null` | Finds more commands while the user types. They come after the matching `commands`. It waits until the user stops typing, and drops answers that come too late. |
| `placeholder`<br>`String?` | `null` | Search prompt. |
| `empty`<br>`Widget?` | `null` | Shown when nothing matches, instead of a short text. |
| `autofocus`<br>`bool` | `true` | Whether the search field gets the focus at once. |
| `style`<br>`CCommandPaletteStyle?` | `null` | Changes the look of this palette only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CCommand

A searchable action with a typed result.

Adds optional hidden search terms to a visible label.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T` | **Required** | Result of choosing this command. |
| `label`<br>`String` | **Required** | Visible name. |
| `keywords`<br>`List<String>` | `const []` | Other words that match this command. |
| `description`<br>`String?` | `null` | Shown below the `label`. Its words match too. |
| `group`<br>`String?` | `null` | The title it is listed under, together with the others that have the same. |
| `shortcut`<br>`String?` | `null` | The keys that do the same, such as `⌘S`. It is only shown: listen for the keys in your app. |
| `leading`<br>`Widget?` | `null` | Usually an icon. |
| `trailing`<br>`Widget?` | `null` | Shown at the end, instead of the `shortcut`. |
| `color`<br>`CColor?` | `null` | Tints the command, such as `CColor.danger` for deleting. |
| `enabled`<br>`bool` | `true` | Whether it can be chosen. |



### CCommandPaletteStyle

The look of a `CCommandPalette`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `dialog`<br>`CDialogStyle?` | `null` | The dialog around it, when opened with `CCommandPalette.show`. |
| `search`<br>`CFieldStyle?` | `null` | The search field. |
| `item`<br>`CPartStyle?` | `null` | Each command. The chosen one is `selected`. |
| `section`<br>`TextStyle?` | `null` | The font and color of the title of a group. |
| `empty`<br>`TextStyle?` | `null` | The font and color of the text without any results. |
| `gap`<br>`double?` | `null` | The space below the search field. |
| `maxHeight`<br>`double?` | `null` | The most the results take. More of them scroll. |


