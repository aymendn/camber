---
title: App
group: App structure
order: 0
description: "The start of an app, with a theme and pages."
example: showcase
demo: 0
---

## Usage

```dart
void main() => runApp(const CApp(home: HomePage()));
```

`CApp` puts your theme above the navigator, so pages, dialogs and sheets share it. It also gives every page the [transition](docs/page-transitions/) of the platform.

## Add your design

```dart
CApp(
  title: 'Bakery',
  theme: const CThemeData(accent: .orange, radius: 8),
  home: const HomePage(),
)
```

## Light and dark

The app follows the device. To let the user decide, set the mode anywhere below the app, and save it when it changes:

```dart
CApp(
  mode: savedMode,
  onModeChanged: (mode) => settings.save(mode),
  home: const HomePage(),
)
```

```dart
CButton('Go dark', onPressed: () => context.themeMode = .dark)
```

Changes fade by default. `transition: .reveal` grows from the last touch, and `.none` switches at once.

## Use a router

`CApp.router` takes the `routerConfig` of a package such as [go_router](docs/go-router/).

## Name your pages

`home` can be left out when `routes` has a page for `'/'`:

```dart
CApp(
  routes: {'/': (_) => const HomePage(), '/orders': (_) => const OrdersPage()},
  initialRoute: '/orders',
  onUnknownRoute: (_) => CPageRoute(builder: (_) => const NotFoundPage()),
)
```

`scrollBehavior` and `restorationScopeId` do the same as in Flutter's own apps. A `Hero` flies between pages without any setup.

## API

<Api name="CApp"/>

<Api name="CThemeMode"/>

<Api name="CThemeTransition"/>
