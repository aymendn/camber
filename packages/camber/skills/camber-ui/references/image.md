# Image

Show rounded images with skeleton loading, fallback handling and a full-screen viewer.

## Usage

```dart
CImage(
  NetworkImage(url),
  aspectRatio: 16 / 9,
  radius: .lg,
  semanticLabel: 'Studio interior',
)
```

Pass any Flutter `ImageProvider`, including `NetworkImage`, `AssetImage`, `MemoryImage` or a cached provider from another package. While loading, `CImage` shows a shimmering [CSkeleton](skeleton.md) and fades in once ready. If the image is null or fails to load, it shows a subtle fallback surface.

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

### CImage

Shows an image with rounded corners, a loading skeleton, a smooth fade-in and a fallback when it is missing or fails to load.

Creates an image. If `image` is null, `fallback` is shown.

| Parameter | Default | Description |
| --- | --- | --- |
| `image`<br>`ImageProvider?` | **Required** | The picture to display, or null to show `fallback`. |
| `width`<br>`double?` | `null` | Fixed width, in logical pixels. |
| `height`<br>`double?` | `null` | Fixed height, in logical pixels. |
| `aspectRatio`<br>`double?` | `null` | Width divided by height. |
| `fit`<br>`BoxFit` | `BoxFit.cover` | How the picture fills its box. |
| `gaplessPlayback`<br>`bool` | `false` | Whether to keep the old picture until a new one is there. |
| `radius`<br>`CRadius?` | `null` | Overrides the corners in `style`. |
| `heroTag`<br>`Object?` | `null` | Connects this image to a `CImageViewer` with the same tag. |
| `onPressed`<br>`VoidCallback?` | `null` | Called when the image is tapped. |
| `skeleton`<br>`Widget?` | `null` | Shown while the image is loading. A shimmering `CSkeleton` by default. |
| `fallback`<br>`Widget?` | `null` | Shown when `image` is null or fails to load. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. |
| `style`<br>`CImageStyle?` | `null` | Changes the look of this image only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CImage.network

A picture from the internet.

| Parameter | Default | Description |
| --- | --- | --- |
| `url`<br>`String` | **Required** |  |
| `headers`<br>`Map<String, String>?` | `null` |  |
| `scale`<br>`double` | `1` |  |
| `width`<br>`double?` | `null` | Fixed width, in logical pixels. |
| `height`<br>`double?` | `null` | Fixed height, in logical pixels. |
| `aspectRatio`<br>`double?` | `null` | Width divided by height. |
| `fit`<br>`BoxFit` | `BoxFit.cover` | How the picture fills its box. |
| `gaplessPlayback`<br>`bool` | `false` | Whether to keep the old picture until a new one is there. |
| `radius`<br>`CRadius?` | `null` | Overrides the corners in `style`. |
| `heroTag`<br>`Object?` | `null` | Connects this image to a `CImageViewer` with the same tag. |
| `onPressed`<br>`VoidCallback?` | `null` | Called when the image is tapped. |
| `skeleton`<br>`Widget?` | `null` | Shown while the image is loading. A shimmering `CSkeleton` by default. |
| `fallback`<br>`Widget?` | `null` | Shown when `image` is null or fails to load. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. |
| `style`<br>`CImageStyle?` | `null` | Changes the look of this image only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CImage.asset

A picture that comes with the app.

| Parameter | Default | Description |
| --- | --- | --- |
| `name`<br>`String` | **Required** |  |
| `bundle`<br>`AssetBundle?` | `null` |  |
| `package`<br>`String?` | `null` |  |
| `width`<br>`double?` | `null` | Fixed width, in logical pixels. |
| `height`<br>`double?` | `null` | Fixed height, in logical pixels. |
| `aspectRatio`<br>`double?` | `null` | Width divided by height. |
| `fit`<br>`BoxFit` | `BoxFit.cover` | How the picture fills its box. |
| `gaplessPlayback`<br>`bool` | `false` | Whether to keep the old picture until a new one is there. |
| `radius`<br>`CRadius?` | `null` | Overrides the corners in `style`. |
| `heroTag`<br>`Object?` | `null` | Connects this image to a `CImageViewer` with the same tag. |
| `onPressed`<br>`VoidCallback?` | `null` | Called when the image is tapped. |
| `skeleton`<br>`Widget?` | `null` | Shown while the image is loading. A shimmering `CSkeleton` by default. |
| `fallback`<br>`Widget?` | `null` | Shown when `image` is null or fails to load. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. |
| `style`<br>`CImageStyle?` | `null` | Changes the look of this image only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CImage.memory

A picture from bytes, such as one that was just taken.

| Parameter | Default | Description |
| --- | --- | --- |
| `bytes`<br>`Uint8List` | **Required** |  |
| `scale`<br>`double` | `1` |  |
| `width`<br>`double?` | `null` | Fixed width, in logical pixels. |
| `height`<br>`double?` | `null` | Fixed height, in logical pixels. |
| `aspectRatio`<br>`double?` | `null` | Width divided by height. |
| `fit`<br>`BoxFit` | `BoxFit.cover` | How the picture fills its box. |
| `gaplessPlayback`<br>`bool` | `false` | Whether to keep the old picture until a new one is there. |
| `radius`<br>`CRadius?` | `null` | Overrides the corners in `style`. |
| `heroTag`<br>`Object?` | `null` | Connects this image to a `CImageViewer` with the same tag. |
| `onPressed`<br>`VoidCallback?` | `null` | Called when the image is tapped. |
| `skeleton`<br>`Widget?` | `null` | Shown while the image is loading. A shimmering `CSkeleton` by default. |
| `fallback`<br>`Widget?` | `null` | Shown when `image` is null or fails to load. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. |
| `style`<br>`CImageStyle?` | `null` | Changes the look of this image only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CImageStyle

The look of a `CImage`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `background`<br>`CColor?` | `null` | The fill behind the image, and of the fallback. |
| `foreground`<br>`CColor?` | `null` | The color of the fallback icon. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `shadow`<br>`CShadow?` | `null` | The elevation. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.md` by default. |



### CImageViewer

A full-screen viewer for one or more images, with pinch and double-tap zoom, drag-to-dismiss, Hero transitions and a thumbnail strip.

Creates a viewer. Open it full-screen with `show`.

| Parameter | Default | Description |
| --- | --- | --- |
| `images`<br>`List<ImageProvider>` | **Required** | The images to view. |
| `initialIndex`<br>`int` | `0` | The image to start on. |
| `heroTags`<br>`List<Object?>?` | `null` | Optional Hero tags matching `images`, for smooth open and close flights. |
| `captions`<br>`List<String?>?` | `null` | Optional captions matching `images`. |
| `thumbnails`<br>`bool` | `true` | Whether to show the thumbnail strip when there is more than one image. |
| `onChanged`<br>`ValueChanged<int>?` | `null` | Called with the index of the image that came into view. |
| `onClosed`<br>`VoidCallback?` | `null` | Called when the user closes the viewer. |
| `style`<br>`CImageViewerStyle?` | `null` | Changes the look of this viewer only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CImageViewerStyle

The look of a `CImageViewer`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `backdrop`<br>`CColor?` | `null` | The color behind the image. |
| `foreground`<br>`CColor?` | `null` | The color of the counter, caption and controls. |
| `thumbnailRadius`<br>`CRadius?` | `null` | The corners of each thumbnail in the strip. |


