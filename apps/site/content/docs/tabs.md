---
title: Tabs
group: Navigation
order: 1
description: "Switch between related views while keeping the surrounding screen in place."
example: tabs
demo: 0
---

## Usage

```dart
CTabs(
  value: tab,
  onChanged: (value) => setState(() => tab = value),
  tabs: const [
    CTab('Current', value: 0),
    CTab('Archived', value: 1, badge: 3),
  ],
)
```

## Connect the content

Use the same value to select the content below the tabs. A [tab view](docs/tab-view/) does it for you, with swiping:

```dart
CTabView(
  value: tab,
  onChanged: (value) => setState(() => tab = value),
  children: const {0: CurrentOrders(), 1: ArchivedOrders()},
)
```

## Choose the look

`.segmented` is for a few short choices. `variant: .underline` scrolls sideways when there are many.

## Fit the labels

Use `expand: true` to fill available width. Keep labels short and test the longest translation with enlarged text. Set `enabled: false` on a tab that cannot be opened.

## API

<Api name="CTabs"/>

<Api name="CTab"/>

<Api name="CTabsVariant"/>

<Api name="CTabsStyle"/>
