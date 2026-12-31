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

`extent` sets the diameter including the ring. `overlap` sets how much neighboring portraits share. The group scales down to fit narrow spaces. Set `ring` to match the surface behind the group, such as `.surface` on a card.

## Customize the count

```dart
CAvatarGroup(
  children: members,
  overflowBuilder: (_, count) => Center(child: Text('+$count')),
)
```

The builder receives the number of hidden people. Its result is clipped to the same circle as a portrait.

## API

### CAvatarGroup

Overlapping portraits with a count for people who do not fit.

Shows up to `maxVisible` portraits plus the overflow count.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<CAvatar>` | **Required** | Portraits in reading order. |
| `maxVisible`<br>`int` | `4` | Maximum number of portraits, excluding the count. |
| `extent`<br>`double` | `40` | Diameter including the ring. |
| `overlap`<br>`double` | `10` | Distance shared by adjacent portraits. |
| `ring`<br>`CColor` | `CColor.background` | Separates the portraits. |
| `overflowBuilder`<br>`Widget Function(BuildContext, int)?` | `null` | Replaces the count badge. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


