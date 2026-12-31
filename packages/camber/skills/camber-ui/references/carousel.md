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

## Many slides

`CCarousel.builder` builds slides when they are needed. `height` replaces `aspectRatio`, and `arrows: .always` keeps the arrows visible for everyone:

```dart
CCarousel.builder(
  itemCount: photos.length,
  itemBuilder: (context, index) => PhotoCard(photos[index]),
  height: 200,
  arrows: .always,
)
```

A `CCarouselController` moves it from your code.

## API

### CCarousel

Slides to swipe through, one at a time.

Creates a carousel.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | The slides. Each one fills its place. |
| `aspectRatio`<br>`double` | `16 / 9` | The width divided by the height. |
| `height`<br>`double?` | `null` | A fixed height, in place of `aspectRatio`. |
| `fraction`<br>`double` | `1` | How much of the width a slide takes. With less than 1, the next ones peek in from the sides. |
| `loop`<br>`bool` | `false` | Whether the first slide comes after the last one. |
| `autoplay`<br>`Duration?` | `null` | How long to show each slide before moving on. Null waits for the user.  It pauses while someone touches it, points at it or moves through it with the keyboard, and stays still for screen readers and with reduced motion. |
| `dots`<br>`bool` | `true` | Whether to show the dots. |
| `arrows`<br>`CCarouselArrows` | `CCarouselArrows.hover` | When to show the arrows. |
| `initialIndex`<br>`int` | `0` | The slide to start with. |
| `controller`<br>`CCarouselController?` | `null` | Moves it from your code. |
| `onChanged`<br>`ValueChanged<int>?` | `null` | Called with the slide that came into view. |
| `semanticLabel`<br>`String?` | `null` | Names the carousel for screen readers. |
| `style`<br>`CCarouselStyle?` | `null` | Changes the look of this carousel only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CCarousel.builder

Creates a carousel that builds each slide when it is close, for many of them.

| Parameter | Default | Description |
| --- | --- | --- |
| `itemCount`<br>`int` | **Required** | How many slides `itemBuilder` makes. |
| `itemBuilder`<br>`IndexedWidgetBuilder` | **Required** | Builds a slide. |
| `aspectRatio`<br>`double` | `16 / 9` | The width divided by the height. |
| `height`<br>`double?` | `null` | A fixed height, in place of `aspectRatio`. |
| `fraction`<br>`double` | `1` | How much of the width a slide takes. With less than 1, the next ones peek in from the sides. |
| `loop`<br>`bool` | `false` | Whether the first slide comes after the last one. |
| `autoplay`<br>`Duration?` | `null` | How long to show each slide before moving on. Null waits for the user.  It pauses while someone touches it, points at it or moves through it with the keyboard, and stays still for screen readers and with reduced motion. |
| `dots`<br>`bool` | `true` | Whether to show the dots. |
| `arrows`<br>`CCarouselArrows` | `CCarouselArrows.hover` | When to show the arrows. |
| `initialIndex`<br>`int` | `0` | The slide to start with. |
| `controller`<br>`CCarouselController?` | `null` | Moves it from your code. |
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



### CCarouselController

Moves a `CCarousel` from your code, and tells you when it moved.



### CCarouselArrows

When a `CCarousel` shows the arrows at its sides.

| Value | Meaning |
| --- | --- |
| `hover` | While a mouse is over it. |
| `always` | All the time. |
| `never` | Not at all. |

