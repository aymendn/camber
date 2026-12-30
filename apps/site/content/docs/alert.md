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
  color: .warning,
  title: Text('Storage nearly full'),
  description: Text('Free up space to upload files.'),
)
```

## Explain the condition

Name the problem in `title` and put the next step in `description`. Include the meaning in words so it survives without color.

## Offer a fix

Pass a button to `action` for an immediate remedy. Remove the alert when the underlying condition clears.

## API

<Api name="CAlert"/>

<Api name="CColor"/>

<Api name="CAlertStyle"/>
