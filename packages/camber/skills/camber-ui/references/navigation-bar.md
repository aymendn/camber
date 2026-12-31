# Navigation bar

Switch between two to five top-level sections of an app.

## Usage

```dart
CNavigationBar(
  value: section,
  onChanged: (value) => setState(() => section = value),
  destinations: [
    CDestination('Inbox', value: 0, icon: inboxIcon, badge: unread),
    CDestination('Sent', value: 1, icon: sentIcon),
  ],
)
```

Put it into the `bottomBar` of a [scaffold](scaffold.md). On wide screens it becomes a rail at the side.

## Floating pill

Set `variant: .floating` to float the bar above the bottom edge with a hairline border and shadow:

```dart
CNavigationBar(
  value: section,
  variant: .floating,
  onChanged: (value) => setState(() => section = value),
  destinations: destinations,
)
```

## Keep selection in sync

Use distinct values and make sure the current one exists. `onChanged` also fires on reselection, so you can scroll the active view back to the top.

## Announce badges

Use `badge: 0` for a dot, a positive count for a number or `null` to hide it. `semanticLabel` replaces both the spoken title and count.

## Show fewer labels

`labelVisibility: .selected` shows only the label of the current section, and `.never` makes the bar lower. Screen readers read all of them either way.

## API

### CNavigationBar

Switches between two to five main sections of an app.

Creates a bottom bar. A wide `CScaffold` shows it as a rail.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T` | **Required** | The selected destination. |
| `onChanged`<br>`ValueChanged<T>` | **Required** | Also called on reselect. A `CScaffold` then scrolls its page to the top by itself. |
| `destinations`<br>`List<CDestination<T>>` | **Required** | The sections in reading order, each with a distinct value. |
| `variant`<br>`CNavigationBarVariant` | `CNavigationBarVariant.attached` | Whether the bar rests against the bottom edge or floats as a pill. |
| `labelVisibility`<br>`CLabelVisibility` | `CLabelVisibility.always` | Which destinations show their label. |
| `style`<br>`CNavigationBarStyle?` | `null` | Changes the look of this bar only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CNavigationBarVariant

How a `CNavigationBar` sits on the screen.

| Value | Meaning |
| --- | --- |
| `attached` | Rests against the bottom edge. |
| `floating` | A pill with space on all sides. |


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



### CNavigationBarStyle

The look of a `CNavigationBar`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `bar`<br>`CPartStyle?` | `null` | The bar itself. Its background is the one of the page by default. |
| `item`<br>`CPartStyle?` | `null` | The icon and label of each destination. |
| `indicator`<br>`CPartStyle?` | `null` | The sliding shape behind the selected icon. |
| `badge`<br>`CBadgeStyle?` | `null` | Dots and counts. |
| `margin`<br>`EdgeInsetsGeometry?` | `null` | The space around a `CNavigationBarVariant.floating` bar. |
| `maxWidth`<br>`double?` | `null` | The width of a `CNavigationBarVariant.floating` bar on wide screens. |
| `variants`<br>`Map<CNavigationBarVariant, CNavigationBarStyle>?` | `null` | More changes for one variant. |



### CLabelVisibility

Which destinations of a `CNavigationBar` show their label. Screen readers always read it.

| Value | Meaning |
| --- | --- |
| `always` | All of them. |
| `selected` | Only the selected one. |
| `never` | None, so that the bar is lower. |

