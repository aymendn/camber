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

## Match surrounding icons

The spinner inherits the icon color unless you pass `color`. Remove it when the operation finishes, including on failure.

## API

### CSpinner

A rotating loading indicator in the ambient icon color.

Creates a spinner.

| Parameter | Default | Description |
| --- | --- | --- |
| `size`<br>`CSize` | `CSize.md` | 16, 24 or 32 across. |
| `color`<br>`CColor?` | `null` | Overrides the ambient icon color. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


