---
title: Chip
group: Display
order: 4
description: "Mark a status, filter a list, or show something people picked."
example: chip
demo: 0
---

## Usage

```dart
const CChip('Paid', color: .success)
```

## Filter a list

With `onPressed`, a chip is a button. `selected` turns it into a filter that is on or off.

```dart
CChip('Unread', selected: unread, onPressed: toggleUnread)
```

## Let people remove it

```dart
CChip('ana@example.com', onRemoved: removeAna)
```

## Arrange several chips

Use a `Wrap` with spacing so they can flow to another line. Choose `size: .sm` for a dense row and keep the meaning in the text.

## Turn it off

`enabled: false` fades a chip and ignores presses. `semanticLabel` replaces what screen readers say when the label alone is too short.

## API

<Api name="CChip"/>

<Api name="CChipStyle"/>
