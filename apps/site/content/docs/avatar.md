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
const CAvatar('Sam Rivera', image: AssetImage('assets/sam.jpg'))
```

## Handle missing images

The initials of the name show while the picture loads or if it fails. Omit `image` for initials only.

## Identify the person

Screen readers announce the name. Use the full display name and choose `size: .sm` for a compact row or `.lg` for a profile.

## Open a profile

Give it an `onPressed`. Without an image or a name it shows a person, or your own `fallback`.

## API

<Api name="CAvatar"/>

<Api name="CAvatarStyle"/>
