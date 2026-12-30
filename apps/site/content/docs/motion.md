---
title: Motion and reduced motion
group: Theming
order: 3
description: "Match custom interactions to Camber’s springs and respect the device’s animation preference."
---

## Choose a spring

Use `CSprings.snappy` for a press or toggle, `CSprings.smooth` for a large surface and `CSprings.bouncy` for a small overshoot. These are Flutter `SpringDescription` values for use with a spring simulation.

## Respect reduced motion

Read the setting in `build` so the widget reacts when it changes. For a custom transition, jump to the destination when animations are disabled.

```dart
final reduce = MediaQuery.disableAnimationsOf(context);
return AnimatedOpacity(
  opacity: visible ? 1 : 0,
  duration: reduce
      ? Duration.zero
      : const Duration(milliseconds: 180),
  child: child,
);
```

Keep status text available when movement stops. In tests, wrap a subtree in `MediaQuery` with `MediaQuery.of(context).copyWith(disableAnimations: true)` and check the final state.
