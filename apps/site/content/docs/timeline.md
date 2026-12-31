---
title: Timeline
group: Display
order: 11
description: "Show events in sequence with markers, timestamps and details."
example: timeline
demo: 0
---

## Show a delivery history

```dart
const CTimeline(
  items: [
    CTimelineItem(
      'Delivered',
      description: 'Left at reception',
      trailing: Text('14:25'),
      color: .success,
    ),
    CTimelineItem('Out for delivery', trailing: Text('08:10')),
    CTimelineItem('Order packed', color: .muted),
  ],
)
```

Events appear in the order you supply. Put the latest event first for a status history, or the earliest first for a schedule.

## Add details

Use `description` for a short note and `child` for richer content such as a photo or [card](docs/card/). The connector follows the height of each event. Adjust `spacing` to change the gap between events.

## Customize markers

Set `color` to tint the dot or provide a `marker` of any size. The line stops before each marker, and the events line up beside the widest one. `lineColor` tints the line to the next event. Include the status in the title so readers can follow the sequence without relying on color. For a process people move through themselves, use a [stepper](docs/stepper/).

## Change the direction

```dart
const CTimeline(
  axis: Axis.horizontal,
  items: [
    CTimelineItem('Ordered', lineColor: .accent),
    CTimelineItem('Packed'),
    CTimelineItem('Delivered', color: .muted),
  ],
)
```

Horizontal events share the width. Put the timeline in a horizontal scroll view if there are many. Set `alternate: true` to use both sides of the line. A vertical timeline narrower than 400 keeps to one side.

## Open an event

Set `onPressed` to make an event a button. Screen readers read its title and description together, or the `semanticLabel` instead.

## API

<Api name="CTimeline"/>

<Api name="CTimelineItem"/>

<Api name="CTimelineStyle"/>
