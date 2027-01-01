# Scaffold

Build a whole page: bars, scrolling, safe areas, keyboard, padding and spacing.

## Usage

```dart
CScaffold(
  title: 'Profile',
  footer: CButton('Save', onPressed: save),
  children: [avatar, name, email],
)
```

The page scrolls when its children don’t fit. When they do, `Expanded` and `Spacer` fill the rest of the screen. Children get padding, spacing and the full width of the page, and stay in a readable column on wide screens.

## Choose a kind of page

| Constructor | For |
|---|---|
| `CScaffold` | A few widgets, such as a form or settings. |
| `CScaffold.list` | Many rows. Only visible ones are built, and `empty` shows when there are none. |
| `CScaffold.slivers` | Lists, grids and sticky headers in one page. Pinned slivers stop below the app bar. |
| `CScaffold.custom` | Anything else, such as a map. No scrolling and no padding. |

```dart
CScaffold.list(
  title: 'Inbox',
  onRefresh: load,
  itemCount: mail.length,
  itemBuilder: (context, i) => MessageRow(mail[i]),
  empty: const Text('No mail'),
)
```

## Load more rows

Use `header` for a search field and `listFooter` for a progress indicator or retry action. Both scroll with the rows and stay in the list when it is empty. The separate `footer` stays pinned.

```dart
CScaffold.list(
  header: CTextField.search(onChanged: search),
  itemCount: mail.length,
  itemBuilder: (context, i) => MessageRow(mail[i]),
  empty: const Text('No matches'),
  onLoadMore: loadMore,
  hasMore: hasMore,
  listFooter: loading ? const Center(child: CSpinner()) : null,
)
```

Camber calls `onLoadMore` within `loadMoreThreshold` logical pixels of the end (240 by default), including on the first layout. Return a future that completes when you have updated the rows. Only one load runs at a time. A short list keeps loading while the count grows. Set `hasMore: false` when you reach the end.

Handle errors in your callback and show a retry action in `listFooter`. If no rows arrived, the list waits until you scroll away and back or switch `hasMore` off and on. For a new search, discard late results from the previous query.

## Scroll inside a pane

Use `CScrollColumn` inside a tab or a pane with a bounded height. It shares the page layout rules for `Spacer`, `Expanded` and `CBleed`. Dragging dismisses the keyboard by default. Give the pane its own height when the surrounding page already scrolls vertically.

```dart
CScrollColumn(
  padding: const EdgeInsets.all(16),
  spacing: 12,
  children: [
    CScrollRow(spacing: 8, shadow: true, children: filters),
    const Spacer(),
    const Text('All changes saved'),
  ],
)
```

`CScrollRow` also accepts mouse drags. Wrap any single scroll view in `CScrollShadow` to fade only the edges with more content. It follows the axis and reading direction of the scroll view.

## Add sections with a bottom bar

Put a [navigation bar](navigation-bar.md) in a `CScaffold.custom`, and give each section a scaffold of its own. At 720 logical pixels wide the bar moves to the leading edge as a rail. Tapping the current section scrolls it to the top.

```dart
CScaffold.custom(
  bottomBar: CNavigationBar(
    value: section,
    onChanged: select,
    destinations: sections,
  ),
  child: pages[section],
)
```

## Adapt navigation to available width

Use `CScaffold.adaptive` to keep the same page mounted while the window or panel resizes. Pass the selected value and update it in `onChanged`.

```dart
CScaffold.adaptive(
  value: page,
  onChanged: (next) => setState(() => page = next),
  destinations: [
    CDestination('Home', value: 0, icon: homeIcon),
    CDestination('Orders', value: 1, icon: ordersIcon),
  ],
  body: pages[page],
)
```

Below 600 logical pixels the scaffold shows a bottom bar. At 600 it switches to a collapsed sidebar and at 1024 it shows labels. The body fills the remaining safe area and manages its own scrolling. Use an `IndexedStack` as the body to keep inactive pages mounted when changing destinations.

The bottom bar supports two to five destinations. For more, use a drawer on narrow screens.

```dart
CScaffold.adaptive(
  value: page,
  onChanged: (next) => setState(() => page = next),
  destinations: destinations,
  navigation: const CResponsive(
    sm: CNavigation.drawer,
    md: CNavigation.collapsed,
    lg: CNavigation.sidebar,
  ),
  body: pages[page],
)
```

## Size content within a panel

Set the thresholds with `CThemeData(breakpoints: CBreakpoints(md: 640, lg: 1100))`. Omitted responsive values inherit the next smaller value. Both `context.responsive` and `CResponsive.of` use the nearest layout scope, or the window outside a scope. The adaptive scaffold gives its body a separate scope after reserving space for navigation.

```dart
CLayoutBuilder(
  builder: (context, layout) {
    final gap = context.responsive(sm: 12.0, md: 20.0);
    if (layout.isSmall) return summary;
    return CGrid(
      columns: const CResponsive(sm: 1, md: 2, lg: 4),
      gap: gap,
      children: cards,
    );
  },
)
```

Use `layout.width` and `layout.height` for exact constraints. Height can be infinite inside a scroll view. A grid uses its own available width, wraps cells into rows and leaves scrolling to its parent. To fit as many columns as possible, use `CGrid.auto(minItemWidth: 240, gap: 16, children: cards)`.

## Change the spacing

Set `padding`, `spacing` or `align` on one page. Wrap a child in `CBleed` to reach the edges of the screen. To change every page, add a style to the theme:

```dart
const CThemeData(styles: [CScaffoldStyle(spacing: 12, maxWidth: 800)])
```

## Keep actions in reach

`footer` stays at the bottom and moves up with the keyboard. `floating` hovers above the end of the page. Both animate when you add or remove them. Set `hideBarsOnScroll` to give long pages more room.

## System bars

The scaffold requests transparent system bars and picks icon brightness from its background even without an app bar. An app bar can choose a different status bar brightness over its cover.

## Refresh from code

`onRefresh` adds pull to refresh. A `refreshController` starts the same thing from a button. See [pull to refresh](pull-to-refresh.md).

## Let the keyboard cover the page

The page gets shorter for the keyboard. Set `resizeToAvoidBottomInset: false` when it should stay, for example behind a map.

## API

### CScaffold

A page. It takes care of the bars, scrolling, safe areas, keyboard, padding and spacing.

Creates a page from a few `children`, below each other.  The page scrolls when they don't fit. When they do, `Expanded` and `Spacer` fill the rest of the screen, and `align` says where they go. Children are as wide as the page. Wrap one in `Center` or `Align` to keep its own width, or in `CBleed` to reach the edges of the screen.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | The content, from top to bottom. |
| `title`<br>`String?` | `null` | The title of the page. Short for an `appBar` with only a title, `leading` and `actions`. |
| `leading`<br>`Widget?` | `null` | Replaces the automatic back button next to `title`. |
| `actions`<br>`List<Widget>` | `const []` | Controls next to `title`. |
| `appBar`<br>`CAppBar?` | `null` | The top bar, for more control than `title` gives. |
| `bottomBar`<br>`Widget?` | `null` | Usually a `CNavigationBar`, which moves to a rail at the leading edge from 720 logical pixels wide. It goes behind the keyboard. |
| `footer`<br>`Widget?` | `null` | Stays at the bottom of the page, above the keyboard. For the main action of a page. |
| `floating`<br>`Widget?` | `null` | Floats above the end of the page. |
| `onRefresh`<br>`Future<void> Function()?` | `null` | Adds pull to refresh. |
| `refreshController`<br>`CRefreshController?` | `null` | Refreshes from code, such as a button. Needs `onRefresh`. |
| `controller`<br>`ScrollController?` | `null` | Controls the scroll position of the page. |
| `align`<br>`MainAxisAlignment` | `MainAxisAlignment.start` | Where the content goes on a page it doesn't fill. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | Replaces the padding of `style`. |
| `spacing`<br>`double?` | `null` | Replaces the spacing of `style`. |
| `hideBarsOnScroll`<br>`bool` | `false` | Whether the bars make room while scrolling down. They come back when scrolling up. |
| `resizeToAvoidBottomInset`<br>`bool` | `true` | Whether the page gets shorter to make room for the keyboard. Otherwise, the keyboard covers the end of it. |
| `style`<br>`CScaffoldStyle?` | `null` | Changes the look of this page only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CScaffold.list

Creates a page with any number of rows. Only visible ones are built.  It shows `empty` in the middle of the page while there are none.

| Parameter | Default | Description |
| --- | --- | --- |
| `itemCount`<br>`int` | **Required** | The number of rows. |
| `itemBuilder`<br>`NullableIndexedWidgetBuilder` | **Required** | Builds one row. |
| `empty`<br>`Widget?` | `null` | Shown when `itemCount` is 0. |
| `header`<br>`Widget?` | `null` | Scrolls above the first row, even on an empty list. |
| `listFooter`<br>`Widget?` | `null` | Scrolls after the last row. Use `footer` for an action that stays put. |
| `onLoadMore`<br>`Future<void> Function()?` | `null` | Fetch the next page and update `itemCount` before completing.  Only one request runs at a time. A short page can trigger another load after new rows arrive. If the count stays the same, leave and re-enter the threshold or toggle `hasMore` off and on to retry. |
| `hasMore`<br>`bool` | `true` | Whether `onLoadMore` can request another page. |
| `loadMoreThreshold`<br>`double` | `240` | Request more rows within this many logical pixels of the end. |
| `title`<br>`String?` | `null` | The title of the page. Short for an `appBar` with only a title, `leading` and `actions`. |
| `leading`<br>`Widget?` | `null` | Replaces the automatic back button next to `title`. |
| `actions`<br>`List<Widget>` | `const []` | Controls next to `title`. |
| `appBar`<br>`CAppBar?` | `null` | The top bar, for more control than `title` gives. |
| `bottomBar`<br>`Widget?` | `null` | Usually a `CNavigationBar`, which moves to a rail at the leading edge from 720 logical pixels wide. It goes behind the keyboard. |
| `footer`<br>`Widget?` | `null` | Stays at the bottom of the page, above the keyboard. For the main action of a page. |
| `floating`<br>`Widget?` | `null` | Floats above the end of the page. |
| `onRefresh`<br>`Future<void> Function()?` | `null` | Adds pull to refresh. |
| `refreshController`<br>`CRefreshController?` | `null` | Refreshes from code, such as a button. Needs `onRefresh`. |
| `controller`<br>`ScrollController?` | `null` | Controls the scroll position of the page. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | Replaces the padding of `style`. |
| `spacing`<br>`double?` | `null` | Replaces the spacing of `style`. |
| `hideBarsOnScroll`<br>`bool` | `false` | Whether the bars make room while scrolling down. They come back when scrolling up. |
| `resizeToAvoidBottomInset`<br>`bool` | `true` | Whether the page gets shorter to make room for the keyboard. Otherwise, the keyboard covers the end of it. |
| `style`<br>`CScaffoldStyle?` | `null` | Changes the look of this page only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CScaffold.slivers

Creates a page from `slivers`.  They get the same padding and spacing as other pages. Wrap a sliver in `CBleed` to reach the edges of the screen. Pinned slivers stop below the app bar.

| Parameter | Default | Description |
| --- | --- | --- |
| `slivers`<br>`List<Widget>` | **Required** | The content as slivers. |
| `title`<br>`String?` | `null` | The title of the page. Short for an `appBar` with only a title, `leading` and `actions`. |
| `leading`<br>`Widget?` | `null` | Replaces the automatic back button next to `title`. |
| `actions`<br>`List<Widget>` | `const []` | Controls next to `title`. |
| `appBar`<br>`CAppBar?` | `null` | The top bar, for more control than `title` gives. |
| `bottomBar`<br>`Widget?` | `null` | Usually a `CNavigationBar`, which moves to a rail at the leading edge from 720 logical pixels wide. It goes behind the keyboard. |
| `footer`<br>`Widget?` | `null` | Stays at the bottom of the page, above the keyboard. For the main action of a page. |
| `floating`<br>`Widget?` | `null` | Floats above the end of the page. |
| `onRefresh`<br>`Future<void> Function()?` | `null` | Adds pull to refresh. |
| `refreshController`<br>`CRefreshController?` | `null` | Refreshes from code, such as a button. Needs `onRefresh`. |
| `controller`<br>`ScrollController?` | `null` | Controls the scroll position of the page. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | Replaces the padding of `style`. |
| `spacing`<br>`double?` | `null` | Replaces the spacing of `style`. |
| `hideBarsOnScroll`<br>`bool` | `false` | Whether the bars make room while scrolling down. They come back when scrolling up. |
| `resizeToAvoidBottomInset`<br>`bool` | `true` | Whether the page gets shorter to make room for the keyboard. Otherwise, the keyboard covers the end of it. |
| `style`<br>`CScaffoldStyle?` | `null` | Changes the look of this page only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CScaffold.custom

Creates a page around any `child`, without scrolling or padding.  The child fills the screen, behind the bars. A `ListView` in it makes room for them by itself, and `SafeArea` does so for anything else.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | Fills the page. |
| `title`<br>`String?` | `null` | The title of the page. Short for an `appBar` with only a title, `leading` and `actions`. |
| `leading`<br>`Widget?` | `null` | Replaces the automatic back button next to `title`. |
| `actions`<br>`List<Widget>` | `const []` | Controls next to `title`. |
| `appBar`<br>`CAppBar?` | `null` | The top bar, for more control than `title` gives. |
| `bottomBar`<br>`Widget?` | `null` | Usually a `CNavigationBar`, which moves to a rail at the leading edge from 720 logical pixels wide. It goes behind the keyboard. |
| `footer`<br>`Widget?` | `null` | Stays at the bottom of the page, above the keyboard. For the main action of a page. |
| `floating`<br>`Widget?` | `null` | Floats above the end of the page. |
| `hideBarsOnScroll`<br>`bool` | `false` | Whether the bars make room while scrolling down. They come back when scrolling up. |
| `resizeToAvoidBottomInset`<br>`bool` | `true` | Whether the page gets shorter to make room for the keyboard. Otherwise, the keyboard covers the end of it. |
| `style`<br>`CScaffoldStyle?` | `null` | Changes the look of this page only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CScaffoldStyle

The look of a `CScaffold`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `background`<br>`CColor?` | `null` | The color behind the page and its bars. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. By default 20 at the sides, 32 on wide screens, and 16 above and below. |
| `spacing`<br>`double?` | `null` | The space between children. 16 by default. |
| `maxWidth`<br>`double?` | `null` | The content stays centered and this wide on large screens. 640 by default. `double.infinity` turns it off. |
| `motion`<br>`CSpring?` | `null` | How bars and floating actions come and go. |



### CBleed

Lets one child of a page ignore the page's side padding, such as a photo or a horizontal list.

Creates a full-width child.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The widget below this widget in the tree. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CScrollColumn

A scrolling column for a tab or pane with its own viewport.  Children take the full width. With a bounded height, `Spacer` and `Expanded` share any room left over. Longer content scrolls.

Creates a vertical scroll view for a small number of children.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | The content from top to bottom. |
| `controller`<br>`ScrollController?` | `null` | Controls the scroll position. |
| `padding`<br>`EdgeInsetsGeometry` | `EdgeInsets.zero` | Space around the children. |
| `spacing`<br>`double` | `0` | Space between children. |
| `align`<br>`MainAxisAlignment` | `MainAxisAlignment.start` | How to distribute free space. |
| `keyboardDismissBehavior`<br>`ScrollViewKeyboardDismissBehavior` | `ScrollViewKeyboardDismissBehavior.onDrag` | When to close the keyboard. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CScrollRow

A horizontal strip that can be dragged with a finger or mouse.

Creates a horizontal scroll view for a small number of children.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | The content in reading order. |
| `controller`<br>`ScrollController?` | `null` | Controls the scroll position. |
| `padding`<br>`EdgeInsetsGeometry` | `EdgeInsets.zero` | Space at the ends and around the row. |
| `spacing`<br>`double` | `0` | Space between children. |
| `shadow`<br>`bool` | `false` | Fade the edges that have more content. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CScrollShadow

Fades the edges of one scroll view wherever more content is out of sight. Follows the scroll direction, including reversed lists and RTL rows.

Wrap a vertical or horizontal scroll view.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The scroll view. |
| `extent`<br>`double` | `24` | How far the fade reaches into the viewport, in logical pixels. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


