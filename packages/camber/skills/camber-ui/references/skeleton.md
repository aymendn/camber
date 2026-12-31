# Skeleton

Reserve the shape of content while it loads.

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

### CSkeleton

A shimmering placeholder while content loads.  Give it a size, or wrap the real content and switch `loading` off:

Creates a placeholder.

| Parameter | Default | Description |
| --- | --- | --- |
| `width`<br>`double?` | `null` | The width. Defaults to the size of `child`. |
| `height`<br>`double?` | `null` | The height. Defaults to the size of `child`. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.sm` by default. |
| `loading`<br>`bool` | `true` | Whether to show the placeholder instead of `child`. |
| `child`<br>`Widget?` | `null` | The real content. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


