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
| `onPressed`<br>`VoidCallback?` | `null` | Called when pressed. |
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
| `variants`<br>`Map<CCardVariant, CCardStyle>?` | `null` | More changes for one variant. |


