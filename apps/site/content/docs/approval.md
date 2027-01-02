---
title: Approval
group: AI
order: 15
description: "Request explicit user confirmation for a proposed agent action and display the persisted decision."
example: approval
demo: 0
---

## Usage

Place `CApproval` standalone or inside a [CToolCall](docs/tool-call/) to ask for confirmation before your app runs a sensitive action.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildApproval({
  required CApprovalDecision? decision,
  required ValueChanged<CApprovalDecision>? onDecision,
}) => CApproval(
  'Share Q4 report externally?',
  description: 'Anyone with the link will be able to read it.',
  value: decision,
  onChanged: onDecision,
);
```

## Control the decision

`CApproval` is controlled by your app:

- Leave `value` as `null` while waiting to show the deny and approve buttons.
- Pass `onChanged: null` while saving to disable both buttons.
- Set `value` to `.approved` or `.denied` once saved to replace the buttons with a live-region status chip.

Pass `child` for extra details above the actions.

## API

<Api name="CApproval"/>

<Api name="CApprovalDecision"/>

<Api name="CCardStyle"/>
