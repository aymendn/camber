---
title: Your own component
group: Theming
order: 4
description: "Make components that follow the theme like the ones that come with Camber."
---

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

<Api name="CSurface"/>

<Api name="CPressable"/>

<Api name="CPressFeedback"/>

<Api name="CPartStyle"/>
