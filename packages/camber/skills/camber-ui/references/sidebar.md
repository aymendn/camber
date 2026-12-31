# Sidebar

The navigation of an app on large screens.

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

It takes the same `CDestination`s as the [navigation bar](navigation-bar.md), so one list can serve both.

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

Show the same sidebar in a [drawer](drawer.md), where it always leaves a part of the page visible, or use a navigation bar.

## API

### CSidebar

The navigation of an app on large screens, at the side of its pages.

Creates a sidebar.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T?` | **Required** | The open page, or null if it is not in the sidebar. |
| `onChanged`<br>`ValueChanged<T>` | **Required** | Called with the page to open. |
| `groups`<br>`List<CSidebarGroup<T>>` | **Required** | The pages. |
| `header`<br>`Widget?` | `null` | Stays at the top, such as a logo. |
| `footer`<br>`Widget?` | `null` | Stays at the bottom, such as the user. |
| `collapsedHeader`<br>`Widget?` | `null` | Replaces `header` while `collapsed`. Without it, the start of `header` stays visible. |
| `collapsedFooter`<br>`Widget?` | `null` | Replaces `footer` while `collapsed`. Without it, the start of `footer` stays visible. |
| `collapsed`<br>`bool` | `false` | Whether only the icons are visible. Labels become tooltips. |
| `onCollapsedChanged`<br>`ValueChanged<bool>?` | `null` | Adds a button at the bottom that collapses and expands the sidebar, and is called with what `collapsed` should be. A `resizable` sidebar also collapses when dragged far below its smallest width. |
| `width`<br>`double?` | `null` | The usual width. 248 by default. While `resizable`, where it starts. |
| `collapsedWidth`<br>`double?` | `null` | The width while `collapsed`. 64 by default. |
| `resizable`<br>`bool` | `false` | Whether the edge can be dragged to change the width, between `minWidth` and `maxWidth` of the style. Pressing it twice brings back the usual width. |
| `onWidthChanged`<br>`ValueChanged<double>?` | `null` | Called with the new width while a `resizable` sidebar changes. Pass it back as `width` to remember it. |
| `side`<br>`CSide` | `CSide.start` | The side of the page it is on, `.start` or `.end`. |
| `style`<br>`CSidebarStyle?` | `null` | Changes the look of this sidebar only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSidebarGroup

Some destinations of a `CSidebar` that belong together.

Creates a group.

| Parameter | Default | Description |
| --- | --- | --- |
| `destinations`<br>`List<CDestination<T>>` | **Required** | The pages. |
| `title`<br>`String?` | `null` | What they have in common. |
| `expandable`<br>`bool` | `false` | Whether pressing the title hides the destinations. |
| `initiallyOpen`<br>`bool` | `true` | Whether an `expandable` group starts open. |
| `open`<br>`bool?` | `null` | Whether an `expandable` group is open, if you keep track of it. Null lets the sidebar do that. |
| `onOpenChanged`<br>`ValueChanged<bool>?` | `null` | Called when the title is pressed, with whether the group should be open. |



### CDestination

One section of an app, in a `CNavigationBar` or `CSidebar`.

Creates a destination.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | A short name shown under the icon. |
| `value`<br>`T` | **Required** | What this destination stands for. |
| `icon`<br>`Widget` | **Required** | The icon above the label. |
| `selectedIcon`<br>`Widget?` | `null` | Replaces `icon` while selected. |
| `badge`<br>`int?` | `null` | A count, zero for a dot, or null for no badge. |
| `semanticLabel`<br>`String?` | `null` | Replaces the spoken label and badge, for example to localize a count. |



### CSidebarStyle

The look of a `CSidebar`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The sidebar itself. |
| `item`<br>`CPartStyle?` | `null` | Each destination. It is `selected` while its page is open. |
| `badge`<br>`CPartStyle?` | `null` | The count at the end of a destination. |
| `dotBadge`<br>`CPartStyle?` | `null` | The dot of a destination without a count, and of every badge while only icons are visible. |
| `group`<br>`TextStyle?` | `null` | The font and color of the title of a group. |
| `separator`<br>`CColor?` | `null` | The line between the sidebar and the page. |
| `width`<br>`double?` | `null` | The usual width. |
| `collapsedWidth`<br>`double?` | `null` | The width while only icons are visible. The icons stay in the middle. |
| `minWidth`<br>`double?` | `null` | The smallest width of a `CSidebar.resizable` sidebar. |
| `maxWidth`<br>`double?` | `null` | The largest width of a `CSidebar.resizable` sidebar. |
| `iconSize`<br>`double?` | `null` | The size of icons. |
| `itemHeight`<br>`double?` | `null` | The height of each destination, before the density of the theme. |


