# Async view

Switch cleanly between loading, error, empty and content.

## Usage

```dart
CAsyncView(
  loading: loading,
  error: error,
  onRetry: reload,
  empty: orders.isEmpty ? const CEmpty('No orders yet') : null,
  skeleton: const OrdersSkeleton(),
  child: OrderList(orders),
)
```

## Precedence

States resolve in order: `loading`, then `error`, then `empty`, then `child`. Outgoing states stop catching taps, focus and screen reader traversal while transitioning out.

## Keep old content while refreshing

Pass `refreshing: true` to leave `child` on screen and usable, with a thin bar above it, while newer content loads. Use `childBuilder` instead of `child` when the content can only be built once it is there.

## Loading and errors

Pass `skeleton` to wrap your placeholders in a [skeleton group](skeleton.md), or omit it for a centered [spinner](spinner.md).

When `error` is non-null, `CAsyncView` renders a [CEmpty](empty.md) with an alert icon and a retry button when `onRetry` is provided. Return a future from `onRetry` to show progress on the button. Pass `errorBuilder` to replace the error view.

## API

### CAsyncView

Shows loading, error, empty or loaded content without coupling to a state management package.

Creates an async view.

| Parameter | Default | Description |
| --- | --- | --- |
| `loading`<br>`bool` | `false` | Whether data is loading. Shows `skeleton` inside a `CSkeletonGroup`, or a centered `CSpinner`. |
| `refreshing`<br>`bool` | `false` | Whether newer data is on its way. Keeps the current state, with a thin bar above it. Ignored while `loading` is true. |
| `error`<br>`String?` | `null` | What went wrong when loading failed. Ignored while `loading` is true. |
| `onRetry`<br>`FutureOr<void> Function()?` | `null` | Retries loading from the default error view or `errorBuilder`. Returning a future shows progress on the retry button automatically. |
| `empty`<br>`Widget?` | `null` | Shown when there is nothing to display. Ignored while `loading` is true or `error` is set. |
| `skeleton`<br>`Widget?` | `null` | Placeholder layout shown while `loading` is true, wrapped in a `CSkeletonGroup` so all placeholders animate in phase. |
| `errorBuilder`<br>`Widget Function(BuildContext context, String error, FutureOr<void> Function()? retry)?` | `null` | Replaces the default error view when `error` is non-null. |
| `child`<br>`Widget?` | `null` | The loaded content. |
| `childBuilder`<br>`WidgetBuilder?` | `null` | Builds the loaded content, only once there is some. Use it instead of `child` when building needs the data. |
| `style`<br>`CAsyncViewStyle?` | `null` | Changes the look of this view only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAsyncViewStyle

The look of a `CAsyncView`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `spinner`<br>`CSpinnerStyle?` | `null` | The spinner, when there is no skeleton. |
| `error`<br>`CEmptyStyle?` | `null` | The default error message. |
| `progress`<br>`CProgressStyle?` | `null` | The bar above the content while it refreshes. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the spinner. |


