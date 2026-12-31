---
title: Page transitions
group: Navigation
order: 6
description: "Push a screen with a transition and back gesture suited to the current platform."
example: transitions
demo: 0
---

## Usage

```dart
Navigator.push(
  context,
  CPageRoute<void>(builder: (context) => const Details()),
);
```

## Choose a transition

Without one, pages slide on iOS, where dragging from the edge goes back. On Android they rise and follow the back gesture. Elsewhere they fade. Set `transition` to `.slide`, `.rise`, `.fade` or `.zoom` to decide yourself.

Describe your own by what the page looks like before it arrives:

```dart
CPageRoute<void>(
  transition: const .new(opacity: 0, scale: .8, blur: 12),
  builder: (context) => const Details(),
)
```

For a task of its own, such as writing a message, pass `fullscreenDialog: true`. With `.slide`, it comes up from the bottom. The page below only moves aside for a page that slides in from the side.

To change every page, set `CMotion.page` in the [theme](docs/motion/).

## Named routes and routers

`CApp` uses the same transitions for `routes`. With a declarative router, return a `CPage`. See [using go_router](docs/go-router/). In a `WidgetsApp` of your own, pass `CPageRoute.from` as `pageRouteBuilder`.

## API

<Api name="CPageRoute"/>

<Api name="CPage"/>

<Api name="CTransition"/>
