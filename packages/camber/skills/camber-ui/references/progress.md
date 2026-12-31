# Progress

Show how much work is complete as a bar or a ring.

## Usage

```dart
const CProgress(value: .6, label: 'Uploading', valueText: '3 of 5 files')
```

## Represent unknown progress

Use a fraction from zero to one. Pass `null` while the total is unknown and switch to a fraction once you can measure it.

A bar fills the width it is given, and is 200 wide where there is no limit, such as in a `Row`.

## Use a ring

`CProgress.circle` accepts a central `child`. Give it a `semanticLabel` that identifies the task even when there is no visible label.

## API

### CProgress

Shows how much of a task is done. Pass null while the total is unknown. Use CSpinner for a short wait with no progress to report.

Creates a horizontal bar.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`double?` | **Required** | The fraction complete, or null while unknown. |
| `label`<br>`String?` | `null` | Shown above the start of the bar. |
| `valueText`<br>`String?` | `null` | Shown above the end and announced alongside the label. |
| `color`<br>`CColor?` | `null` | The color of the fill. The accent by default. `CColor.neutral` uses the text color, because the track is gray already. |
| `size`<br>`CSize` | `CSize.md` | Sets the thickness and circle diameter. |
| `style`<br>`CProgressStyle?` | `null` | Changes the look of this indicator. |
| `semanticLabel`<br>`String?` | `null` | Read in place of `label` by screen readers. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CProgress.circle

Creates a ring with an optional centered `child`.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`double?` | **Required** | The fraction complete, or null while unknown. |
| `child`<br>`Widget?` | `null` | An icon or short text inside the ring. |
| `color`<br>`CColor?` | `null` | The color of the fill. The accent by default. `CColor.neutral` uses the text color, because the track is gray already. |
| `size`<br>`CSize` | `CSize.md` | Sets the thickness and circle diameter. |
| `style`<br>`CProgressStyle?` | `null` | Changes the look of this indicator. |
| `semanticLabel`<br>`String?` | `null` | Read in place of `label` by screen readers. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CProgressStyle

The look of a `CProgress` bar or circle.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `track`<br>`CPartStyle?` | `null` | The empty part. |
| `fill`<br>`CPartStyle?` | `null` | The completed part. |
| `thickness`<br>`double?` | `null` | The bar height or ring width. |
| `diameter`<br>`double?` | `null` | The outer diameter of a circle. |
| `sizes`<br>`Map<CSize, CProgressStyle>?` | `null` | More changes for one size. |


