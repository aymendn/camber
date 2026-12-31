---
title: Tooltip
group: Overlays
order: 5
description: "Explain an unfamiliar control on hover, keyboard focus or long press."
example: tooltip
demo: 0
---

## Usage

```dart
CTooltip(
  'Archive',
  excludeFromSemantics: true,
  child: CButton.icon(archiveIcon, label: 'Archive', onPressed: archive),
)
```

## Avoid duplicate speech

Here the button already announces “Archive”. Leave `excludeFromSemantics` off when the message adds information.

## Keep it short

Set `delay` for the hover wait and `side` for preferred placement. Keep required instructions visible. Use a [popover](docs/popover/) for interactive content.

## Show a shortcut

`shortcut` adds keys after the text. `CTooltip.rich` takes a `TextSpan` for text with several styles. Escape hides a tooltip, and `enabled: false` turns it off.

## API

<Api name="CTooltip"/>

<Api name="CTooltipStyle"/>
