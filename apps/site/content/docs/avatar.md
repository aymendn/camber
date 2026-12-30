---
title: Avatar
group: Display
order: 2
description: "Identify a person with a photo or initials."
example: avatar
demo: 0
---

## Usage

```dart
const CAvatar(
  name: 'Sam Rivera',
  image: AssetImage('assets/sam.jpg'),
)
```

## Handle missing images

Pass an `ImageProvider` to `image`. The name supplies initials while the picture loads or if it fails. Omit the image for initials only.

## Identify the person

Screen readers announce `name`. Use the full display name and choose `size: .sm` for a compact row or `.lg` for a profile.

## API

<Api name="CAvatar"/>

<Api name="CAvatarStyle"/>
