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

## Explain the condition

Name the problem in the title and put the next step in `description`. `color` picks a fitting icon. Include the meaning in words so it survives without color.

## Offer a fix

Pass a button to `trailing` for an immediate remedy. Remove the alert when the underlying condition clears.

## API

<Api name="CAlert"/>

<Api name="CAlertStyle"/>
