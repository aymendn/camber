---
title: Avatar group
group: Display
order: 12
description: "Show overlapping portraits and a count of the people left out."
example: avatar-group
demo: 0
---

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

This shows two [avatars](docs/avatar/) followed by **+2**. The count has its own slot. Put the people you want to keep visible first.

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

<Api name="CAvatarGroup"/>

<Api name="CAvatarGroupStyle"/>
