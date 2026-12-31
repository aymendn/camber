# Icon badge

Frame an icon in a tinted squircle for list rows, dialogs, sheets and cards.

## Usage

```dart
CIconBadge(const Icon(checkIcon), color: .success)
CIconBadge(const Icon(trashIcon), color: .danger, size: .lg)
```

`CIconBadge` uses the same `variant`, `color` and `size` options as [CChip](chip.md) and [CButton](button.md). It is decorative to screen readers unless you set `semanticLabel`.

## API

### CIconBadge

A tinted container for an icon, in list rows, dialogs, sheets and cards.

Creates an icon badge.

| Parameter | Default | Description |
| --- | --- | --- |
| `icon`<br>`Widget` | **Required** | The icon to show. |
| `variant`<br>`CVariant` | `CVariant.soft` | How much the badge stands out. |
| `color`<br>`CColor?` | `null` | The meaning of the badge. Gray by default, or the accent for `CVariant.filled`. |
| `size`<br>`CSize` | `CSize.md` | 36, 44 or 56 across. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. Decorative when omitted. |
| `style`<br>`CIconBadgeStyle?` | `null` | Changes the look of this badge only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CIconBadgeStyle

The look of a `CIconBadge`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`CColor?` | `null` | The main color. Everything else about the paint follows from it. |
| `background`<br>`CColor?` | `null` | The fill behind the icon. |
| `foreground`<br>`CColor?` | `null` | The icon color. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `radius`<br>`CRadius?` | `null` | The corners. |
| `size`<br>`double?` | `null` | The width and height of the box. |
| `iconSize`<br>`double?` | `null` | The size of the icon inside. |
| `sizes`<br>`Map<CSize, CIconBadgeStyle>?` | `null` | More changes for one size. |
| `variants`<br>`Map<CVariant, CIconBadgeStyle>?` | `null` | More changes for one variant. |


