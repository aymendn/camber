# Chip group

Choose one or several options with chips, wrapped or on a scrolling row.

## Single choice

```dart
CChipGroup(
  label: 'Category',
  value: category,
  onChanged: (value) => setState(() => category = value),
  options: const [
    COption('All', value: 'all'),
    COption('Design', value: 'design'),
    COption('Code', value: 'code'),
  ],
)
```

Pass `onCleared` to let tapping the active chip clear the selection.

## Multiple choices

```dart
CChipGroup.multiple(
  label: 'Topics',
  value: topics,
  max: 3,
  validator: CValidators.required('Pick at least one'),
  onChanged: (next) => setState(() => topics = next),
  options: options,
)
```

When `max` is reached, unselected chips dim and stop responding while chosen ones can still be deselected. Both constructors validate inside a [CForm](form.md).

## Layout and async states

Use `layout: .scroll` for a single horizontal filter bar with automatic edge fades via [CScrollShadow](scaffold.md). Set `loading: true` to show a [CSkeletonGroup](skeleton.md) placeholder, or pass `optionsError` and `onRetry` for an inline retry action.

## API

### CChipGroup

A group of filter or choice chips, with single or multiple selection, wrapping or horizontal scrolling, loading skeletons and form validation.

Creates a single-choice chip group. Disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T?` | **Required** | The chosen option, or null for none. |
| `onChanged`<br>`ValueChanged<T>?` | **Required** | Called with the newly chosen option. |
| `options`<br>`List<COption<T>>` | **Required** | What to choose from. |
| `onCleared`<br>`VoidCallback?` | `null` | Called when the user presses the already-selected chip to clear it. |
| `label`<br>`String?` | `null` | Shown above the chips. |
| `description`<br>`String?` | `null` | Shown below the chips, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the current choice. |
| `validator`<br>`FormFieldValidator<T>?` | `null` | Returns what is wrong with the choice, or null. See `CValidators`. |
| `variant`<br>`CVariant` | `CVariant.soft` | How much each chip stands out. |
| `color`<br>`CColor?` | `null` | The accent of chosen chips. The theme accent by default. |
| `size`<br>`CSize` | `CSize.md` | The size of each chip. |
| `layout`<br>`CChipGroupLayout` | `CChipGroupLayout.wrap` | Whether chips wrap across lines or scroll on a single row. |
| `loading`<br>`bool` | `false` | Shows loading placeholders in place of the chips. |
| `optionsError`<br>`String?` | `null` | Shown with a retry button when loading the `options` failed. |
| `onRetry`<br>`FutureOr<void> Function()?` | `null` | Called when the user presses retry after `optionsError`. |
| `semanticLabel`<br>`String?` | `null` | Names the group for screen readers. |
| `style`<br>`CChipGroupStyle?` | `null` | Changes the look of this group only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CChipGroup.multiple

Creates a multi-choice chip group, up to `max` selections.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`Set<T>` | **Required** |  |
| `onChanged`<br>`ValueChanged<Set<T>>?` | **Required** |  |
| `options`<br>`List<COption<T>>` | **Required** | What to choose from. |
| `max`<br>`int?` | `null` | The most options that can be chosen in `CChipGroup.multiple`. |
| `label`<br>`String?` | `null` | Shown above the chips. |
| `description`<br>`String?` | `null` | Shown below the chips, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the current choice. |
| `validator`<br>`FormFieldValidator<Set<T>>?` | `null` |  |
| `variant`<br>`CVariant` | `CVariant.soft` | How much each chip stands out. |
| `color`<br>`CColor?` | `null` | The accent of chosen chips. The theme accent by default. |
| `size`<br>`CSize` | `CSize.md` | The size of each chip. |
| `layout`<br>`CChipGroupLayout` | `CChipGroupLayout.wrap` | Whether chips wrap across lines or scroll on a single row. |
| `loading`<br>`bool` | `false` | Shows loading placeholders in place of the chips. |
| `optionsError`<br>`String?` | `null` | Shown with a retry button when loading the `options` failed. |
| `onRetry`<br>`FutureOr<void> Function()?` | `null` | Called when the user presses retry after `optionsError`. |
| `semanticLabel`<br>`String?` | `null` | Names the group for screen readers. |
| `style`<br>`CChipGroupStyle?` | `null` | Changes the look of this group only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CChipGroupLayout

How the chips in a `CChipGroup` are laid out.

| Value | Meaning |
| --- | --- |
| `wrap` | Flows onto new lines when there is no more room. |
| `scroll` | Stays on one scrolling row, with faded edges when more chips are off screen. |


### CChipGroupStyle

The look of a `CChipGroup`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `chip`<br>`CChipStyle?` | `null` | Applied to every chip in the group. |
| `gap`<br>`double?` | `null` | The space between chips. |


