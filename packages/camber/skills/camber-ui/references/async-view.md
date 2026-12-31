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
| `error`<br>`String?` | `null` | What went wrong when loading failed. Ignored while `loading` is true. |
| `onRetry`<br>`FutureOr<void> Function()?` | `null` | Retries loading from the default error view or `errorBuilder`. Returning a future shows progress on the retry button automatically. |
| `empty`<br>`Widget?` | `null` | Shown when there is nothing to display. Ignored while `loading` is true or `error` is set. |
| `skeleton`<br>`Widget?` | `null` | Placeholder layout shown while `loading` is true, wrapped in a `CSkeletonGroup` so all placeholders animate in phase. |
| `errorBuilder`<br>`Widget Function(BuildContext context, String error, FutureOr<void> Function()? retry)?` | `null` | Replaces the default error view when `error` is non-null. |
| `child`<br>`Widget?` | `null` | The loaded content. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


