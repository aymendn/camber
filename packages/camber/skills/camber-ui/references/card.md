# Card

Group related content on a shared surface.

## Usage

```dart
CCard(
  title: 'Storage',
  description: '12 of 50 GB used',
  actions: [CButton('Upgrade', onPressed: upgrade)],
  child: const CProgress(value: .24),
)
```

Everything is optional, so `CCard(child: …)` is a plain surface with padding.

## Make the whole card a button

Set `onPressed` when the card opens one destination. Leave it out for a card with buttons inside.

## Choose the look

`.elevated` has a shadow, `.filled` is a quiet background for cards inside of cards, and `.outlined` has a line around it.

## Pick a card

`selected` marks a card in a group of choices, and `enabled: false` fades it. `media` goes to the edges above the title, such as a photo. Set `clip: true` when the content itself reaches the corners.

## API

### CCard

A box that groups related content.

Creates a card. It can be pressed if `onPressed` is given.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget?` | `null` | The content. |
| `title`<br>`String?` | `null` | What the card is about. |
| `description`<br>`String?` | `null` | More detail, below the `title`. |
| `trailing`<br>`Widget?` | `null` | Shown at the end of the `title`. |
| `actions`<br>`List<Widget>` | `const []` | Buttons below the content, in reading order. |
| `variant`<br>`CCardVariant` | `CCardVariant.elevated` | How the card sits on the page. |
| `media`<br>`Widget?` | `null` | Goes from edge to edge above everything else, such as an image. |
| `onPressed`<br>`VoidCallback?` | `null` | Called when pressed. |
| `selected`<br>`bool?` | `null` | Whether it is chosen. Null for a card that can't be. |
| `enabled`<br>`bool` | `true` | Whether it can be pressed. It fades otherwise. |
| `clip`<br>`bool` | `false` | Whether to cut off what goes over the corners. A card with `media` always does. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus of a card with `onPressed`. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers instead of the content. |
| `style`<br>`CCardStyle?` | `null` | Changes the look of this card only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CCardVariant

How a `CCard` sits on the page.

| Value | Meaning |
| --- | --- |
| `elevated` | Raised, for content on the page. |
| `filled` | Flat, for content inside another card. |
| `outlined` | Only an outline. |


### CCardStyle

The look of a `CCard`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | Text and icons. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `shadow`<br>`CShadow?` | `null` | The elevation. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.lg` by default. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. |
| `title`<br>`TextStyle?` | `null` | The font of the title. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |
| `hovered`<br>`CStateStyle?` | `null` | While a mouse is over it, if it can be pressed. |
| `focused`<br>`CStateStyle?` | `null` | While it has the keyboard focus. |
| `pressed`<br>`CStateStyle?` | `null` | While it is held down. |
| `selected`<br>`CStateStyle?` | `null` | While it is chosen. |
| `disabled`<br>`CStateStyle?` | `null` | While it can't be pressed. |
| `variants`<br>`Map<CCardVariant, CCardStyle>?` | `null` | More changes for one variant. |


