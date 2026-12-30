# Camber

> [!WARNING]
> **Work in progress.** Camber is in early development, so expect breaking changes.

A premium Flutter UI kit with polished, native-feeling components and fluid animations. Built from scratch, without Material or Cupertino.

[Docs](https://aymendn.github.io/camber/docs/) · [Playground](https://aymendn.github.io/camber/playground/)

![Components built with Camber](https://raw.githubusercontent.com/aymendn/camber/main/brand/showcase-light.png)

## Getting started

Put a `CThemeRoot` above the navigator, then use the components anywhere below.

```dart
final themes = CThemeController();

WidgetsApp(
  pageRouteBuilder: CPageRoute.from,
  builder: (context, child) => CThemeRoot(controller: themes, child: child!),
  // ...
);
```

```dart
CButton(
  onPressed: () => CThemeController.of(context).mode = CThemeMode.dark,
  child: const Text('Go dark'),
);
```

The [docs](https://aymendn.github.io/camber/docs/) cover every component, with live examples.

## Theming

Change the whole app:

```dart
themes.theme = CThemeFamily.accent(const Color(0xFF7C3AED));
```

Change one part of the screen. Everything else keeps following the app, and so do dialogs opened from there:

```dart
CTheme.override(
  (theme) => theme.withAccent(pink),
  child: const CheckoutCard(),
);
```

Change a component everywhere below, or only some of them:

```dart
CTheme.override(
  (theme) => theme
      .withStyle(const CButtonStyle(radius: 8))
      .withStyle(const CButtonStyle(height: 60), when: CSize.lg),
  child: const CheckoutCard(),
);
```

Change a single one:

```dart
CButton(
  style: const CButtonStyle(radius: 8),
  onPressed: save,
  child: const Text('Save'),
);
```

Styles are partial: whatever you leave out still comes from the theme.

## Bottom sheet

```dart
final accepted = await showCSheet<bool>(
  context: context,
  detents: const [.fraction(.5), .fraction(1)],
  builder: (context) => CSheet(
    title: const Text('Terms of service'),
    actions: [
      CButton(
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Accept'),
      ),
    ],
    child: const Terms(),
  ),
);
```

- `detents` are the heights it rests at: `.fit` (the default), `.peek`, `.fraction(.5)` or `.height(300)`.
- Lists move together with the sheet. For a `ListView`, set `childScrolls: true` and don't give it a controller.
- `variant: .floating` puts space around it.
- `barrier: .blur` blurs the page, and `.none` leaves it usable.
- `CSheetController.of(context)` moves the sheet from inside, and lets other things move along with it.

## Select, menu and popover

```dart
CSelect<String>(
  label: 'Country',
  value: country,
  onChanged: (value) => setState(() => country = value),
  searchable: true,
  options: const [
    CSelectOption(value: 'jp', label: 'Japan'),
    CSelectOption(value: 'ma', label: 'Morocco'),
  ],
);
```

A select opens in a sheet on phones and in a menu on larger screens. Set `presentation` to always use one of them.

```dart
CMenu(
  items: [
    CMenuItem(onPressed: rename, child: const Text('Rename')),
    CMenuItem(danger: true, onPressed: delete, child: const Text('Delete')),
  ],
  builder: (context, menu) =>
      CButton(onPressed: menu.toggle, child: const Text('Options')),
);
```

- `CPopover` works the same way, with any `content`.
- `CTooltip` explains a button on hover, focus or long press.
- They follow the button as the page scrolls, flip when there is no room, and stay above the keyboard.

## App structure

```dart
CScaffold(
  body: CustomScrollView(
    slivers: [
      const CAppBar.sliver(title: Text('Inbox')),
      messages,
    ],
  ),
  bottomBar: CNavigationBar(
    value: folder,
    onChanged: select,
    destinations: folders,
  ),
);
```

- The large title shrinks into the bar as the page scrolls, and content passes under both bars.
- On wide screens, the navigation bar becomes a rail at the side.
- `CRefresh` adds pull to refresh to a list. `CSwipeActions` puts actions behind its rows.

## Dates and numbers

```dart
CDateField.range(
  label: 'Vacation',
  value: dates,
  onChanged: (value) => setState(() => dates = value),
);
```

- `CDateField` opens a calendar in a sheet on phones and in a popover on larger screens. `CCalendar` shows it in the page.
- `CNumberField(value: guests, min: 1, max: 8, onChanged: …)` can be typed in or changed in steps.

## Toast

```dart
final toast = showCToast(
  context: context,
  duration: null,
  toast: const CToast(loading: true, title: Text('Uploading…')),
);
await upload();
toast.update(const CToast(color: .success, title: Text('Uploaded')));
```

Without a `duration`, a toast leaves after a few seconds. Outside of a widget, use `navigatorKey.currentContext!`.

## Text

- `CTextField(maxLines: 8, maxLength: 500)` is a text area that grows and counts characters.
- `COtpField(onCompleted: verify)` takes a code. It can be pasted, or filled in by the system.

## Pages

`CPageRoute` slides in on iOS, where dragging from the edge goes back. On Android it rises, and follows the back gesture. On the web and desktop it fades.

```dart
Navigator.push(context, CPageRoute(builder: (context) => const Details()));
```

`CPageRoute.from`, used in the setup above, does the same for named routes. For routers with a list of pages, such as go_router, use `CPage`.

## Font

Text is set in [Inter](https://rsms.me/inter), which comes with the package. iOS and macOS apps use San Francisco instead. To use your own font:

```dart
themes.theme = themes.theme.map(
  (theme) => theme.copyWith(
    typography: const CTypography(fontFamily: 'MyFont'),
  ),
);
```
