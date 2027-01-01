---
title: Scaffold
group: App structure
order: 1
description: "Build a whole page: bars, scrolling, safe areas, keyboard, padding and spacing."
example: scaffold
demo: 0
---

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

Put a [navigation bar](docs/navigation-bar/) in a `CScaffold.custom`, and give each section a scaffold of its own. At 720 logical pixels wide the bar moves to the leading edge as a rail. Tapping the current section scrolls it to the top.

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

`onRefresh` adds pull to refresh. A `refreshController` starts the same thing from a button. See [pull to refresh](docs/pull-to-refresh/).

## Let the keyboard cover the page

The page gets shorter for the keyboard. Set `resizeToAvoidBottomInset: false` when it should stay, for example behind a map.

## API

<Api name="CScaffold"/>

<Api name="CScaffoldStyle"/>

<Api name="CBleed"/>

<Api name="CScrollColumn"/>

<Api name="CScrollRow"/>

<Api name="CScrollShadow"/>
