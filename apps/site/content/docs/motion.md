---
title: Motion
group: Theming
order: 3
description: "Change how the whole app moves, or give one thing its own animation."
example: motion
demo: 0
---

## Change the whole app

Set `motion` on the theme to `.standard`, `.calm`, `.lively` or `.none`. Or change only the parts you care about:

```dart
const CThemeData(
  motion: .new(
    speed: 1.2,
    pop: .new(ms: 600, bounce: .4),
    page: .fade,
    dialog: .new(opacity: 0, scale: .8),
  ),
)
```

`press` is for presses and toggles, `move` for sheets, bars and other large things, and `pop` for badges and indicators. `page`, `dialog` and `menu` decide how those arrive.

## Describe how something arrives

A `CTransition` says what something looks like before it is there. It works the same for pages, dialogs, menus and your own widgets:

```dart
CReveal(
  visible: saved,
  transition: const CTransition(opacity: 0, scale: .6, spring: .pop),
  child: const Text('Saved'),
)
```

For anything else, `CTransition.custom` takes a function that draws every frame.

## Move your own values

`CSpringBuilder` follows a target with a spring. Use `.press`, `.move` and `.pop` to match the theme, or your own `CSpring(ms: 300, bounce: .3)`. `CSpring.curve` follows a Flutter curve.

```dart
CSpringBuilder(
  target: open ? 1 : 0,
  spring: .move,
  builder: (context, value, child) =>
      Transform.rotate(angle: value * 3.14, child: child),
  child: chevron,
)
```

## Respect reduced motion

All of the above stops moving when the device asks for reduced motion, whatever the theme says. For animations you build without them, read `MediaQuery.disableAnimationsOf(context)`.

## API

<Api name="CMotion"/>

<Api name="CSpring"/>

<Api name="CTransition"/>

<Api name="CReveal"/>

<Api name="CSpringBuilder"/>
