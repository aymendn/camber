# Loading overlay

Block interaction with a screen or card while work runs.

## Usage

```dart
CLoadingOverlay(
  loading: saving,
  label: 'Saving changes…',
  child: form,
)
```

## Keep the blocked tree quiet

While `loading` is true, `CLoadingOverlay` ignores taps on `child`, removes keyboard focus from inside it, and announces `semanticLabel` or `label` to screen readers instead of the blocked content.

## Customize the indicator

Pass `indicator` to replace the default spinner and label, or `style` to change the barrier tint, panel or blur.

## API

### CLoadingOverlay

Blocks interaction with `child` while an operation runs.

Creates a loading overlay.

| Parameter | Default | Description |
| --- | --- | --- |
| `loading`<br>`bool` | **Required** | Whether the overlay is shown and blocking interaction. |
| `child`<br>`Widget` | **Required** | The content behind the overlay. |
| `label`<br>`String?` | `null` | A short message shown next to the spinner. |
| `indicator`<br>`Widget?` | `null` | Replaces the default spinner and label. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers while `loading`. Defaults to `label` or `CLabels.loading`. |
| `style`<br>`CLoadingOverlayStyle?` | `null` | Changes the look of this overlay only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CLoadingOverlayStyle

The look of a `CLoadingOverlay`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `barrier`<br>`CColor?` | `null` | The tint drawn over the blocked content. |
| `panel`<br>`CPartStyle?` | `null` | The box around the spinner and optional label. |
| `blur`<br>`double?` | `null` | Blur applied to the blocked content, in logical pixels. Zero turns blur off. |


