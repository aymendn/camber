# Page transitions

Push a screen with a transition and back gesture suited to the current platform.

## Usage

```dart
Navigator.push(
  context,
  CPageRoute<void>(builder: (context) => const Details()),
);
```

## Choose a transition

Without one, pages slide on iOS, where dragging from the edge goes back. On Android they rise and follow the back gesture. Elsewhere they fade. Set `transition` to `.slide`, `.rise`, `.fade` or `.zoom` to decide yourself.

Describe your own by what the page looks like before it arrives:

```dart
CPageRoute<void>(
  transition: const .new(opacity: 0, scale: .8, blur: 12),
  builder: (context) => const Details(),
)
```

For a task of its own, such as writing a message, pass `fullscreenDialog: true`. With `.slide`, it comes up from the bottom. The page below only moves aside for a page that slides in from the side.

To change every page, set `CMotion.page` in the [theme](motion.md).

## Named routes and routers

`CApp` uses the same transitions for `routes`. With a declarative router, return a `CPage`. See [using go_router](go-router.md). In a `WidgetsApp` of your own, pass `CPageRoute.from` as `pageRouteBuilder`.

## API

### CPageRoute

A page that comes in the way users of each platform expect.

Creates a route.

| Parameter | Default | Description |
| --- | --- | --- |
| `builder`<br>`WidgetBuilder` | **Required** | Builds the page. |
| `transition`<br>`CTransition?` | `null` | How the page comes in and leaves. By default, `CMotion.page` in the theme decides. |
| `maintainState`<br>`bool` | `true` |  |
| `settings`<br>`RouteSettings?` | `null` |  |
| `fullscreenDialog`<br>`bool` | `false` | {@template flutter.widgets.PageRoute.fullscreenDialog} Whether this page route is a full-screen dialog. |



### CPage

The `Page` version of `CPageRoute`, for `Navigator.pages` and routers.

Creates a page.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The content. |
| `transition`<br>`CTransition?` | `null` | How the page comes in and leaves. By default, `CMotion.page` in the theme decides. |
| `maintainState`<br>`bool` | `true` | See `ModalRoute.maintainState`. |
| `fullscreenDialog`<br>`bool` | `false` | See `PageRoute.fullscreenDialog`. |
| `key`<br>`LocalKey?` | `null` | The key associated with this page. |
| `name`<br>`String?` | `null` | The name of the route (e.g., "/settings"). |
| `arguments`<br>`Object?` | `null` | The arguments passed to this route. |
| `restorationId`<br>`String?` | `null` | Restoration ID to save and restore the state of the `Route` configured by this page. |
| `canPop`<br>`bool` | `true` | When false, blocks the associated route from being popped. |
| `onPopInvoked`<br>`PopInvokedWithResultCallback<T>` | `_defaultPopInvokedHandler` | Called after a pop on the associated route was handled. |



### CTransition

How something arrives and leaves.  Describe what it looks like before it is there:

Creates a transition from the look before arriving.

| Parameter | Default | Description |
| --- | --- | --- |
| `opacity`<br>`double` | `1` | The opacity before arriving. |
| `scale`<br>`double` | `1` | The scale before arriving. |
| `offset`<br>`Offset` | `Offset.zero` | Where it comes from, as a fraction of its own size.  `Offset(1, 0)` is the end side, so it mirrors in right-to-left languages. `Offset(0, 1)` is below. |
| `turns`<br>`double` | `0` | The rotation before arriving. 1 is a full turn. |
| `blur`<br>`double` | `0` | The blur before arriving, in logical pixels. |
| `alignment`<br>`AlignmentGeometry` | `Alignment.center` | Where `scale` and `turns` pivot around. |
| `spring`<br>`CSpring` | `CSpring.move` | The movement. |

#### CTransition.custom

Draws every frame yourself.  Use a static or top-level function as `builder` to keep it const.

| Parameter | Default | Description |
| --- | --- | --- |
| `builder`<br>`CTransitionBuilder` | **Required** | Replaces all of the above. |
| `spring`<br>`CSpring` | `CSpring.move` | The movement. |


