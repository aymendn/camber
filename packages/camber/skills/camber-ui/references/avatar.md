# Avatar

Identify a person with a photo or initials.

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

### CAvatar

A person or thing, as a picture or initials.

Creates an avatar.

| Parameter | Default | Description |
| --- | --- | --- |
| `name`<br>`String` | **Required** | Read by screen readers, and the source of the initials. |
| `image`<br>`ImageProvider?` | `null` | The picture. The initials show until it loads, or if it fails. |
| `size`<br>`CSize` | `CSize.md` | 40, 48 or 64 across. |
| `color`<br>`CColor?` | `null` | Tints the initials. Gray by default. |
| `fallback`<br>`Widget?` | `null` | Shown instead of the initials, usually an icon. |
| `onPressed`<br>`VoidCallback?` | `null` | Called when pressed, for example to open a profile. |
| `style`<br>`CAvatarStyle?` | `null` | Changes the look of this avatar only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAvatarStyle

The look of a `CAvatar`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `background`<br>`CColor?` | `null` | The fill behind the initials. |
| `foreground`<br>`CColor?` | `null` | The initials. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.full` by default, which is round. |
| `size`<br>`double?` | `null` | The width and height. |
| `text`<br>`TextStyle?` | `null` | The font of the initials. |
| `sizes`<br>`Map<CSize, CAvatarStyle>?` | `null` | More changes for one size. |


