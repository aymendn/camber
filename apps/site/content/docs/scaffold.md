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

## Change the spacing

Set `padding`, `spacing` or `align` on one page. Wrap a child in `CBleed` to reach the edges of the screen. To change every page, add a style to the theme:

```dart
const CThemeData(styles: [CScaffoldStyle(spacing: 12, maxWidth: 800)])
```

## Keep actions in reach

`footer` stays at the bottom and moves up with the keyboard. `floating` hovers above the end of the page. Both animate when you add or remove them. Set `hideBarsOnScroll` to give long pages more room.

## API

<Api name="CScaffold"/>

<Api name="CScaffoldStyle"/>

<Api name="CBleed"/>
