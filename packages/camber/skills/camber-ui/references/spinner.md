# Spinner

Show that work is in progress when the remaining time is unknown.

## Usage

```dart
const CSpinner(
  size: .sm,
  semanticLabel: 'Uploading file',
)
```

## Explain the wait

Use `semanticLabel` to name the operation. For a button submission, use [button loading](button.md) so the action stays disabled while waiting.

Or show it with `label`:

```dart
const CSpinner(variant: .dots, label: 'Loading orders')
```

## Choose a shape

`variant` is `.arc`, `.ring`, `.dots`, `.bars`, `.pulse` or `.dualRing`. To use one everywhere, put `CSpinnerStyle(variant: .ring)` in the `styles` of the theme.

## Match surrounding icons

The spinner inherits the icon color unless you pass `color`. Remove it when the operation finishes, including on failure.

## API

### CSpinner

Shows that something is going on, for a short wait.

Creates a spinner.

| Parameter | Default | Description |
| --- | --- | --- |
| `size`<br>`CSize` | `CSize.md` | 16, 24 or 32 across. |
| `variant`<br>`CSpinnerVariant?` | `null` | The shape. The theme decides by default, or else it is an arc. |
| `color`<br>`CColor?` | `null` | Overrides the ambient icon color. |
| `label`<br>`String?` | `null` | Shown next to it. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. Defaults to `label` or `CLabels.loading`. |
| `style`<br>`CSpinnerStyle?` | `null` | Changes the look of this spinner only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSpinnerStyle

The look of a `CSpinner`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `variant`<br>`CSpinnerVariant?` | `null` | The shape. |
| `color`<br>`CColor?` | `null` | The moving part. The color of the icons around it by default. |
| `track`<br>`CColor?` | `null` | The circle behind a `CSpinnerVariant.ring`. A faded `color` by default. |
| `size`<br>`double?` | `null` | The width and height. |
| `strokeWidth`<br>`double?` | `null` | The width of the lines. A part of `size` by default. |
| `duration`<br>`Duration?` | `null` | How long one round takes. |
| `gap`<br>`double?` | `null` | The space before the label. |
| `text`<br>`TextStyle?` | `null` | The font of the label. |
| `sizes`<br>`Map<CSize, CSpinnerStyle>?` | `null` | More changes for one size. |


