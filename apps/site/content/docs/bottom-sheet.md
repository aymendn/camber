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

## Switch between pages

Keep the current step in the sheet builder. Each page can have its own header, body and actions. The sheet resizes as the page changes and keeps visited pages mounted, so going back preserves input. Set `keepAlive: false` to reset pages after they leave.

```dart
var step = 0;
await CSheet.show<void>(
  context,
  builder: (_) => StatefulBuilder(
    builder: (context, setState) => CSheet.pages(
      step: step,
      pages: [
        CSheet(
          title: 'Your name',
          child: const CTextField(placeholder: 'Name'),
          actions: [
            CButton('Continue', onPressed: () => setState(() => step = 1)),
          ],
        ),
        CSheet(
          title: 'Ready to submit?',
          actions: [
            CButton('Back', onPressed: () => setState(() => step = 0)),
            CButton('Done', onPressed: () => Navigator.pop(context)),
          ],
        ),
      ],
    ),
  ),
);
```

## Confirm or show a status

```dart
final deleted = await CSheet.confirm(
  context,
  title: 'Delete this item?',
  description: 'You can not undo this.',
  confirm: 'Delete',
  color: .danger,
  onConfirm: deleteItem,
);
```

While `onConfirm` is running, the confirm button shows a spinner, cancel is disabled and dragging or tapping outside won't close the sheet. For a one-button status sheet with a tinted [CIconBadge](docs/icon-badge/), use `CSheet.status`:

```dart
await CSheet.status(
  context,
  title: 'Booking confirmed',
  description: 'We sent a confirmation to your email.',
  color: .success,
);
```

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

## Change the look

`CSheetStyle.variants` in the theme changes one kind of sheet, and `style` changes a single one. `controller.close()` closes a sheet from outside of it. Inside of a nested navigator, `useRootNavigator: false` keeps the sheet there.

## API

<Api name="CSheet"/>

<Api name="CDetent"/>

<Api name="CSheetVariant"/>

<Api name="CSheetBarrier"/>

<Api name="CSheetRoute"/>

<Api name="CSheetStyle"/>

<Api name="CSheetController"/>
