# Step flow

Slide forward and back between steps while smoothly resizing to fit each view.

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

`CStepFlow` follows the reading direction: advancing slides from the end edge and going back slides from the start edge. Unlike [Tab view](tab-view.md), it takes only the height of the active step, so it fits inside a `CScaffold`, `CCard`, `CSheet` or `CDialog`.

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

### CStepFlow

Switches between the views of a multi-step flow, sliding forward or back in the reading direction and resizing smoothly to fit each step.

Creates a step flow.

| Parameter | Default | Description |
| --- | --- | --- |
| `step`<br>`int` | **Required** | The visible step, starting with 0. |
| `children`<br>`List<Widget>` | **Required** | The view of each step, in order. |
| `spring`<br>`CSpring?` | `null` | How the transition moves. `CSpring.move` by default. |
| `axis`<br>`Axis` | `Axis.horizontal` | Which way the steps slide. |
| `alignment`<br>`AlignmentGeometry` | `Alignment.topCenter` | Where each step sits while the height adjusts. |
| `animateSize`<br>`bool` | `true` | Whether to smoothly resize the height between steps. |
| `keepAlive`<br>`bool` | `false` | Whether steps that were visible keep what was typed and scrolled in them. Without it, a step starts over each time it is shown. |
| `style`<br>`CStepFlowStyle?` | `null` | Changes the movement of this flow only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CStepFlowStyle

The movement of a `CStepFlow`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `offset`<br>`double?` | `null` | How far a step slides, as a part of its own size. Use 0 to only fade. |
| `spring`<br>`CSpring?` | `null` | How the steps move. |


