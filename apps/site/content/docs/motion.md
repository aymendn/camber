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

`press` is for presses and toggles, `move` for sheets, bars and other large things, and `pop` for badges and indicators. `page`, `dialog` and `menu` decide how those arrive. Dialogs, drawers and sheets use the theme around the context that opens them. `speed` changes these movements, but not things that loop, such as a spinner.

## Describe how something arrives

A `CTransition` says what something looks like before it is there. It works the same for pages, dialogs, menus and your own widgets:

```dart
CReveal(
  visible: saved,
  transition: CTransition.reveal,
  child: const Text('Saved'),
)
```

`CReveal` opens and closes space smoothly without overlapping nearby widgets, keeps your theme's spring on enter, and exits crisply without bouncing back into view. Pass `exit:` for a different leaving transition, or `axis: Axis.horizontal` to make room in a row.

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

## Animate the first appearance

An initially visible `CReveal` appears immediately by default. Set `animateOnMount: true` to play the entrance the first time too. Add `delay: const Duration(milliseconds: 150)` to wait before showing it. Hiding cancels the wait. Reduced motion skips it.

## API

<Api name="CMotion"/>

<Api name="CSpring"/>

<Api name="CTransition"/>

<Api name="CReveal"/>

<Api name="CSpringBuilder"/>
