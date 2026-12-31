---
title: Alert
group: Feedback
order: 2
description: "Keep a message visible beside the content it concerns."
example: alert
demo: 0
---

## Usage

```dart
const CAlert(
  'Storage nearly full',
  description: 'Free up space to upload files.',
  color: .warning,
)
```

## Variants

Use `variant: .soft` or `variant: .outline` when an alert sits inside a [card](docs/card/):

```dart
const CAlert('Payment failed', variant: .soft, color: .danger)
const CAlert('Sync paused', variant: .outline, color: .warning)
```

## Explain the condition

Name the problem in the title and put the next step in `description`. `color` picks a fitting icon. Include the meaning in words so it survives without color.

## Offer a fix

Pass a button to `trailing` for an immediate remedy. Remove the alert when the underlying condition clears.

## API

<Api name="CAlert"/>

<Api name="CAlertVariant"/>

<Api name="CAlertStyle"/>
