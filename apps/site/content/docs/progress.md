---
title: Progress
group: Feedback
order: 5
description: "Show how much work is complete as a bar or a ring."
example: progress
demo: 0
---

## Usage

```dart
const CProgress(value: .6, label: 'Uploading', valueText: '3 of 5 files')
```

## Represent unknown progress

Use a fraction from zero to one. Pass `null` while the total is unknown and switch to a fraction once you can measure it.

A bar fills the width it is given, and is 200 wide where there is no limit, such as in a `Row`.

## Use a ring

`CProgress.circle` accepts a central `child`. Give it a `semanticLabel` that identifies the task even when there is no visible label.

## API

<Api name="CProgress"/>

<Api name="CProgressStyle"/>
