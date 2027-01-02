---
title: Accordion
group: Display
order: 1
description: "Let people expand the sections they need in a long list of details."
example: accordion
demo: 0
---

## Usage

```dart
const CAccordion(
  items: [
    CAccordionItem(
      'When will it arrive?',
      child: Text('Allow two business days.'),
    ),
  ],
)
```

## Start expanded

Set `initiallyOpen: const {0}` to show the first item. Use `multiple: true` to keep several sections open.

## Choose the look

`.plain` separates items with lines. `variant: .surface` puts them on a card.

## Show a status

Set `trailing` on an item to show a short status after its title. It moves below the title when there is no room.

## Track changes

`onChanged` reports a set of open indexes. Keep titles meaningful when read alone and set `enabled: false` for unavailable sections.

## Decide what is open

Pass the open rows as `open` and change them in `onChanged` to control the accordion yourself. Set `collapsible: false` to always keep one row open.

## API

<Api name="CAccordion"/>

<Api name="CAccordionItem"/>

<Api name="CAccordionVariant"/>

<Api name="CAccordionStyle"/>
