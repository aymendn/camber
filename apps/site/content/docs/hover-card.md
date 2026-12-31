---
title: Hover card
group: Overlays
order: 7
description: "Preview a person, link or other item on hover, focus or long press."
example: hover-card
demo: 0
---

## Preview a profile

```dart
CHoverCard(
  child: const CAvatar('Lina Haddad'),
  content: (context) => const Text('Lina Haddad · Product designer'),
)
```

Hover over the [avatar](docs/avatar/), focus it with the keyboard or press and hold on a touch screen. Opening the preview leaves focus on the trigger.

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

Keep the content supplementary. Use a [popover](docs/popover/) for a panel of controls or a [tooltip](docs/tooltip/) for a short label.

## Follow it

`onOpenChanged` tells you when the preview comes and goes, for example to load it. `enabled: false` turns it off without changing the layout.

## API

<Api name="CHoverCard"/>

<Api name="CHoverCardStyle"/>
