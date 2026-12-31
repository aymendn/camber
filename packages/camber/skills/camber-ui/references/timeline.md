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

Set `color` to tint the dot or provide a `marker` that fits the 24-pixel slot. Include the status in the title so readers can follow the sequence without relying on color. For a process people move through themselves, use a [stepper](stepper.md).

## API

### CTimeline

A vertical sequence of events, in the order supplied.

Connects markers across variable-height events.

| Parameter | Default | Description |
| --- | --- | --- |
| `items`<br>`List<CTimelineItem>` | **Required** | Events in display order. |
| `spacing`<br>`double` | `24` | Space between events. |
| `line`<br>`CColor` | `CColor.separator` | Connector color. |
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
| `color`<br>`CColor` | `CColor.accent` | Dot color. |


