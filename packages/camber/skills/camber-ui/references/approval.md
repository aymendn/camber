# Approval

Request explicit user confirmation for a proposed agent action and display the persisted decision.

## Usage

Place `CApproval` standalone or inside a [CToolCall](tool-call.md) to ask for confirmation before your app runs a sensitive action.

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

### CApproval

A controlled permission request. The app records and acts on the decision.  Keep `value` null while awaiting a decision. Set `onChanged` to null while saving to disable both buttons. A non-null `value` replaces the buttons.

Creates a permission request.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | The question to ask. |
| `onChanged`<br>`ValueChanged<CApprovalDecision>?` | **Required** | Reports a choice without changing `value` or executing an action. |
| `value`<br>`CApprovalDecision?` | `null` | The saved decision, or null while pending. |
| `description`<br>`String?` | `null` | Information about the consequences of granting permission. |
| `child`<br>`Widget?` | `null` | Additional details above the actions. |
| `approveLabel`<br>`String` | `'Approve'` | Text for granting permission. |
| `denyLabel`<br>`String` | `'Deny'` | Text for refusing permission. |
| `approvedLabel`<br>`String` | `'Approved'` | Confirmation after approval. |
| `deniedLabel`<br>`String` | `'Denied'` | Confirmation after denial. |
| `style`<br>`CCardStyle?` | `null` | Overrides for the request card. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CApprovalDecision

A decision made in response to a `CApproval`.

| Value | Meaning |
| --- | --- |
| `approved` | Permit the proposed action. |
| `denied` | Decline the proposed action. |


### CCardStyle

The look of a `CCard`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | Text and icons. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `shadow`<br>`CShadow?` | `null` | The elevation. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.lg` by default. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. |
| `title`<br>`TextStyle?` | `null` | The font of the title. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |
| `hovered`<br>`CStateStyle?` | `null` | While a mouse is over it, if it can be pressed. |
| `focused`<br>`CStateStyle?` | `null` | While it has the keyboard focus. |
| `pressed`<br>`CStateStyle?` | `null` | While it is held down. |
| `selected`<br>`CStateStyle?` | `null` | While it is chosen. |
| `disabled`<br>`CStateStyle?` | `null` | While it can't be pressed. |
| `variants`<br>`Map<CCardVariant, CCardStyle>?` | `null` | More changes for one variant. |


