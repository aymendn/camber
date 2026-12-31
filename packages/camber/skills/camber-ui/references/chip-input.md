# Chip input

Turn typed or pasted text into removable tags.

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

Use the remove button on a [chip](chip.md) or press Backspace with an empty field to remove the last tag. Pass `null` to `onChanged` to prevent edits. For choices from a fixed list, use [Select](select.md).

## API

### CChipInput

A list of removable tags. Enter or a comma commits the draft.

Null `onChanged` disables editing.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`List<String>` | **Required** | Current tags. |
| `onChanged`<br>`ValueChanged<List<String>>?` | **Required** | Receives a new list when tags change. |
| `label`<br>`String?` | `null` | Field label. |
| `placeholder`<br>`String?` | `null` | Prompt for a new tag. |
| `error`<br>`String?` | `null` | Validation message. |
| `separators`<br>`List<String>` | `const [',', '\n']` | Single-character delimiters. Use an empty list for Enter only. |
| `allowDuplicates`<br>`bool` | `false` | Whether identical tags can occur more than once. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


