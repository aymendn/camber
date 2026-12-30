---
title: Spinner
group: Feedback
order: 4
description: "Show that work is in progress when the remaining time is unknown."
example: loading
demo: 0
---

## Usage

```dart
const CSpinner(
  size: .sm,
  semanticLabel: 'Uploading file',
)
```

## Explain the wait

Use `semanticLabel` to name the operation. For a button submission, use [button loading](docs/button/) so the action stays disabled while waiting.

## Match surrounding icons

The spinner inherits the icon color unless you pass `color`. Remove it when the operation finishes, including on failure.

## API

<Api name="CSpinner"/>
