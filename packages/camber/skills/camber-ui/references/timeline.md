# Timeline

Show events in sequence with markers, timestamps and details.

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

Use `description` for a short note and `child` for richer content such as a photo or [card](card.md). The connector follows the height of each event. Adjust `spacing` to change the gap between events.

## Customize markers

Set `color` to tint the dot or provide a `marker` of any size. The line stops before each marker, and the events line up beside the widest one. `lineColor` tints the line to the next event. Include the status in the title so readers can follow the sequence without relying on color. For a process people move through themselves, use a [stepper](stepper.md).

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

### CTimeline

A sequence of events along a line, in the order supplied.

Connects markers across variable-height events.

| Parameter | Default | Description |
| --- | --- | --- |
| `items`<br>`List<CTimelineItem>` | **Required** | Events in display order. |
| `axis`<br>`Axis` | `Axis.vertical` | Which way the line goes. Horizontal events share the width equally. In a row that scrolls, each is up to 200 wide. |
| `alternate`<br>`bool` | `false` | Whether events take turns on both sides of the line. A vertical timeline needs a width of 400 for that, and has one side otherwise. |
| `spacing`<br>`double?` | `null` | Space between events. 24 by default. |
| `line`<br>`CColor?` | `null` | Connector color. Gray by default. |
| `style`<br>`CTimelineStyle?` | `null` | Changes the look of this timeline only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CTimelineItem

One event in a `CTimeline`.

Creates an event with an optional custom marker and body.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | Event heading. |
| `description`<br>`String?` | `null` | Detail below the heading. |
| `trailing`<br>`Widget?` | `null` | Usually a timestamp. |
| `marker`<br>`Widget?` | `null` | Replaces the dot. |
| `child`<br>`Widget?` | `null` | Additional content. |
| `color`<br>`CColor?` | `null` | Dot color. The accent by default. |
| `lineColor`<br>`CColor?` | `null` | Color of the line to the next event, such as `CColor.success` for a part that is done. |
| `onPressed`<br>`VoidCallback?` | `null` | Called when the event is pressed. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers instead of the heading and detail, for example to say what the color means. |



### CTimelineStyle

The look of a `CTimeline`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `marker`<br>`CPartStyle?` | `null` | The dot. Its fill is the color of the event, if there is one. |
| `line`<br>`CColor?` | `null` | Connector color. |
| `title`<br>`TextStyle?` | `null` | The font of a heading. |
| `description`<br>`TextStyle?` | `null` | The font and color of the detail below it. |
| `trailing`<br>`TextStyle?` | `null` | The font and color of what is after a heading. |
| `gap`<br>`double?` | `null` | Space between the markers and the events. |
| `spacing`<br>`double?` | `null` | Space between events. |
| `markerSize`<br>`double?` | `null` | The room for a marker. Larger markers get what they need. |
| `lineWidth`<br>`double?` | `null` | How thick the line is. |
| `lineGap`<br>`double?` | `null` | Space between the line and a marker. |


