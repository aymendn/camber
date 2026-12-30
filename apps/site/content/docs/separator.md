---
title: Separator
group: Display
order: 5
description: "Draw a line between neighboring sections of content."
example: showcase
demo: 0
---

## Usage

```dart
const CSeparator()
```

## Set the direction

The default horizontal line fills the available width. For a vertical line, give its parent a finite height and set `axis: Axis.vertical`.

## Match the surface

The line uses `theme.colors.separator` by default. Pass `color` for a local override. Add spacing around the line in its parent.

## API

<Api name="CSeparator"/>
