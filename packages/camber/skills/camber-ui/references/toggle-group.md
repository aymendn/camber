# Toggle group

A row of buttons that stay on, in any combination.

## Usage

```dart
CToggleGroup(
  value: days,
  onChanged: (value) => setState(() => days = value),
  options: const [
    COption('Mon', value: 1),
    COption('Tue', value: 2),
    COption('Wed', value: 3),
  ],
)
```

`value` is a `Set` with everything that is on.

## Show only icons

```dart
CToggleGroup(
  value: filters,
  onChanged: (value) => setState(() => filters = value),
  compact: true,
  options: const [
    COption('Starred', value: 'star', leading: Icon(starIcon)),
    COption('Liked', value: 'heart', leading: Icon(heartIcon)),
  ],
)
```

The labels become tooltips, and screen readers still read them.

## Choose something else

For exactly one choice, use [tabs](tabs.md) or a [radio group](radio.md).

## Allow at most one

`CToggleGroup.single` has one value or null. Pressing the one that is on turns it off:

```dart
CToggleGroup.single(
  value: align,
  onChanged: (value) => setState(() => align = value),
  variant: .outline,
  options: const [
    COption('Left', value: 'left'),
    COption('Right', value: 'right'),
  ],
)
```

`variant` is `.ghost`, `.soft` or `.outline`, and `axis: .vertical` puts the buttons below each other.

## API

### CToggleGroup

A row of buttons that stay on, such as bold, italic and underline.

Creates a group. It is disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`Set<T>` | **Required** | The options that are on. |
| `onChanged`<br>`ValueChanged<Set<T>>?` | **Required** | Called with all options that are on now. |
| `options`<br>`List<COption<T>>` | **Required** | What can be turned on. |
| `compact`<br>`bool` | `false` | Whether to show only the icon of each option. Its label becomes a tooltip, and is still read out. |
| `variant`<br>`CToggleGroupVariant` | `CToggleGroupVariant.ghost` | How the buttons look at rest. |
| `axis`<br>`Axis` | `Axis.horizontal` | Whether the buttons are next to or below each other. |
| `color`<br>`CColor?` | `null` | The color of what is on. The accent unless set. |
| `size`<br>`CSize` | `CSize.md` | How large it is. |
| `semanticLabel`<br>`String?` | `null` | Names the group for screen readers. |
| `style`<br>`CToggleGroupStyle?` | `null` | Changes the look of this group only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CToggleGroup.single

Creates a group where at most one is on. Pressing that one turns it off, and calls `onChanged` with null.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T?` | **Required** |  |
| `onChanged`<br>`ValueChanged<T?>?` | **Required** |  |
| `options`<br>`List<COption<T>>` | **Required** | What can be turned on. |
| `compact`<br>`bool` | `false` | Whether to show only the icon of each option. Its label becomes a tooltip, and is still read out. |
| `variant`<br>`CToggleGroupVariant` | `CToggleGroupVariant.ghost` | How the buttons look at rest. |
| `axis`<br>`Axis` | `Axis.horizontal` | Whether the buttons are next to or below each other. |
| `color`<br>`CColor?` | `null` | The color of what is on. The accent unless set. |
| `size`<br>`CSize` | `CSize.md` | How large it is. |
| `semanticLabel`<br>`String?` | `null` | Names the group for screen readers. |
| `style`<br>`CToggleGroupStyle?` | `null` | Changes the look of this group only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CToggleGroupStyle

The look of a `CToggleGroup`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `group`<br>`CPartStyle?` | `null` | The box around the items. |
| `item`<br>`CPartStyle?` | `null` | Each item. It is `selected` while it is on. |
| `gap`<br>`double?` | `null` | The space between items. |
| `variants`<br>`Map<CToggleGroupVariant, CToggleGroupStyle>?` | `null` | More changes for one variant. |



### CToggleGroupVariant

How the buttons of a `CToggleGroup` look at rest.

| Value | Meaning |
| --- | --- |
| `ghost` | Only the content. |
| `soft` | On a quiet fill. |
| `outline` | With a line around each. |

