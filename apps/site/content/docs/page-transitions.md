---
title: Page transitions
group: Navigation
order: 2
description: "Push a screen with a transition and back gesture suited to the current platform."
example: transitions
demo: 0
---

## Usage

```dart
Navigator.of(context).push(
  CPageRoute<void>(builder: (context) => details),
);
```

## Choose a transition

`.adaptive` slides on iOS, rises on Android and fades elsewhere. `.slide` supports a back swipe from the edge. `.rise` follows Android’s back gesture. Set `transition: .fade` for a simple crossfade.

## Apply it across routes

Pass `CPageRoute.from` as `WidgetsApp.pageRouteBuilder` for named routes. With a declarative router, return a `CPage` instead. See [using go_router](docs/go-router/).

## API

<Api name="CPageRoute"/>

<Api name="CPage"/>

<Api name="CPageTransition"/>
