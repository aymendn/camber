---
title: Sidebar
group: App structure
order: 4
description: "The navigation of an app on large screens."
example: sidebar
demo: 0
---

## Usage

```dart
Row(
  children: [
    CSidebar(
      value: page,
      onChanged: open,
      header: const Logo(),
      groups: const [
        CSidebarGroup([
          CDestination('Home', value: 'home', icon: homeIcon),
          CDestination('Orders', value: 'orders', icon: boxIcon, badge: 3),
        ]),
        CSidebarGroup(title: 'Settings', [
          CDestination('Team', value: 'team', icon: teamIcon),
        ]),
      ],
    ),
    Expanded(child: pages[page]!),
  ],
)
```

It takes the same `CDestination`s as the [navigation bar](docs/navigation-bar/), so one list can serve both.

## Save space

`collapsed: true` leaves only the icons, with the labels as tooltips. Counts become a dot on the icon. Pass `onCollapsedChanged` to add a button that switches between both:

```dart
CSidebar(
  value: page,
  onChanged: open,
  collapsed: collapsed,
  onCollapsedChanged: (value) => setState(() => collapsed = value),
  collapsedWidth: 72,
  header: const Text('Camber Coffee'),
  collapsedHeader: const Logo(),
  groups: groups,
)
```

The icons stay in the middle at any `collapsedWidth`. `collapsedHeader` and `collapsedFooter` replace the parts that don't fit.

A group with `expandable: true` can be folded. Pass `open` and `onOpenChanged` to keep track of it yourself.

## Let people resize it

`resizable: true` makes the edge draggable, and reachable with the arrow keys. Set the limits with `minWidth` and `maxWidth` in `CSidebarStyle`, and save the width from `onWidthChanged`. Together with `onCollapsedChanged`, dragging it far below the smallest width collapses it. Pressing the edge twice brings back the usual width.

## Put it on the other side

Use `side: .end` after the page in the `Row`. The line, the tooltips and the edge follow. Pass `value: null` while the open page is not in the sidebar.

## Use it on phones

Show the same sidebar in a [drawer](docs/drawer/), where it always leaves a part of the page visible, or use a navigation bar.

## API

<Api name="CSidebar"/>

<Api name="CSidebarGroup"/>

<Api name="CDestination"/>

<Api name="CSidebarStyle"/>
