---
title: Stepper
group: Navigation
order: 5
description: "Show how far someone is in a task with a few steps."
example: stepper
demo: 0
---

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

For onboarding and tight headers where numbered labels won't fit, use `CStepper.dots`. Pair it with [Step flow](docs/step-flow/) to slide between step views.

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

<Api name="CStepper"/>

<Api name="CStep"/>

<Api name="CStepperStyle"/>
