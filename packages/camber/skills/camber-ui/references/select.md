# Select

Choose one value or several from a list without keeping every option on screen.

## Usage

```dart
CSelect(
  label: 'Delivery',
  placeholder: 'Choose a method',
  value: shipping,
  options: const [
    COption('Standard', value: 'std', description: 'Four days'),
    COption('Express', value: 'exp', description: 'Tomorrow'),
  ],
  onChanged: (value) => setState(() => shipping = value),
)
```

It opens a sheet below 600 logical pixels and a menu on wider screens. Set `presentation` to `.menu` or `.sheet` to keep one of them.

## Pick more than one

```dart
CSelect.multiple(
  label: 'Toppings',
  value: toppings,
  max: 3,
  options: const [
    COption('Olives', value: 'olives'),
    COption('Basil', value: 'basil'),
  ],
  onChanged: (value) => setState(() => toppings = value),
)
```

## Find an option

`searchable: true` adds a search field that filters by label. To search on a server, set `onSearch`:

```dart
CSelect(
  label: 'City',
  value: city,
  options: const [],
  onSearch: (text) async => [
    for (final city in await api.cities(text)) COption(city, value: city),
  ],
  onChanged: (value) => setState(() => city = value),
)
```

## Handle loading and errors

If `onSearch` throws, the options panel shows `CLabels.loadFailed` with a retry button instead of an empty result.

When options are loaded outside the select, pass `loading`, `optionsError` and `onRetry`:

```dart
CSelect(
  label: 'Country',
  value: country,
  options: countries,
  loading: fetching,
  optionsError: loadError,
  onRetry: reloadCountries,
  onChanged: (value) => setState(() => country = value),
)
```

## Let people clear it

With `onCleared`, there is a button to empty the field. `footer` puts something below the options, such as a button to add one.

## Build your own options

`optionBuilder` draws an option in the list, and `selectedBuilder` what the field shows. `searchFilter` decides what fits a search, and `searchDebounce` how long to wait before `onSearch`. With many choices, `maxVisibleTags` shows the first ones and counts the rest.

## API

### CSelect

Lets the user choose from many options.

Creates a select. It is disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T?` | **Required** | The chosen option, or null for none. |
| `onChanged`<br>`ValueChanged<T>?` | **Required** | Called with the newly chosen option. |
| `options`<br>`List<COption<T>>` | **Required** | What to choose from. |
| `label`<br>`String?` | `null` | Shown above the field. |
| `description`<br>`String?` | `null` | Shown below the field, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the current choice. Also highlights the field. |
| `validator`<br>`FormFieldValidator<T>?` | `null` | Returns what is wrong with the choice, or null. See `CValidators`. |
| `placeholder`<br>`String?` | `null` | Shown while nothing is chosen. |
| `leading`<br>`Widget?` | `null` | Shown before the text. Replaced by the one of the chosen option, if it has one. |
| `searchable`<br>`bool` | `false` | Whether to show a search field above the options. |
| `onSearch`<br>`COptionSearch<T>?` | `null` | Finds options somewhere else, such as on your server. Implies `searchable`.  It waits until the user stops typing, and drops answers that come too late. While nothing is typed, `options` are shown, or what this returns for an empty text if there are none. If it throws, the menu shows an error with a retry button. |
| `searchFilter`<br>`bool Function(COption<T> option, String query)?` | `null` | Whether an option matches what was typed, when `searchable`. By default, its label has to contain it. |
| `searchDebounce`<br>`Duration` | `const Duration(milliseconds: 250)` | How long to wait for the next letter before calling `onSearch`. |
| `optionBuilder`<br>`Widget Function(BuildContext context, COption<T> option)?` | `null` | Builds an option in the list, in place of its label and description. Screen readers still say those. |
| `selectedBuilder`<br>`Widget Function(BuildContext context, List<COption<T>> selected)?` | `null` | Builds what the field shows for the selected options. |
| `loading`<br>`bool` | `false` | Whether `options` are currently loading. Shows a spinner in the field and inside the options panel. |
| `optionsError`<br>`String?` | `null` | Shown inside the options panel when loading `options` failed. |
| `onRetry`<br>`FutureOr<void> Function()?` | `null` | Called from the retry button when `optionsError` is shown. |
| `onCleared`<br>`VoidCallback?` | `null` | Shows a button to choose nothing again, and is called when it is pressed. |
| `footer`<br>`Widget?` | `null` | Shown below the options, such as a `CMenuItem('Create new…')`. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on the page. |
| `presentation`<br>`CPresentation` | `CPresentation.adaptive` | Where the options show up. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `style`<br>`CSelectStyle?` | `null` | Changes the look of this select only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CSelect.multiple

Creates a select where any number of options can be chosen, up to `max`.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`Set<T>` | **Required** |  |
| `onChanged`<br>`ValueChanged<Set<T>>?` | **Required** |  |
| `options`<br>`List<COption<T>>` | **Required** | What to choose from. |
| `label`<br>`String?` | `null` | Shown above the field. |
| `description`<br>`String?` | `null` | Shown below the field, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the current choice. Also highlights the field. |
| `validator`<br>`FormFieldValidator<Set<T>>?` | `null` |  |
| `placeholder`<br>`String?` | `null` | Shown while nothing is chosen. |
| `leading`<br>`Widget?` | `null` | Shown before the text. Replaced by the one of the chosen option, if it has one. |
| `searchable`<br>`bool` | `false` | Whether to show a search field above the options. |
| `onSearch`<br>`COptionSearch<T>?` | `null` | Finds options somewhere else, such as on your server. Implies `searchable`.  It waits until the user stops typing, and drops answers that come too late. While nothing is typed, `options` are shown, or what this returns for an empty text if there are none. If it throws, the menu shows an error with a retry button. |
| `searchFilter`<br>`bool Function(COption<T> option, String query)?` | `null` | Whether an option matches what was typed, when `searchable`. By default, its label has to contain it. |
| `searchDebounce`<br>`Duration` | `const Duration(milliseconds: 250)` | How long to wait for the next letter before calling `onSearch`. |
| `optionBuilder`<br>`Widget Function(BuildContext context, COption<T> option)?` | `null` | Builds an option in the list, in place of its label and description. Screen readers still say those. |
| `selectedBuilder`<br>`Widget Function(BuildContext context, List<COption<T>> selected)?` | `null` | Builds what the field shows for the selected options. |
| `loading`<br>`bool` | `false` | Whether `options` are currently loading. Shows a spinner in the field and inside the options panel. |
| `optionsError`<br>`String?` | `null` | Shown inside the options panel when loading `options` failed. |
| `onRetry`<br>`FutureOr<void> Function()?` | `null` | Called from the retry button when `optionsError` is shown. |
| `onCleared`<br>`VoidCallback?` | `null` | Shows a button to choose nothing again, and is called when it is pressed. |
| `footer`<br>`Widget?` | `null` | Shown below the options, such as a `CMenuItem('Create new…')`. |
| `max`<br>`int?` | `null` | The most options that can be chosen. |
| `maxVisibleTags`<br>`int?` | `null` | How many selected options to show. The rest becomes a number. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on the page. |
| `presentation`<br>`CPresentation` | `CPresentation.adaptive` | Where the options show up. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `style`<br>`CSelectStyle?` | `null` | Changes the look of this select only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### COption

One thing to choose from, in a select, radio group, toggle group or autocomplete.

Creates an option.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | The text to show, search and read out. |
| `value`<br>`T` | **Required** | What this option stands for. |
| `description`<br>`String?` | `null` | Shown below the label, while choosing. |
| `leading`<br>`Widget?` | `null` | Shown before the label, such as an icon or flag. |
| `enabled`<br>`bool` | `true` | Whether this option can be chosen. |



### CPresentation

Where choices show up.

| Value | Meaning |
| --- | --- |
| `adaptive` | In a `sheet` on phones, and in a `menu` on larger screens. |
| `menu` | Next to the field. |
| `sheet` | In a bottom sheet. |


### CSelectStyle

The look of a `CSelect`.  `CFieldStyle` and `CMenuStyle` already apply to it. Use this to make selects different from other fields and menus.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `field`<br>`CFieldStyle?` | `null` | The field that opens the options. |
| `menu`<br>`CMenuStyle?` | `null` | The options. |
| `tag`<br>`CPartStyle?` | `null` | Each choice in the field of a `CSelect.multiple`. |
| `sheet`<br>`CSheetStyle?` | `null` | The sheet with the options, on a phone. |
| `searchField`<br>`CFieldStyle?` | `null` | The field to search in. |


