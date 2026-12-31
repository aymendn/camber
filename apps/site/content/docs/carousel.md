---
title: Carousel
group: Display
order: 10
description: "Swipe through slides, one at a time."
example: carousel
demo: 0
---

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

<Api name="CCarousel"/>

<Api name="CCarouselStyle"/>

<Api name="CCarouselController"/>

<Api name="CCarouselArrows"/>
