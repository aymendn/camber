---
title: Async view
group: Feedback
order: 7
description: "Switch cleanly between loading, error, empty and content."
example: async-view
demo: 0
---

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

Pass `skeleton` to wrap your placeholders in a [skeleton group](docs/skeleton/), or omit it for a centered [spinner](docs/spinner/).

When `error` is non-null, `CAsyncView` renders a [CEmpty](docs/empty/) with an alert icon and a retry button when `onRetry` is provided. Return a future from `onRetry` to show progress on the button. Pass `errorBuilder` to replace the error view.

## API

<Api name="CAsyncView"/>

<Api name="CAsyncViewStyle"/>
