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

<Api name="CCommandPalette"/>

<Api name="CCommand"/>
