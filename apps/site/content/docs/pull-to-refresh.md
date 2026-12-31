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

```dart
CButton('Refresh', loading: false, onPressed: inbox.refresh)
```

The list shows that it loads, so `loading: false` keeps the button from showing it a second time. Listen to `isRefreshing` for anything else that should wait.

## Choose the indicator

Set `variant` to `.arc`, `.spinner` or `.pill`, which also says what happens. `CRefreshStyle` changes the colors, the size and how far to pull, for one list or in the theme. Or draw your own:

```dart
CRefresh(
  onRefresh: loadMail,
  indicatorBuilder: (context, phase, progress) => Opacity(
    opacity: progress,
    child: Text(phase == .refreshing ? 'Loading…' : 'Pull for mail'),
  ),
  child: ListView(children: messages),
)
```

If a bar covers the start of the list, pass its height as `edgeOffset`. A scaffold does this already. `enabled: false` turns off pulling, and leaves the controller working.

## API

<Api name="CRefresh"/>

<Api name="CRefreshController"/>

<Api name="CRefreshStyle"/>
