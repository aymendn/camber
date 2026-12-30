---
title: Scaffold
group: App structure
order: 1
description: "Lay out a page with content that scrolls behind the top and bottom bars."
example: scaffold
demo: 0
---

## Usage

```dart
CScaffold<int>(
  appBar: const CAppBar(title: Text('Inbox')),
  body: ListView(children: messages),
  style: CScaffoldStyle(
    background: CTheme.of(context).colors.background,
  ),
)
```

## Account for the bars

A `ListView` with default padding reads the bar heights from `MediaQuery`. Wrap static content in `SafeArea`. Put a collapsing [app bar](docs/app-bar/) in the scroll view instead of `appBar`.

## Adapt to available space

Pass a [navigation bar](docs/navigation-bar/) to `bottomBar`. At 720 logical pixels wide it moves to the leading edge as a rail. The bottom bar hides when the keyboard opens.

## API

<Api name="CScaffold"/>

<Api name="CScaffoldStyle"/>
