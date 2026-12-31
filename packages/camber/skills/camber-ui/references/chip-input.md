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

Start with a `List<String>`. Enter or a comma commits a tag. The field trims spaces, skips empty tags and does not add exact duplicates: a lone duplicate stays in the field, and `onDuplicate` is called. Use `allowDuplicates: true` to keep repeated values.

Enter in an empty field submits the [form](form.md) around it, like in any other field.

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

Use the remove button on a [chip](chip.md) or press Backspace with an empty field to remove the last tag. Some touch keyboards don't report Backspace in an empty field, so keep the buttons in reach. Pass `null` to `onChanged` to prevent edits. For choices from a fixed list, use [Select](select.md).

## API

### CChipInput

A list of removable tags. Enter or a comma commits the draft.

Null `onChanged` disables editing.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`List<String>` | **Required** | Current tags. |
| `onChanged`<br>`ValueChanged<List<String>>?` | **Required** | Receives a new list when tags change. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `label`<br>`String?` | `null` | Field label. |
| `description`<br>`String?` | `null` | Shown below the field, unless there is an `error`. |
| `placeholder`<br>`String?` | `null` | Prompt for a new tag. |
| `error`<br>`String?` | `null` | Validation message. |
| `separators`<br>`List<String>` | `const [',', '\n']` | What ends a tag. Use an empty list for Enter only. |
| `allowDuplicates`<br>`bool` | `false` | Whether identical tags can occur more than once. |
| `onDuplicate`<br>`ValueChanged<String>?` | `null` | Called with a tag that was not added because it is there already. If it was the only one, it stays in the field to be changed. |
| `max`<br>`int?` | `null` | The most tags there can be, which also shows how many there are. What doesn't fit stays in the field. |
| `inline`<br>`bool` | `false` | Whether tags are inside of the field, before the text, instead of above. |
| `clearable`<br>`bool` | `false` | Whether to show a button that removes all tags. |
| `commitOnBlur`<br>`bool` | `false` | Whether leaving the field adds what was typed. |
| `autofocus`<br>`bool` | `false` | Whether the field gets the focus at once. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on the page. |
| `validator`<br>`FormFieldValidator<List<String>>?` | `null` | Returns what is wrong with the tags, or null. See `CForm`. |
| `style`<br>`CChipInputStyle?` | `null` | Changes the look of this field only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CChipInputStyle

The look of a `CChipInput`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `field`<br>`CFieldStyle?` | `null` | The box to type in. |
| `chip`<br>`CChipStyle?` | `null` | Each tag. |
| `gap`<br>`double?` | `null` | The space between tags. |


