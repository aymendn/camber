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

<Api name="CLoadingOverlay"/>

<Api name="CLoadingOverlayStyle"/>
