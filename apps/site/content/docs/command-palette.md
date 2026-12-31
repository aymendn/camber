---
title: Command palette
group: Actions
order: 2
description: "Find an action by name or keyword and run it from the keyboard."
example: command-palette
demo: 0
---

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

<Api name="CCommandPalette"/>

<Api name="CCommand"/>

<Api name="CCommandPaletteStyle"/>
