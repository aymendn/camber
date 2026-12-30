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
CTabs<int>(
  value: tab,
  onChanged: (v) => setState(() => tab = v),
  tabs: const [
    CTab(value: 0, child: Text('Current')),
    CTab(value: 1, child: Text('Archived')),
  ],
)
```

## Connect the content

Use the same value to select the content below the tabs. With consecutive integers, `IndexedStack(index: tab, children: views)` keeps each view’s state alive.

## Fit the labels

Use `expand: true` to fill available width. Keep labels short and test the longest translation with enlarged text. Set `enabled: false` on a tab that cannot be opened.

## API

<Api name="CTabs"/>

<Api name="CTab"/>

<Api name="CTabsVariant"/>

<Api name="CTabsStyle"/>
