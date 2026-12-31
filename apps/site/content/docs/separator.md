---
title: Separator
group: Display
order: 5
description: "Draw a line between neighboring sections of content."
example: separator
demo: 0
---

## Usage

```dart
const CSeparator()
```

## Add a word

```dart
const CSeparator(label: 'or')
```

## Set the direction

The default horizontal line fills the available width. For a vertical line, give its parent a finite height and set `axis: Axis.vertical`.

## Change the line

`CSeparatorStyle` has the color, the thickness and an indent. Add spacing around the line in its parent.

## API

<Api name="CSeparator"/>

<Api name="CSeparatorStyle"/>
