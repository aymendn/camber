# Avatar group

Show overlapping portraits and a count of the people left out.

## Show contributors

```dart
const CAvatarGroup(
  maxVisible: 2,
  children: [
    CAvatar('Lina Haddad', color: .accent),
    CAvatar('Omar Ali', color: .teal),
    CAvatar('Maya Chen', color: .orange),
    CAvatar('Sam Rivera'),
  ],
)
```

This shows two [avatars](avatar.md) followed by **+2**. The count has its own slot. Put the people you want to keep visible first.

## Fit the available space

`size` makes the group 32, 40 or 52 high. `extent` sets any other diameter including the ring. `overlap` sets how much neighboring portraits share. The group scales down to fit narrow spaces. Set `ring` to match the surface behind the group, such as `.surface` on a card. Portraits and their initials scale to fit, and the ring follows their corners. Set `reverse: true` to put the first portrait in front.

## Customize the count

```dart
CAvatarGroup(
  children: members,
  overflowBuilder: (_, count) => Center(child: Text('+$count')),
)
```

The builder receives the number of hidden people. Its result is clipped to the same circle as a portrait.

## Show everybody

```dart
CAvatarGroup(
  semanticLabel: 'Members',
  onOverflowPressed: showMembers,
  children: members,
)
```

`onOverflowPressed` makes the count a button. `semanticLabel` tells screen readers who these people are.

## API

### CAvatarGroup

Overlapping portraits with a count for people who do not fit.

Shows up to `maxVisible` portraits plus the overflow count.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | Portraits in reading order. A `CAvatar` is scaled to fit. Everything else gets the size of a portrait and is cut to a circle. |
| `maxVisible`<br>`int` | `4` | Maximum number of portraits, excluding the count. |
| `size`<br>`CSize` | `CSize.md` | 32, 40 or 52 across. |
| `extent`<br>`double?` | `null` | Diameter including the ring, instead of the one of the `size`. |
| `overlap`<br>`double?` | `null` | Distance shared by adjacent portraits. A quarter of them by default. |
| `ring`<br>`CColor?` | `null` | Separates the portraits. The page background by default. |
| `reverse`<br>`bool` | `false` | Whether each portrait covers the next one, instead of the one before. |
| `overflowBuilder`<br>`Widget Function(BuildContext, int)?` | `null` | Replaces the count badge. |
| `onOverflowPressed`<br>`VoidCallback?` | `null` | Called when the count is pressed, for example to show everybody. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers before the portraits, such as "Members". |
| `style`<br>`CAvatarGroupStyle?` | `null` | Changes the look of this group only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAvatarGroupStyle

The look of a `CAvatarGroup`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `extent`<br>`double?` | `null` | Diameter of a portrait, including the ring. |
| `overlap`<br>`double?` | `null` | Distance shared by adjacent portraits. |
| `ring`<br>`CColor?` | `null` | Separates the portraits. Use the color of what is behind them. |
| `ringWidth`<br>`double?` | `null` | How thick the `ring` is. |
| `overflow`<br>`CPartStyle?` | `null` | The count of those who don't fit. |
| `sizes`<br>`Map<CSize, CAvatarGroupStyle>?` | `null` | More changes for one size. |


