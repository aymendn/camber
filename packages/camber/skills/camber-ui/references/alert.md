# Alert

Keep a message visible beside the content it concerns.

## Usage

```dart
const CAlert(
  'Storage nearly full',
  description: 'Free up space to upload files.',
  color: .warning,
)
```

## Variants

Use `variant: .soft` or `variant: .outline` when an alert sits inside a [card](card.md):

```dart
const CAlert('Payment failed', variant: .soft, color: .danger)
const CAlert('Sync paused', variant: .outline, color: .warning)
```

## Explain the condition

Name the problem in the title and put the next step in `description`. `color` picks a fitting icon. Include the meaning in words so it survives without color.

## Offer a fix

Pass a button to `trailing` for an immediate remedy. Remove the alert when the underlying condition clears.

## Let people act on it

Put buttons in `actions`. With `onDismissed`, a close button appears, and removing the alert is up to you. Set `liveRegion: true` for one that shows up later, so that screen readers read it at once. `showIcon: false` leaves out the icon.

## API

### CAlert

A message that stays on the page.

Creates an alert.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | The main message. |
| `description`<br>`String?` | `null` | More detail. |
| `variant`<br>`CAlertVariant` | `CAlertVariant.surface` | How strongly the alert stands out. |
| `color`<br>`CColor?` | `null` | The meaning of the message. It also picks an icon, unless there is a `leading` one. |
| `leading`<br>`Widget?` | `null` | Replaces the icon. |
| `showIcon`<br>`bool` | `true` | Whether there is an icon at the start. |
| `trailing`<br>`Widget?` | `null` | Shown at the end, usually a small button. |
| `actions`<br>`List<Widget>` | `const []` | Buttons below the text. |
| `onDismissed`<br>`VoidCallback?` | `null` | Shows a button that closes the alert. Remove it from the page here. |
| `liveRegion`<br>`bool` | `false` | Whether screen readers read it when it appears, without moving there. |
| `style`<br>`CAlertStyle?` | `null` | Changes the look of this alert only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAlertVariant

How strongly a `CAlert` stands out on the page.

| Value | Meaning |
| --- | --- |
| `surface` | Raised on its own surface, with a colored icon and title. |
| `soft` | Tinted with its color, for banners on top of cards. |
| `outline` | Only a border around the message. |


### CAlertStyle

The look of a `CAlert`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`CColor?` | `null` | The meaning of the message, which colors the icon and title. |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | The icon and title. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `shadow`<br>`CShadow?` | `null` | The elevation. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.lg` by default. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. |
| `title`<br>`TextStyle?` | `null` | The font of the title. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |
| `variants`<br>`Map<CAlertVariant, CAlertStyle>?` | `null` | More changes for one variant. |


