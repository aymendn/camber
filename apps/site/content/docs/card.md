---
title: Card
group: Display
order: 3
description: "Group related content on a shared surface."
example: card
demo: 0
---

## Usage

```dart
CCard(
  title: 'Storage',
  description: '12 of 50 GB used',
  actions: [CButton('Upgrade', onPressed: upgrade)],
  child: const CProgress(value: .24),
)
```

Everything is optional, so `CCard(child: …)` is a plain surface with padding.

## Make the whole card a button

Set `onPressed` when the card opens one destination. Leave it out for a card with buttons inside.

## Choose the look

`.elevated` has a shadow, `.filled` is a quiet background for cards inside of cards, and `.outlined` has a line around it.

## Pick a card

`selected` marks a card in a group of choices, and `enabled: false` fades it. `media` goes to the edges above the title, such as a photo. Set `clip: true` when the content itself reaches the corners.

## API

<Api name="CCard"/>

<Api name="CCardVariant"/>

<Api name="CCardStyle"/>
