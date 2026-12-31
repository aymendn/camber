---
title: Step flow
group: Navigation
order: 7
description: "Slide forward and back between steps while smoothly resizing to fit each view."
example: step-flow
demo: 0
---

## Usage

```dart
Column(
  spacing: 20,
  children: [
    CStepper.dots(step: step, count: 3),
    CStepFlow(
      step: step,
      children: const [AccountStep(), ProfileStep(), ReviewStep()],
    ),
  ],
)
```

`CStepFlow` follows the reading direction: advancing slides from the end edge and going back slides from the start edge. Unlike [Tab view](docs/tab-view/), it takes only the height of the active step, so it fits inside a `CScaffold`, `CCard`, `CSheet` or `CDialog`.

## Keep what was typed

A step starts over each time it is shown. Set `keepAlive: true` to keep the text, scroll position and other state of steps that were already visible.

## Change the movement

```dart
CStepFlow(
  step: step,
  axis: Axis.vertical,
  style: const .new(offset: .2, spring: .bouncy),
  children: const [AccountStep(), ProfileStep()],
)
```

`offset` is how far a step slides, as a part of its size. Put a `CStepFlowStyle` in the theme to change every flow.

## Motion and accessibility

Outgoing steps stop accepting taps, focus and screen reader traversal while transitioning out. Under reduced motion, steps swap immediately without sliding or resizing. Set `animateSize: false` when every step has the same height.

## API

<Api name="CStepFlow"/>

<Api name="CStepFlowStyle"/>
