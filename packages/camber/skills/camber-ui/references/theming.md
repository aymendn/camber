# Theming

Change one value for the whole app, or one detail of one button.

## Change the whole app

A `CThemeData` says what is different about your design. Leave out the rest.

```dart
CApp(
  theme: const CThemeData(
    accent: .orange,
    radius: 8,
    density: .comfortable,
    headingFont: 'Fraunces',
    motion: .lively,
  ),
  home: const HomePage(),
)
```

Every component works out its look from these values, so one change reaches all of them. `radius` is the radius of buttons and cards, and smaller parts scale with it.

Try values in the [playground](https://aymendn.github.io/camber/playground/) and press **Copy this theme** to get the code.

## Pick colors

A `CColor` is a name, one of your own colors, or one for each mode:

```dart
const CThemeData(
  accent: .violet,
  success: .new(0xFF0F766E),
  background: .adaptive(light: .new(0xFFFAF6F0), dark: .new(0xFF1A1410)),
)
```

Hover colors, soft backgrounds and readable text are worked out from the one you pick. Use `.from(color)` for a Flutter `Color`, such as `Colors.red`.

## Change only one mode

`light`, `dark` and `highContrast` take the same values, on top of the others.

```dart
const CThemeData(
  accent: .blue,
  dark: .new(accent: .teal, background: .black),
)
```

## Change all components of a kind

Add styles to the theme. Set only what is different, for every button or for some of them:

```dart
const CThemeData(
  styles: [
    CButtonStyle(
      radius: .full,
      sizes: {.lg: .new(height: 60)},
      variants: {.outline: .new(border: .new(.accent, width: 2))},
    ),
    CFieldStyle(radius: .sm),
    CCardStyle(shadow: .none, border: .new(.border)),
  ],
)
```

`CFieldStyle` changes all fields at once, and `CMenuStyle` all menus.

## Change one component

`color` is enough most of the time. `style` takes the same type as the theme, down to each state:

```dart
CButton(
  'Buy now',
  onPressed: buy,
  style: const .new(
    color: .pink,
    radius: .full,
    hovered: .new(scale: 1.03),
    pressed: .new(background: .black),
  ),
)
```

The styles are plain constants, so give one you use often a name.

## Change part of the screen

```dart
CTheme(
  data: const .new(accent: .violet, radius: 0),
  child: checkout,
)
```

Everything else keeps following the app. Dialogs and sheets opened from there look the same as the part they came from. `CTheme(mode: .dark, child: hero)` keeps a part dark.

## What wins

1. The component’s own look
2. `styles` in the theme, in order
3. Every `CTheme` around it, from the outside in
4. Its own parameters, such as `color`
5. Its `style`

Inside one style, the size wins over the general part, the variant over the size, and the state over all of them.

## Style the parts

Components with more than one part name them in their style. Every part is a `CPartStyle`, so there is one thing to learn:

```dart
CSwitch(
  value: on,
  onChanged: toggle,
  style: const .new(
    track: .new(
      background: .neutral,
      selected: .new(background: .success),
    ),
    thumb: .new(radius: .sm),
  ),
)
```

## Read the values

```dart
Text(
  'Order total',
  style: context.text.lg.semibold.copyWith(color: context.colors.muted),
)
```

`context.colors` has the final colors as Flutter colors, and `context.text` the text styles. `CTheme.of(context)` has everything.

## Add your own values

Put an object of your own type into `extensions`:

```dart
class ChartColors {
  const ChartColors({required this.gain, required this.loss});

  final CColor gain;
  final CColor loss;
}

const theme = CThemeData(
  extensions: [ChartColors(gain: .green, loss: .red)],
);
```

Read it with `CTheme.extension<ChartColors>(context).gain.resolve(context.colors)`.

## Haptics

Camber requests haptic feedback in Android and iOS apps by default. Use `CThemeData(haptics: .off)` to silence a screen or the whole app. Use `.on` to request feedback on other platforms too. The device decides whether to play it.

Selection controls request a selection click. Filled and soft buttons use a light impact. Danger buttons use a medium impact. Override one button with `haptic: .none`, `.selection`, `.light` or `.medium`. The theme can silence all four.

## API

### CThemeData

A design. Say only what you want to change, for light and dark at once.

Creates a design. Everything you leave out keeps its current value, which is Camber's default at the top of an app.

| Parameter | Default | Description |
| --- | --- | --- |
| `accent`<br>`CColor?` | `null` | The brand color. |
| `accentForeground`<br>`CColor?` | `null` | Text and icons on `accent`. By default white or black, whichever reads better. |
| `neutral`<br>`CColor?` | `null` | The gray of neutral controls. |
| `success`<br>`CColor?` | `null` | Something went well. |
| `warning`<br>`CColor?` | `null` | Something needs attention. |
| `danger`<br>`CColor?` | `null` | Something failed or is destructive. |
| `background`<br>`CColor?` | `null` | The page. |
| `surface`<br>`CColor?` | `null` | Cards and other raised content. |
| `overlay`<br>`CColor?` | `null` | Dialogs, sheets and menus. The same as `surface` unless set. |
| `field`<br>`CColor?` | `null` | Text fields, checkboxes and radios. The same as `surface` unless set. |
| `foreground`<br>`CColor?` | `null` | Text and icons. |
| `muted`<br>`CColor?` | `null` | Secondary text. |
| `border`<br>`CColor?` | `null` | Outlines. |
| `separator`<br>`CColor?` | `null` | Hairlines between content. The same as `border` unless set. |
| `backdrop`<br>`CColor?` | `null` | The scrim behind dialogs and sheets. |
| `radius`<br>`double?` | `null` | The radius of buttons and cards. Everything else scales with it. 0 is sharp, and 24 is the default. |
| `density`<br>`CDensity?` | `null` | How much room controls take. |
| `breakpoints`<br>`CBreakpoints?` | `null` | Widths at which responsive layouts change. |
| `shadows`<br>`CShadows?` | `null` | How raised elements look. |
| `motion`<br>`CMotion?` | `null` | How things move. |
| `haptics`<br>`CHaptics?` | `null` | Where to send system feedback. Defaults to mobile apps. |
| `disabledOpacity`<br>`double?` | `null` | How see-through disabled controls are. .5 by default. |
| `font`<br>`String?` | `null` | The font of all text. |
| `headingFont`<br>`String?` | `null` | The font of titles. |
| `codeFont`<br>`String?` | `null` | The font of code. |
| `typography`<br>`CTypography?` | `null` | Changes to the text sizes. |
| `icons`<br>`CIcons?` | `null` | Your own icons inside of Camber's components. |
| `light`<br>`CThemeData?` | `null` | More changes for light mode. |
| `dark`<br>`CThemeData?` | `null` | More changes for dark mode. |
| `highContrast`<br>`CThemeData?` | `null` | More changes when the device asks for more contrast. |
| `styles`<br>`List<CStyle<dynamic>>` | `const []` | Styles for all components of a kind, such as `CButtonStyle`. |
| `extensions`<br>`List<Object>` | `const []` | Your own values, one of each type. Read them with `CTheme.extension`. |



### CTheme

Changes the theme for the widgets below it.

Puts `data` on top of the theme above.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The widgets that use this theme. |
| `data`<br>`CThemeData?` | `null` | What changes. Null changes nothing. |
| `mode`<br>`CThemeMode?` | `null` | Light or dark. Null means the same as above. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CColor

A color: a fixed one, or a role that the theme fills in.

Any Flutter `Color`.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`Color` | **Required** |  |

One color for light mode and one for dark mode.

| Parameter | Default | Description |
| --- | --- | --- |
| `light`<br>`CColor` | **Required** |  |
| `dark`<br>`CColor` | **Required** |  |



### CPartStyle

The look of one box of a component, such as the thumb of a switch or an item of a menu. The same type for every part of every component.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | Text and icons. Without it, they get a color that is readable on the `background`. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `shadow`<br>`CShadow?` | `null` | The elevation. |
| `radius`<br>`CRadius?` | `null` | The corners. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. |
| `size`<br>`Size?` | `null` | The size. An infinite width or height is as large as possible. |
| `text`<br>`TextStyle?` | `null` | The font. Its color is ignored in favor of `foreground`. |
| `hovered`<br>`CStateStyle?` | `null` | While a mouse is over it. |
| `focused`<br>`CStateStyle?` | `null` | While it has the keyboard focus. |
| `pressed`<br>`CStateStyle?` | `null` | While it is held down. |
| `selected`<br>`CStateStyle?` | `null` | While it is chosen, checked or on. |
| `disabled`<br>`CStateStyle?` | `null` | While it can't be used. |



### CStateStyle

What changes in one state, such as hovered. The same type for every state of every component.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`CColor?` | `null` | The main color. The background and text follow from it. |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | Text and icons. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `shadow`<br>`CShadow?` | `null` | The elevation. |
| `opacity`<br>`double?` | `null` | How see-through it is. |
| `scale`<br>`double?` | `null` | The size it is drawn at. |



### CRadius

How round corners are: a step of the theme's scale, or a fixed size.

The same size on all corners, in logical pixels.

| Parameter | Default | Description |
| --- | --- | --- |
| `radius`<br>`double` | **Required** |  |

A size for each corner, in logical pixels.

| Parameter | Default | Description |
| --- | --- | --- |
| `topStart`<br>`double` | `null` |  |
| `topEnd`<br>`double` | `null` |  |
| `bottomStart`<br>`double` | `null` |  |
| `bottomEnd`<br>`double` | `null` |  |

A part of the theme's radius. 1 is the radius of a button.

| Parameter | Default | Description |
| --- | --- | --- |
| `factor`<br>`double` | **Required** |  |



### CBorder

The outline of a box.

Creates an outline, drawn inside of the box.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`CColor` | **Required** | The color of the line. |
| `width`<br>`double` | `1` | How thick it is, in logical pixels. |



### CShadow

How far a box is lifted off the page.

Any shadows.

| Parameter | Default | Description |
| --- | --- | --- |
| `_shadows`<br>`List<BoxShadow>` | **Required** |  |



### CDensity

How much room controls take.

| Value | Meaning |
| --- | --- |
| `compact` | Smaller controls, for dense tools used with a mouse. |
| `regular` | The default. |
| `comfortable` | Larger controls. |


### CThemeRoot

The theme of the whole app. `CApp` has one already. In another kind of app, place it above the navigator:

Creates the root theme.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The app. |
| `theme`<br>`CThemeData?` | `null` | Your design. Null is Camber's default. |
| `mode`<br>`CThemeMode` | `CThemeMode.system` | The mode to start with, such as the one you saved last time. Changing it later switches the app. |
| `onModeChanged`<br>`ValueChanged<CThemeMode>?` | `null` | Called when something in the app sets `context.themeMode`. Save it here. |
| `transition`<br>`CThemeTransition` | `CThemeTransition.fade` | How changes are animated. Skipped when the device asks for reduced motion. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


