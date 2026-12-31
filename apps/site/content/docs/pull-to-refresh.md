---
title: Pull to refresh
group: Gestures
order: 1
description: "Reload a vertical scroll view by pulling down at the top."
example: refresh
demo: 0
---

## Usage

A [scaffold](docs/scaffold/) has it built in:

```dart
CScaffold.list(
  title: 'Inbox',
  onRefresh: loadMail,
  itemCount: mail.length,
  itemBuilder: (context, i) => CListItem(mail[i].subject),
)
```

Around any other scroll view, use `CRefresh`:

```dart
CRefresh(
  onRefresh: loadMail,
  child: ListView(children: messages),
)
```

## Finish the refresh

Return a future that completes after loading and updating the content. The scroll view can hold less than a screen of rows.

## Provide a keyboard action

Keep a `CRefreshController` in state, pass it as `controller` and call `refresh` from a button. Calls during a refresh join the same operation.

## API

<Api name="CRefresh"/>

<Api name="CRefreshStyle"/>
