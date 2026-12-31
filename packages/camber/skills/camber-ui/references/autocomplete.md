# Autocomplete

Suggest options while people type, and still accept any text.

## Usage

```dart
CAutocomplete(
  label: 'City',
  onSearch: (text) async => [
    for (final city in await api.cities(text)) COption(city, value: city),
  ],
  onSelected: (value) => setState(() => city = value),
)
```

`onSearch` can be async. Answers that arrive late are ignored, so the list always fits the text.

## Take any text

`onChanged` reports what was typed, also when it is not one of the suggestions. To choose only from what exists, use a [select](select.md) with `searchable`.

## Search later

Suggestions start with the first letter. Raise `minLength` when short texts match too much.

## Control the search

`debounce` is how long it waits after the last key. When nothing fits, it says so, and a failed search can be tried again. `clearable: true` adds a button that empties the field.

## API

### CAutocomplete

A text field that suggests options while the user types.

Creates a field with suggestions.

| Parameter | Default | Description |
| --- | --- | --- |
| `onSearch`<br>`COptionSearch<T>` | **Required** | Finds suggestions for a text, here or on a server.  It waits until the user stops typing, and drops answers that come too late. |
| `onSelected`<br>`ValueChanged<T>` | **Required** | Called when a suggestion was chosen. Its label is in the field by then. |
| `controller`<br>`TextEditingController?` | `null` | Holds the text. You only need one to change the text from outside, for example to clear it in `onSelected`. |
| `initialValue`<br>`String?` | `null` | The text to start with, without a `controller`. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `label`<br>`String?` | `null` | Shown above the field. |
| `description`<br>`String?` | `null` | Shown below the field, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the text. Also highlights the field. |
| `placeholder`<br>`String?` | `null` | Shown while the field is empty. |
| `leading`<br>`Widget?` | `null` | Shown before the text, usually an icon. |
| `minLength`<br>`int` | `1` | How much text it takes to suggest something. With 0, there are suggestions as soon as the field has the focus. |
| `debounce`<br>`Duration` | `const Duration(milliseconds: 250)` | How long to wait for the next letter before searching. |
| `clearable`<br>`bool` | `false` | Whether to show a button that clears the text. |
| `readOnly`<br>`bool` | `false` | Whether the text can only be read and selected. |
| `autofocus`<br>`bool` | `false` | Whether to focus the field right away. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on the page. |
| `enabled`<br>`bool` | `true` | Whether the field can be used. |
| `onChanged`<br>`ValueChanged<String>?` | `null` | Called with every change of the text. |
| `onSubmitted`<br>`ValueChanged<String>?` | `null` | Called when the user is done without choosing a suggestion. |
| `validator`<br>`FormFieldValidator<String>?` | `null` | Returns what is wrong with the text, or null. See `CValidators`. |
| `style`<br>`CAutocompleteStyle?` | `null` | Changes the look of this field and its suggestions only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAutocompleteStyle

The look of a `CAutocomplete`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `field`<br>`CFieldStyle?` | `null` | The field. |
| `menu`<br>`CMenuStyle?` | `null` | The suggestions. |


