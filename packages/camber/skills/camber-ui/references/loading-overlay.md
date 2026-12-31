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

Pass `indicator` to replace the default spinner and label, or `style` to change the barrier tint, panel or blur. An indicator can have buttons of its own:

```dart
CLoadingOverlay(
  loading: uploading,
  delay: const Duration(milliseconds: 200),
  radius: .lg,
  indicator: CButton('Cancel', onPressed: cancel),
  child: card,
)
```

`radius` cuts the tint and blur to the corners of what is behind. `delay` waits before showing the overlay, so that fast work doesn't flicker.

## API

### CLoadingOverlay

Blocks interaction with `child` while an operation runs.

Creates a loading overlay.

| Parameter | Default | Description |
| --- | --- | --- |
| `loading`<br>`bool` | **Required** | Whether the overlay is shown and blocking interaction. |
| `child`<br>`Widget` | **Required** | The content behind the overlay. |
| `label`<br>`String?` | `null` | A short message shown next to the spinner. |
| `indicator`<br>`Widget?` | `null` | Replaces the default spinner and label. It can be used, so it is the place for a button that cancels. |
| `radius`<br>`CRadius?` | `null` | The corners of the overlay. Match the corners of `child`, such as `CRadius.lg` for a card. |
| `delay`<br>`Duration` | `Duration.zero` | How long to wait before showing the overlay, so that quick work doesn't flash. `child` is blocked right away. |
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
| `radius`<br>`CRadius?` | `null` | The corners of the tint and the blur. Match the content behind. |


