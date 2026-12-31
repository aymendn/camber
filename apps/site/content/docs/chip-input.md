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

Start with a `List<String>`. Enter or a comma commits a tag. The field trims spaces, skips empty tags and does not add exact duplicates: a lone duplicate stays in the field, and `onDuplicate` is called. Use `allowDuplicates: true` to keep repeated values.

Enter in an empty field submits the [form](docs/form/) around it, like in any other field.

## Paste several tags

Set `separators: const [',', ';']` to accept either delimiter. Pasting `Design;Flutter,Web` adds **Design** and **Flutter** and leaves **Web** in the field until you press Enter. Use `separators: const []` to keep commas inside tags.

## Put tags inside the field

```dart
CChipInput(
  label: 'Skills',
  inline: true,
  clearable: true,
  commitOnBlur: true,
  max: 5,
  value: skills,
  onChanged: (next) => setState(() => skills = next),
)
```

`max` shows a count and keeps what doesn't fit in the field. `clearable` adds a button that removes all tags. `commitOnBlur` adds the draft when the field loses the focus.

## Remove a tag

Use the remove button on a [chip](docs/chip/) or press Backspace with an empty field to remove the last tag. Some touch keyboards don't report Backspace in an empty field, so keep the buttons in reach. Pass `null` to `onChanged` to prevent edits. For choices from a fixed list, use [Select](docs/select/).

## API

<Api name="CChipInput"/>

<Api name="CChipInputStyle"/>
