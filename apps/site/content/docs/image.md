---
title: Image
group: Display
order: 14
description: "Show rounded images with skeleton loading, fallback handling and a full-screen viewer."
example: image
demo: 0
---

## Usage

```dart
CImage(
  NetworkImage(url),
  aspectRatio: 16 / 9,
  radius: .lg,
  semanticLabel: 'Studio interior',
)
```

Pass any Flutter `ImageProvider`, including `NetworkImage`, `AssetImage`, `MemoryImage` or a cached provider from another package. While loading, `CImage` shows a shimmering [CSkeleton](docs/skeleton/) and fades in once ready. If the image is null or fails to load, it shows a subtle fallback surface.

## Full-screen viewer

Connect `CImage` to `CImageViewer.show` with matching `heroTag` values for a smooth zoomable lightbox with pinch and double-tap zoom, drag-to-dismiss, keyboard arrows and a thumbnail strip.

```dart
CImage(
  photos[index],
  aspectRatio: 4 / 3,
  heroTag: photos[index],
  onPressed: () => CImageViewer.show(
    context,
    images: photos,
    initialIndex: index,
    heroTags: photos,
  ),
)
```

## Load it from anywhere

`CImage.network`, `CImage.asset` and `CImage.memory` make the image for you. Set `gaplessPlayback: true` to keep the old picture until a new one is ready.

## API

<Api name="CImage"/>

<Api name="CImageStyle"/>

<Api name="CImageViewer"/>

<Api name="CImageViewerStyle"/>
