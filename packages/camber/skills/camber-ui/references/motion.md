# Motion

Change how the whole app moves, or give one thing its own animation.

## Change the whole app

Set `motion` on the theme to `.standard`, `.calm`, `.lively` or `.none`. Or change only the parts you care about:

```dart
const CThemeData(
  motion: .new(
    speed: 1.2,
    pop: .new(ms: 600, bounce: .4),
    page: .fade,
    dialog: .new(opacity: 0, scale: .8),
  ),
)
```

`press` is for presses and toggles, `move` for sheets, bars and other large things, and `pop` for badges and indicators. `page`, `dialog` and `menu` decide how those arrive. Dialogs, drawers and sheets use the theme around the context that opens them. `speed` changes these movements, but not things that loop, such as a spinner.

## Describe how something arrives

A `CTransition` says what something looks like before it is there. It works the same for pages, dialogs, menus and your own widgets:

```dart
CReveal(
  visible: saved,
  transition: CTransition.reveal,
  child: const Text('Saved'),
)
```

`CReveal` opens and closes space smoothly without overlapping nearby widgets, keeps your theme's spring on enter, and exits crisply without bouncing back into view. Pass `exit:` for a different leaving transition, or `axis: Axis.horizontal` to make room in a row.

For anything else, `CTransition.custom` takes a function that draws every frame.

## Move your own values

`CSpringBuilder` follows a target with a spring. Use `.press`, `.move` and `.pop` to match the theme, or your own `CSpring(ms: 300, bounce: .3)`. `CSpring.curve` follows a Flutter curve.

```dart
CSpringBuilder(
  target: open ? 1 : 0,
  spring: .move,
  builder: (context, value, child) =>
      Transform.rotate(angle: value * 3.14, child: child),
  child: chevron,
)
```

## Respect reduced motion

All of the above stops moving when the device asks for reduced motion, whatever the theme says. For animations you build without them, read `MediaQuery.disableAnimationsOf(context)`.

## Animate the first appearance

An initially visible `CReveal` appears immediately by default. Set `animateOnMount: true` to play the entrance the first time too. Add `delay: const Duration(milliseconds: 150)` to wait before showing it. Hiding cancels the wait. Reduced motion skips it.

## API

### CMotion

How the whole app moves.

Creates a motion. Everything you leave out keeps Camber's default.

| Parameter | Default | Description |
| --- | --- | --- |
| `press`<br>`CSpring` | `CSpring.snappy` | Presses, hovers, toggles and menus. |
| `move`<br>`CSpring` | `CSpring.smooth` | Sheets, pages, bars, accordions and everything else that is large. |
| `pop`<br>`CSpring` | `CSpring.bouncy` | Badges, sliding indicators and other playful details. |
| `page`<br>`CTransition` | `CTransition.adaptive` | How pages arrive. |
| `dialog`<br>`CTransition` | `CTransition.zoom` | How dialogs arrive. |
| `menu`<br>`CTransition?` | `null` | How menus, selects and popovers arrive. By default, they grow out of what opened them. |
| `speed`<br>`double` | `1` | 2 is twice as fast, .5 is half as fast. Only affects `press`, `move` and `pop`. |



### CSpring

One movement: how long it takes, and how much it bounces.

A spring that settles in about `ms` milliseconds.  A `bounce` of 0 never overshoots, .2 is playful and .5 is a lot.

| Parameter | Default | Description |
| --- | --- | --- |
| `ms`<br>`int` | `250` | How long it takes to settle, in milliseconds. |
| `bounce`<br>`double` | `0` | How far it overshoots. |

#### CSpring.curve

A movement that follows a curve for exactly `ms` milliseconds.

| Parameter | Default | Description |
| --- | --- | --- |
| `_curve`<br>`Curve` | **Required** |  |
| `ms`<br>`int` | `250` | How long it takes to settle, in milliseconds. |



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



### CReveal

Shows and hides `child` with a transition.

Creates a reveal.

| Parameter | Default | Description |
| --- | --- | --- |
| `visible`<br>`bool` | **Required** | Whether the child is there. |
| `child`<br>`Widget?` | **Required** | What to show. While it leaves, a null child keeps showing the last one. |
| `transition`<br>`CTransition` | `CTransition.fade` | How it arrives, and how it leaves unless `exit` is set. |
| `exit`<br>`CTransition?` | `null` | How it leaves. Defaults to a crisp, non-bouncing reverse of `transition`. |
| `axis`<br>`Axis` | `Axis.vertical` | Which dimension opens and closes when `keepSpace` is false. |
| `alignment`<br>`AlignmentGeometry?` | `null` | Where the child sits inside the space as it opens and closes.  Defaults to `AlignmentDirectional.topCenter` vertically, and `AlignmentDirectional.centerStart` horizontally. |
| `keepSpace`<br>`bool` | `false` | Whether the child leaves a gap behind instead of closing it. |
| `animateOnMount`<br>`bool` | `false` | Animate an initially visible child on its first appearance. |
| `delay`<br>`Duration` | `Duration.zero` | Wait before showing the child. Hiding is always immediate. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSpringBuilder

Rebuilds with a value that springs to `target` whenever it changes.

Creates a value that follows `target`.

| Parameter | Default | Description |
| --- | --- | --- |
| `target`<br>`double` | **Required** | Where the value goes. |
| `builder`<br>`ValueWidgetBuilder<double>` | **Required** | Builds with the current value, which can overshoot `target`. |
| `spring`<br>`CSpring` | `CSpring.press` | How it moves. |
| `child`<br>`Widget?` | `null` | A part of the result that doesn't depend on the value. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


