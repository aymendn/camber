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

`collapsed: true` leaves only the icons, with the labels as tooltips. A group with `expandable: true` can be folded.

## Use it on phones

Show the same sidebar in a [drawer](docs/drawer/), or use a navigation bar.

## API

<Api name="CSidebar"/>

<Api name="CSidebarGroup"/>

<Api name="CDestination"/>

<Api name="CSidebarStyle"/>
