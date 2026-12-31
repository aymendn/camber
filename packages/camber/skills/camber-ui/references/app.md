# App

The start of an app, with a theme and pages.

## Usage

```dart
void main() => runApp(const CApp(home: HomePage()));
```

`CApp` puts your theme above the navigator, so pages, dialogs and sheets share it. It also gives every page the [transition](page-transitions.md) of the platform.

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

`CApp.router` takes the `routerConfig` of a package such as [go_router](go-router.md).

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

### CApp

The start of an app: a theme, pages, and everything Flutter needs around them.

Creates an app. Give its first page as `home`, or as `'/'` in `routes`.

| Parameter | Default | Description |
| --- | --- | --- |
| `home`<br>`Widget?` | `null` | The first page. |
| `theme`<br>`CThemeData?` | `null` | Your design. Null is Camber's default. |
| `mode`<br>`CThemeMode` | `CThemeMode.system` | The mode to start with, such as the one you saved last time. |
| `onModeChanged`<br>`ValueChanged<CThemeMode>?` | `null` | Called when something in the app sets `context.themeMode`. Save it here. |
| `transition`<br>`CThemeTransition` | `CThemeTransition.fade` | How a change of theme is animated. |
| `title`<br>`String` | `''` | The name of the app, for the device. |
| `navigatorKey`<br>`GlobalKey<NavigatorState>?` | `null` | Opens pages without a context. |
| `navigatorObservers`<br>`List<NavigatorObserver>` | `const []` | Told about every page that opens and closes, such as for analytics. |
| `routes`<br>`Map<String, WidgetBuilder>` | `const {}` | Pages by name, for `Navigator.pushNamed`. |
| `onGenerateRoute`<br>`RouteFactory?` | `null` | Makes the page for a name that is not in `routes`. |
| `onUnknownRoute`<br>`RouteFactory?` | `null` | Makes the page for a name that nothing else knows, such as "not found". |
| `initialRoute`<br>`String?` | `null` | The name of the first page. The one the device asks for, or `'/'`, if you leave it out. |
| `restorationScopeId`<br>`String?` | `null` | Turns on restoring the state of the app after the device closed it. |
| `scrollBehavior`<br>`ScrollBehavior?` | `null` | How everything in the app scrolls, such as which devices can drag. |
| `builder`<br>`TransitionBuilder?` | `null` | Wraps every page. It is inside of the theme. |
| `locale`<br>`Locale?` | `null` | The language, instead of the one of the device. |
| `supportedLocales`<br>`Iterable<Locale>` | `const [Locale('en', 'US')]` | The languages your app has. |
| `localizationsDelegates`<br>`Iterable<LocalizationsDelegate<Object?>>?` | `null` | Where translations come from. |
| `debugShowCheckedModeBanner`<br>`bool` | `false` | Whether to show Flutter's banner in debug mode. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CApp.router

Creates an app for a router package, such as go_router.  Use `CPage` for its pages to get the same transitions.

| Parameter | Default | Description |
| --- | --- | --- |
| `routerConfig`<br>`RouterConfig<Object>` | **Required** | From your router package. |
| `theme`<br>`CThemeData?` | `null` | Your design. Null is Camber's default. |
| `mode`<br>`CThemeMode` | `CThemeMode.system` | The mode to start with, such as the one you saved last time. |
| `onModeChanged`<br>`ValueChanged<CThemeMode>?` | `null` | Called when something in the app sets `context.themeMode`. Save it here. |
| `transition`<br>`CThemeTransition` | `CThemeTransition.fade` | How a change of theme is animated. |
| `title`<br>`String` | `''` | The name of the app, for the device. |
| `restorationScopeId`<br>`String?` | `null` | Turns on restoring the state of the app after the device closed it. |
| `scrollBehavior`<br>`ScrollBehavior?` | `null` | How everything in the app scrolls, such as which devices can drag. |
| `builder`<br>`TransitionBuilder?` | `null` | Wraps every page. It is inside of the theme. |
| `locale`<br>`Locale?` | `null` | The language, instead of the one of the device. |
| `supportedLocales`<br>`Iterable<Locale>` | `const [Locale('en', 'US')]` | The languages your app has. |
| `localizationsDelegates`<br>`Iterable<LocalizationsDelegate<Object?>>?` | `null` | Where translations come from. |
| `debugShowCheckedModeBanner`<br>`bool` | `false` | Whether to show Flutter's banner in debug mode. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CThemeMode

Light, dark, or whatever the device is set to.

| Value | Meaning |
| --- | --- |
| `system` | Follow the device setting. |
| `light` | Always light. |
| `dark` | Always dark. |


### CThemeTransition

How the whole app moves from one theme to the next.

| Value | Meaning |
| --- | --- |
| `none` | The new theme appears at once. |
| `fade` | The old theme fades out. |
| `reveal` | The new theme grows out of the last touch. |

