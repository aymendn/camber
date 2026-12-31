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
CSkeletonGroup(
  loading: fetching,
  child: Column(
    children: [
      CSkeleton(child: Text(title)),
      CSkeleton(child: Text(subtitle)),
    ],
  ),
)
```

## Keep the layout stable

Wrap a child that already has the final dimensions. Inside a `CSkeletonGroup`, every placeholder shares one shimmer animation, inherits `loading` automatically, and announces loading once for the whole region.

## Reserve a fixed area

For a single placeholder outside a group, pass `loading` directly or provide `width` and `height`. Use `radius` to match the loaded surface.

## API

<Api name="CSkeletonGroup"/>

<Api name="CSkeleton"/>
