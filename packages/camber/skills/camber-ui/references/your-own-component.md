# Your own component

Make components that follow the theme like the ones that come with Camber.

## Build one

Start with a style that lists what can change, then draw it with a `CSurface`.

```dart
class PriceTagStyle extends CStyle<PriceTagStyle> {
  const PriceTagStyle({this.tag});

  final CPartStyle? tag;

  @override
  PriceTagStyle merge(PriceTagStyle closer) =>
      PriceTagStyle(tag: CPartStyle.merge(tag, closer.tag));

  @override
  List<Object?> get props => [tag];
}

class PriceTag extends StatelessWidget {
  const PriceTag(this.price, {this.style, super.key});

  final String price;
  final PriceTagStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = CTheme.style(
      context,
      const PriceTagStyle(
        tag: .new(
          background: .accent,
          radius: .full,
          padding: .symmetric(horizontal: 12, vertical: 4),
        ),
      ),
      style,
    );
    return CSurface(style: look.tag!, child: Text(price));
  }
}
```

The text is white or black, whichever reads better on the background.

## Use it like any other

It now follows the theme, and takes a style from the app or in place:

```dart
const CThemeData(styles: [PriceTagStyle(tag: .new(background: .success))])
```

## Make it interactive

`CPressable` handles touch, mouse, keyboard, focus and screen readers. Pass its state on, and the part’s `hovered`, `focused` and `pressed` styles work, with animation:

```dart
CPressable(
  onPressed: open,
  builder: (context, state) => CSurface(
    style: const .new(
      background: .surface,
      radius: .lg,
      padding: .all(16),
      hovered: .new(border: .new(.accent)),
    ),
    state: state,
    child: const Text('Open'),
  ),
)
```

## Make a child tappable

Use `CPressable.child(onPressed: save, child: const Text('Save'))` for scale, highlight feedback, keyboard activation and a light impact. Pass `feedback: .ripple` for a radial wave from the touch point, and `radius` to clip the feedback to rounded corners. Use the builder when the appearance depends on hover, focus or selection. The builder defaults to silent with `feedback: .none`. Both accept `haptic`, `feedback` and `radius`.

```dart
CPressable.child(
  onPressed: open,
  feedback: .ripple,
  radius: .lg,
  child: preview,
)
```

## API

### CSurface

Draws a `CPartStyle`: the one box that every Camber component is made of.

Creates a box.

| Parameter | Default | Description |
| --- | --- | --- |
| `style`<br>`CPartStyle` | `const CPartStyle()` | How it looks. Everything you leave out is not drawn. |
| `state`<br>`CPressState` | `CPressState.idle` | What it is going through, from the builder of a `CPressable`. |
| `clip`<br>`bool` | `false` | Whether to cut off what goes over the corners, such as an image. |
| `ring`<br>`bool` | `true` | Whether to draw the ring while it has the keyboard focus. |
| `child`<br>`Widget?` | `null` | The content. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CPressable

The base of everything that can be pressed.  It handles touch, mouse, keyboard and screen readers, and reports progress for each interaction. How that looks is up to the `builder`.

Creates a pressable. It is disabled while `onPressed` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `onPressed`<br>`VoidCallback?` | **Required** | Called when pressed, or activated from the keyboard. |
| `builder`<br>`Widget Function(BuildContext context, CPressState state)` | **Required** | Builds the content for the current state. |
| `haptic`<br>`CHaptic` | `CHaptic.none` | Feedback on activation, subject to the theme. |
| `pressedScale`<br>`double` | `.985` | The size while pressed, for something 300 wide. Smaller widgets shrink by more, so that the movement looks the same on all of them. |
| `feedback`<br>`CPressFeedback` | `CPressFeedback.none` | Visual feedback painted over the content while pressed. |
| `radius`<br>`CRadius?` | `null` | Clips `feedback` to rounded corners. |
| `selected`<br>`bool?` | `null` | Adds `WidgetState.selected` when true. |
| `button`<br>`bool` | `true` | Whether screen readers announce a button. Turn it off for controls that describe themselves, such as a switch. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `onLongPress`<br>`VoidCallback?` | `null` | Called when held down. It needs an `onPressed` too. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CPressable.child

Press feedback for content that looks the same in every state.

| Parameter | Default | Description |
| --- | --- | --- |
| `onPressed`<br>`VoidCallback?` | **Required** | Called when pressed, or activated from the keyboard. |
| `child`<br>`Widget` | **Required** |  |
| `haptic`<br>`CHaptic` | `CHaptic.light` | Feedback on activation, subject to the theme. |
| `pressedScale`<br>`double` | `.985` | The size while pressed, for something 300 wide. Smaller widgets shrink by more, so that the movement looks the same on all of them. |
| `feedback`<br>`CPressFeedback` | `CPressFeedback.highlight` | Visual feedback painted over the content while pressed. |
| `radius`<br>`CRadius?` | `null` | Clips `feedback` to rounded corners. |
| `selected`<br>`bool?` | `null` | Adds `WidgetState.selected` when true. |
| `button`<br>`bool` | `true` | Whether screen readers announce a button. Turn it off for controls that describe themselves, such as a switch. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `onLongPress`<br>`VoidCallback?` | `null` | Called when held down. It needs an `onPressed` too. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CPressFeedback

Visual feedback painted over a `CPressable` while it is pressed.

| Value | Meaning |
| --- | --- |
| `none` | Only the scale from `CPressable.pressedScale`, and whatever the builder draws. |
| `highlight` | A subtle wash over the surface while pressed. |
| `ripple` | A radial wave expanding from the touch point. |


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


