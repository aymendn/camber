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

## Start from a shape

```dart
const CSkeletonGroup(
  child: Column(
    children: [
      CSkeleton.listTile(action: true),
      CSkeleton.text(lines: 3),
      CSkeleton.card(),
      CSkeleton.circle(diameter: 48),
    ],
  ),
)
```

## Change the movement

`CSkeletonStyle(effect: .pulse)` fades instead of shimmering, and `.none` stands still. Pass it as `style` to a group or a single placeholder, or set it in the theme. With reduced motion, nothing moves.

## API

### CSkeletonGroup

Coordinates the shimmer and loading state of descendant `CSkeleton`s.

Creates a skeleton group.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The subtree containing one or more `CSkeleton`s. |
| `loading`<br>`bool` | `true` | Whether descendant `CSkeleton`s without an explicit `loading` show placeholders. |
| `semanticLabel`<br>`String?` | `null` | Read once for the whole group while `loading`. Defaults to `CLabels.loading`. |
| `style`<br>`CSkeletonStyle?` | `null` | Changes the look of every skeleton inside. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSkeleton

A shimmering placeholder while content loads.  Give it a size, or wrap the real content and switch `loading` off:

Creates a placeholder. Without a size or a `child`, it fills its space.

| Parameter | Default | Description |
| --- | --- | --- |
| `width`<br>`double?` | `null` | The width. Defaults to the size of `child`. |
| `height`<br>`double?` | `null` | The height. Defaults to the size of `child`. For `CSkeleton.text`, the height of each line. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.sm` by default. |
| `loading`<br>`bool?` | `null` | Whether to show the placeholder instead of `child`. Inherits from a surrounding `CSkeletonGroup`, or defaults to true. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers while it loads. A `CSkeletonGroup` speaks for all of its skeletons already. |
| `style`<br>`CSkeletonStyle?` | `null` | Changes the look of this placeholder only. |
| `child`<br>`Widget?` | `null` | The real content. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CSkeleton.circle

A circle, for an avatar or an icon.

| Parameter | Default | Description |
| --- | --- | --- |
| `diameter`<br>`double` | `40` | The height. Defaults to the size of `child`. For `CSkeleton.text`, the height of each line. |
| `loading`<br>`bool?` | `null` | Whether to show the placeholder instead of `child`. Inherits from a surrounding `CSkeletonGroup`, or defaults to true. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers while it loads. A `CSkeletonGroup` speaks for all of its skeletons already. |
| `style`<br>`CSkeletonStyle?` | `null` | Changes the look of this placeholder only. |
| `child`<br>`Widget?` | `null` | The real content. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CSkeleton.text

Lines of text. The last one is shorter, by the fraction `lastLineWidth`.

| Parameter | Default | Description |
| --- | --- | --- |
| `lines`<br>`int` | `3` |  |
| `lineHeight`<br>`double` | `14` | The height. Defaults to the size of `child`. For `CSkeleton.text`, the height of each line. |
| `_spacing`<br>`double` | `8` |  |
| `lastLineWidth`<br>`double` | `.6` |  |
| `width`<br>`double?` | `null` | The width. Defaults to the size of `child`. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.sm` by default. |
| `loading`<br>`bool?` | `null` | Whether to show the placeholder instead of `child`. Inherits from a surrounding `CSkeletonGroup`, or defaults to true. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers while it loads. A `CSkeletonGroup` speaks for all of its skeletons already. |
| `style`<br>`CSkeletonStyle?` | `null` | Changes the look of this placeholder only. |
| `child`<br>`Widget?` | `null` | The real content. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CSkeleton.listTile

A row like a `CListItem`, with an `avatar` at the start and an `action` at the end.

| Parameter | Default | Description |
| --- | --- | --- |
| `avatar`<br>`bool` | `true` |  |
| `action`<br>`bool` | `false` |  |
| `lines`<br>`int` | `2` |  |
| `loading`<br>`bool?` | `null` | Whether to show the placeholder instead of `child`. Inherits from a surrounding `CSkeletonGroup`, or defaults to true. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers while it loads. A `CSkeletonGroup` speaks for all of its skeletons already. |
| `style`<br>`CSkeletonStyle?` | `null` | Changes the look of this placeholder only. |
| `child`<br>`Widget?` | `null` | The real content. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CSkeleton.card

A picture with lines of text below it. Put it in a `CCard`.

| Parameter | Default | Description |
| --- | --- | --- |
| `media`<br>`bool` | `true` |  |
| `lines`<br>`int` | `2` |  |
| `loading`<br>`bool?` | `null` | Whether to show the placeholder instead of `child`. Inherits from a surrounding `CSkeletonGroup`, or defaults to true. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers while it loads. A `CSkeletonGroup` speaks for all of its skeletons already. |
| `style`<br>`CSkeletonStyle?` | `null` | Changes the look of this placeholder only. |
| `child`<br>`Widget?` | `null` | The real content. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSkeletonStyle

The look of a `CSkeleton` or `CSkeletonGroup`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `effect`<br>`CSkeletonEffect?` | `null` | How it moves. |
| `base`<br>`CColor?` | `null` | The resting color. |
| `highlight`<br>`CColor?` | `null` | The color of the passing band, or the other end of a pulse. |
| `duration`<br>`Duration?` | `null` | How long one round of the `effect` takes. In a `CSkeletonGroup`, the group decides. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.sm` by default. |


