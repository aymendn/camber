# Tool call

Show an agent tool's live status in a collapsible disclosure for inputs, results, errors or approvals.

## Usage

Place `CToolCall` in an assistant [CMessage](message.md) to keep tool inputs, results, errors or a [CApproval](approval.md) collapsible. Give each call a stable `Key` when items can reorder.

```dart
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildToolCall({
  required CToolStatus status,
  required String output,
}) => CToolCall(
  'Search workspace',
  key: const ValueKey('search-workspace'),
  status: status,
  child: CCodeBlock(output, language: 'json'),
);
```

## Show status

`CToolCall` wraps a bordered [CAccordion](accordion.md) with a spinner while `.running`, a check when `.completed`, a cross when `.failed` and a dot for the other states. Status changes are announced to screen readers.

Pass `statusLabel` to localize the status text, or `initiallyOpen: true` when details should start expanded.

To open the details yourself, such as when the tool needs approval, pass `open` and store what `onChanged` reports.

## API

### CToolCall

A tool's current status and expandable, app-supplied details.  The app runs the tool and decides which inputs and results to display. Give each call a stable key when reordering a conversation.

Creates a tool disclosure.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | A short name for the operation. |
| `status`<br>`CToolStatus` | **Required** | Current state, supplied by the app. |
| `child`<br>`Widget` | **Required** | Details such as arguments, a result, an error or a `CApproval`. |
| `statusLabel`<br>`String?` | `null` | Localized status text. Defaults to the English name of `status`. |
| `initiallyOpen`<br>`bool` | `false` | Whether to show details on first build. |
| `open`<br>`bool?` | `null` | Whether the details are shown. With it, store what `onChanged` reports. |
| `onChanged`<br>`ValueChanged<bool>?` | `null` | Called when the header is pressed to open or close it. |
| `style`<br>`CAccordionStyle?` | `null` | Overrides for the disclosure. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CToolStatus

The state reported by the app for a `CToolCall`.

| Value | Meaning |
| --- | --- |
| `pending` | Waiting to start. |
| `approvalRequired` | Waiting for the user to decide. |
| `running` | Work is in progress. |
| `completed` | The tool returned a result. |
| `failed` | The tool returned an error. |
| `cancelled` | The call stopped before completion. |


### CAccordionStyle

The look of a `CAccordion`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `group`<br>`CPartStyle?` | `null` | The box around all items. |
| `header`<br>`CPartStyle?` | `null` | The title of each item. |
| `content`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. It lines up with the title by default. |
| `separator`<br>`CColor?` | `null` | The lines between items. Use `CColor.transparent` to remove them. |
| `text`<br>`TextStyle?` | `null` | The font of plain text in the content. |
| `variants`<br>`Map<CAccordionVariant, CAccordionStyle>?` | `null` | More changes for one variant. |


