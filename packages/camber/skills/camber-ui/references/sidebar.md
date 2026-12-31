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

`collapsed: true` leaves only the icons, with the labels as tooltips. A group with `expandable: true` can be folded.

## Use it on phones

Show the same sidebar in a [drawer](drawer.md), or use a navigation bar.

## API

### CSidebar

The navigation of an app on large screens, at the side of its pages.

Creates a sidebar.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T` | **Required** | The open page. |
| `onChanged`<br>`ValueChanged<T>` | **Required** | Called with the page to open. |
| `groups`<br>`List<CSidebarGroup<T>>` | **Required** | The pages. |
| `header`<br>`Widget?` | `null` | Stays at the top, such as a logo. |
| `footer`<br>`Widget?` | `null` | Stays at the bottom, such as the user. |
| `collapsed`<br>`bool` | `false` | Whether only the icons are visible. Labels become tooltips. |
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
| `group`<br>`TextStyle?` | `null` | The font of the title of a group. |
| `width`<br>`double?` | `null` | The usual width. |
| `collapsedWidth`<br>`double?` | `null` | The width while only icons are visible. |


