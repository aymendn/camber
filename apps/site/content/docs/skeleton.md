---
title: Skeleton
group: Feedback
order: 3
description: "Reserve the shape of content while it loads."
example: loading
demo: 1
---

## Usage

```dart
CSkeleton(
  loading: fetching,
  child: Text(title),
)
```

## Keep the layout stable

Wrap a child that already has the final dimensions. Set `loading` to false when the content is ready.

## Reserve a fixed area

Without a child, provide `width` and `height`. Use `radius` to match the loaded surface and announce loading once for the whole region.

## API

<Api name="CSkeleton"/>
