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
final saved = await showCSheet<bool>(
  context: context,
  builder: (context) => CSheet(
    title: const Text('Save this address?'),
    closeButton: true,
    actions: [
      CButton(
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Save address'),
      ),
    ],
  ),
);
```

The function pushes a route on the root navigator and follows the theme where you called it. Check `saved == true` before writing changes. A dismissal without a result returns `null`.

## Pick resting heights

A detent is a height where the sheet can stop. List them smallest first. The default `.fit` measures the content. Use `.peek` for just the header and actions, `.height(280)` for logical pixels or `.fraction(1)` for the available height below the status bar. `initialDetent` is a zero-based index.

## Scroll a long list

`CSheet` pins the header and actions and scrolls a plain child automatically. For a list that already scrolls, set `childScrolls` and leave its controller unset. A single drag can then expand the panel and continue through the list.

```dart
showCSheet<void>(
  context: context,
  detents: const [.fraction(.5), .fraction(1)],
  builder: (context) => CSheet(
    title: const Text('Stops'),
    childScrolls: true,
    child: ListView.builder(
      itemCount: 50,
      itemBuilder: (_, i) => Text('Stop ${i + 1}'),
    ),
  ),
);
```

## Move the sheet from code

Inside the builder, call `CSheetController.of(context).animateTo(1)` from a button to expand to the second detent. Use `onDetentChanged` to track the chosen index. For external control, create a `CSheetController`, pass it as `controller` and dispose it with its owner.

## Control dismissal

`draggable: false` stops dragging. `dismissible: false` prevents dismissal by swiping down, tapping outside or going back. Provide a button that calls `Navigator.pop` in that case. With multiple stops, the handle also works as a button. Localize `grabberLabel`, `barrierLabel` and the sheet’s `closeLabel`.

## Keep the background usable

Use `barrier: .none` over an interactive map. The default `.dim` darkens the background and `.blur` softens it. `variant: .floating` adds space around the sheet.

## API

<Api name="showCSheet"/>

<Api name="CSheet"/>

<Api name="CSheetRoute"/>

<Api name="CDetent"/>

<Api name="CSheetVariant"/>

<Api name="CSheetBarrier"/>

<Api name="CSheetStyle"/>
