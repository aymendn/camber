---
title: Badge
group: Display
order: 6
description: "Attach a count or status dot to an existing widget."
example: badge
demo: 0
---

## Usage

```dart
CBadge(
  count: unread,
  semanticLabel: '$unread unread messages',
  child: inboxIcon,
)
```

## Choose a dot, a count or a word

Omit `count` for a dot, or set `label: 'New'` for a word. Use `visible` to hide it. A count of zero or less hides the badge automatically.

## Limit the width

Counts above `maxCount` display a plus sign. The default spoken count stays exact. Use `semanticLabel` for a localized description.

## Place it

`offset` moves the badge from its corner. Without a `child`, it stands alone, for example at the end of a row. A count of zero is hidden unless `showZero` is true.

## API

<Api name="CBadge"/>

<Api name="CBadgeStyle"/>
