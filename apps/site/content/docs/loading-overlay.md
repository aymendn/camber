---
title: Loading overlay
group: Feedback
order: 8
description: "Block interaction with a screen or card while work runs."
example: loading
demo: 2
---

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

<Api name="CLoadingOverlay"/>

<Api name="CLoadingOverlayStyle"/>
