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

## Explain the condition

Name the problem in the title and put the next step in `description`. `color` picks a fitting icon. Include the meaning in words so it survives without color.

## Offer a fix

Pass a button to `trailing` for an immediate remedy. Remove the alert when the underlying condition clears.

## API

### CAlert

A message that stays on the page.

Creates an alert.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | The main message. |
| `description`<br>`String?` | `null` | More detail. |
| `color`<br>`CColor?` | `null` | The meaning of the message. It also picks an icon, unless there is a `leading` one. |
| `leading`<br>`Widget?` | `null` | Replaces the icon. |
| `trailing`<br>`Widget?` | `null` | Shown at the end, usually a small button. |
| `style`<br>`CAlertStyle?` | `null` | Changes the look of this alert only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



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


