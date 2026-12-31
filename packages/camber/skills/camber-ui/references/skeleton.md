# Skeleton

Reserve the shape of content while it loads.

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

### CSkeletonGroup

Coordinates the shimmer and loading state of descendant `CSkeleton`s.

Creates a skeleton group.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The subtree containing one or more `CSkeleton`s. |
| `loading`<br>`bool` | `true` | Whether descendant `CSkeleton`s without an explicit `loading` show placeholders. |
| `semanticLabel`<br>`String?` | `null` | Read once for the whole group while `loading`. Defaults to `CLabels.loading`. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSkeleton

A shimmering placeholder while content loads.  Give it a size, or wrap the real content and switch `loading` off:

Creates a placeholder.

| Parameter | Default | Description |
| --- | --- | --- |
| `width`<br>`double?` | `null` | The width. Defaults to the size of `child`. |
| `height`<br>`double?` | `null` | The height. Defaults to the size of `child`. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.sm` by default. |
| `loading`<br>`bool?` | `null` | Whether to show the placeholder instead of `child`. Inherits from a surrounding `CSkeletonGroup`, or defaults to true. |
| `child`<br>`Widget?` | `null` | The real content. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


