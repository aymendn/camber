---
title: Chip input
group: Forms
order: 12
description: "Turn typed or pasted text into removable tags."
example: chip-input
demo: 0
---

## Usage

```dart
CChipInput(
  label: 'Topics',
  placeholder: 'Add a topic',
  value: topics,
  onChanged: (next) => setState(() => topics = next),
)
```

Start with a `List<String>`. Enter or a comma commits a tag. The field trims spaces, skips empty tags and ignores exact duplicates. Use `allowDuplicates: true` to keep repeated values.

## Paste several tags

Set `separators: const [',', ';']` to accept either delimiter. Pasting `Design;Flutter,Web` adds **Design** and **Flutter** and leaves **Web** in the field until you press Enter. Use `separators: const []` to keep commas inside tags.

## Remove a tag

Use the remove button on a [chip](docs/chip/) or press Backspace with an empty field to remove the last tag. Pass `null` to `onChanged` to prevent edits. For choices from a fixed list, use [Select](docs/select/).

## API

<Api name="CChipInput"/>
