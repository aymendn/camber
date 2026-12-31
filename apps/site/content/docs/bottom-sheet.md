---
title: Bottom sheet
group: Overlays
order: 2
description: "Show a task over the current screen with a panel people can drag between resting heights."
example: sheet
demo: 0
---

## Usage

```dart
final saved = await CSheet.show<bool>(
  context,
  builder: (context) => CSheet(
    title: 'Save this address?',
    actions: [
      CButton('Save address', onPressed: () => Navigator.pop(context, true)),
    ],
  ),
);
```

It opens above every other page and follows the theme where you called it. Without a choice, the result is `null`.

## Pick resting heights

`detents` are the heights where the sheet can stop, smallest first:

- `.fit` is as tall as the content, and the default.
- `.peek` shows just the header and actions.
- `.height(280)` is in logical pixels.
- `.fraction(.5)` is half of the space below the status bar.

`initialDetent` is the index of the one it opens at.

## Scroll a long list

`CSheet` pins the header and actions and scrolls its child. For a child that already scrolls, set `childScrolls` and don’t give it a controller. One drag then expands the sheet and continues through the list.

```dart
CSheet.show<void>(
  context,
  detents: const [.fraction(.5), .fraction(1)],
  builder: (context) => CSheet(
    title: 'Stops',
    childScrolls: true,
    child: ListView.builder(
      itemCount: 50,
      itemBuilder: (context, i) => CListItem('Stop ${i + 1}'),
    ),
  ),
);
```

## Move the sheet from code

Inside the builder, call `CSheetController.of(context).animateTo(1)` to go to the second height. Use `onDetentChanged` to follow along. From outside, create a `CSheetController`, pass it as `controller` and dispose it with its owner.

## Control dismissal

`draggable: false` stops dragging. `dismissible: false` prevents closing by swiping down, tapping outside or going back, so give the sheet a button that does.

## Keep the background usable

Use `barrier: .none` over an interactive map. `.dim` darkens the background and `.blur` softens it. `variant: .floating` puts space around the sheet.

## API

<Api name="CSheet"/>

<Api name="CDetent"/>

<Api name="CSheetVariant"/>

<Api name="CSheetBarrier"/>

<Api name="CSheetRoute"/>

<Api name="CSheetStyle"/>
