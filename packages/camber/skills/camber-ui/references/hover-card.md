# Hover card

Preview a person, link or other item on hover, focus or long press.

## Preview a profile

```dart
CHoverCard(
  child: const CAvatar('Lina Haddad'),
  content: (context) => const Text('Lina Haddad · Product designer'),
)
```

Hover over the [avatar](avatar.md), focus it with the keyboard or press and hold on a touch screen. Opening the preview leaves focus on the trigger.

## Adjust timing and placement

The preview waits 350 milliseconds before opening on hover or focus. After the pointer leaves, it stays open for 200 milliseconds so the pointer can cross into the preview. Increase `closeDelay` if people need more time.

```dart
CHoverCard(
  side: .top,
  align: .start,
  openDelay: const Duration(milliseconds: 500),
  closeDelay: const Duration(milliseconds: 300),
  content: (_) => const Text('Last edited yesterday'),
  child: const Text('Project notes'),
)
```

## Choose a preview

Keep the content supplementary. Use a [popover](popover.md) for a panel of controls or a [tooltip](tooltip.md) for a short label.

## Follow it

`onOpenChanged` tells you when the preview comes and goes, for example to load it. `enabled: false` turns it off without changing the layout.

## API

### CHoverCard

A preview kept open while the pointer crosses into its content.

Opens on hover, keyboard focus or long press.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The preview trigger. |
| `content`<br>`WidgetBuilder` | **Required** | Builds the preview. |
| `openDelay`<br>`Duration` | `const Duration(milliseconds: 350)` | Wait before showing the preview. |
| `closeDelay`<br>`Duration` | `const Duration(milliseconds: 200)` | Grace period to cross the gap. |
| `side`<br>`CSide` | `CSide.bottom` | Preferred side of the trigger. |
| `align`<br>`CAlign` | `CAlign.center` | Alignment along the trigger. |
| `gap`<br>`double?` | `null` | The space between the child and the card. Wins over the style. |
| `enabled`<br>`bool` | `true` | Whether the card can open. |
| `controller`<br>`CPopupController?` | `null` | Opens and closes the card from your code. |
| `onOpenChanged`<br>`ValueChanged<bool>?` | `null` | Called when the card opens or starts to close. |
| `style`<br>`CHoverCardStyle?` | `null` | Changes the look of this preview only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CHoverCardStyle

The look of a `CHoverCard`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The preview itself. |
| `maxWidth`<br>`double?` | `null` | The preview is never wider. |
| `maxHeight`<br>`double?` | `null` | Higher previews scroll. |
| `gap`<br>`double?` | `null` | The space between the preview and its trigger. |


