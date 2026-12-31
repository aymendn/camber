# Carousel

Swipe through slides, one at a time.

## Usage

```dart
CCarousel(
  children: [for (final photo in photos) PhotoCard(photo)],
)
```

Dots show the position. With a mouse, arrows appear on top, and the arrow keys work too.

## Change the shape

`aspectRatio` is the shape of a slide. With `fraction: .8`, the next slide peeks in from the side.

## Move by itself

```dart
CCarousel(
  loop: true,
  autoplay: const Duration(seconds: 5),
  semanticLabel: 'Offers',
  children: offers,
)
```

It pauses while someone touches it or points at it, and does not start when the device asks for less motion.

## API

### CCarousel

Slides to swipe through, one at a time.

Creates a carousel.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | The slides. Each one fills its place. |
| `aspectRatio`<br>`double` | `16 / 9` | The width divided by the height. |
| `fraction`<br>`double` | `1` | How much of the width a slide takes. With less than 1, the next ones peek in from the sides. |
| `loop`<br>`bool` | `false` | Whether the first slide comes after the last one. |
| `autoplay`<br>`Duration?` | `null` | How long to show each slide before moving on. Null waits for the user.  It pauses while someone touches or points at it, and stays still for screen readers and with reduced motion. |
| `dots`<br>`bool` | `true` | Whether to show the dots. |
| `initialIndex`<br>`int` | `0` | The slide to start with. |
| `onChanged`<br>`ValueChanged<int>?` | `null` | Called with the slide that came into view. |
| `semanticLabel`<br>`String?` | `null` | Names the carousel for screen readers. |
| `style`<br>`CCarouselStyle?` | `null` | Changes the look of this carousel only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CCarouselStyle

The look of a `CCarousel`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `dot`<br>`CPartStyle?` | `null` | Each dot below the slides. It is `selected` for the visible one. |
| `arrow`<br>`CPartStyle?` | `null` | The buttons that a mouse makes appear. |
| `gap`<br>`double?` | `null` | The space between slides. |


