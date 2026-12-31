# Stepper

Show how far someone is in a task with a few steps.

## Usage

```dart
CStepper(
  step: step,
  steps: const [CStep('Address'), CStep('Payment'), CStep('Review')],
  onChanged: (value) => setState(() => step = value),
)
```

`step` counts from 0. When it equals the number of steps, all of them are done. With `onChanged`, finished steps can be opened again.

## Unfold the content

A vertical stepper can hold the content of each step:

```dart
CStepper(
  axis: .vertical,
  step: step,
  onChanged: (value) => setState(() => step = value),
  steps: [
    CStep('Address', child: AddressForm(onDone: next)),
    CStep('Payment', child: PaymentForm(onDone: next)),
  ],
)
```

## Compact dots

For onboarding and tight headers where numbered labels won't fit, use `CStepper.dots`. Pair it with [Step flow](step-flow.md) to slide between step views.

```dart
CStepper.dots(step: step, count: 4, onChanged: goToStep)
```

## Go anywhere

People can go back to a finished step. With `linear: false` they can go to any step, except the ones with `enabled: false`:

```dart
CStepper(
  step: step,
  linear: false,
  onChanged: (value) => setState(() => step = value),
  steps: const [
    CStep('Cart', error: 'One item is gone'),
    CStep('Payment'),
    CStep('Done', enabled: false),
  ],
)
```

`icon` replaces the number of a step until it is done.

## API

### CStepper

Shows how far someone is in a task with a few steps, such as a checkout.

Creates the steps.

| Parameter | Default | Description |
| --- | --- | --- |
| `step`<br>`int` | **Required** | The current step, starting with 0. Use the number of steps once all are done. |
| `steps`<br>`List<CStep>` | **Required** | All steps, in order. Empty for `CStepper.dots`. |
| `onChanged`<br>`ValueChanged<int>?` | `null` | Lets the user go back to a step that is done. Without it, the steps only show the progress. |
| `axis`<br>`Axis` | `Axis.horizontal` | Next to each other, or below each other. |
| `linear`<br>`bool` | `true` | Whether the steps have to be done in order. Turn it off to let the user go to any step. |
| `semanticLabel`<br>`String?` | `null` | Names the stepper for screen readers. |
| `style`<br>`CStepperStyle?` | `null` | Changes the look of these steps only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CStepper.dots

Creates a compact row of dots where the active step stretches into a pill.

| Parameter | Default | Description |
| --- | --- | --- |
| `step`<br>`int` | **Required** | The current step, starting with 0. Use the number of steps once all are done. |
| `count`<br>`int` | **Required** |  |
| `onChanged`<br>`ValueChanged<int>?` | `null` | Lets the user go back to a step that is done. Without it, the steps only show the progress. |
| `linear`<br>`bool` | `true` | Whether the steps have to be done in order. Turn it off to let the user go to any step. |
| `semanticLabel`<br>`String?` | `null` | Names the stepper for screen readers. |
| `style`<br>`CStepperStyle?` | `null` | Changes the look of these steps only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CStep

One step of a `CStepper`.

Creates a step.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | The name of the step. |
| `description`<br>`String?` | `null` | More about it. |
| `error`<br>`String?` | `null` | What is wrong in this step. Replaces the `description`. |
| `icon`<br>`Widget?` | `null` | Replaces the number in the circle, for as long as the step is not done. |
| `enabled`<br>`bool` | `true` | Whether the user can go to this step. |
| `child`<br>`Widget?` | `null` | What to do in this step. Only shown for the current step of a vertical `CStepper`. |



### CStepperStyle

The look of a `CStepper`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `marker`<br>`CPartStyle?` | `null` | The circle with the number. It is `selected` for the current step and the ones that are done. |
| `line`<br>`CPartStyle?` | `null` | The line between two steps. It is `selected` once the step before it is done. |
| `title`<br>`TextStyle?` | `null` | The font of the name of a step. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |


