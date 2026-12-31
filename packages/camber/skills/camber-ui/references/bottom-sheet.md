# Bottom sheet

Show a task over the current screen with a panel people can drag between resting heights.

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

While `onConfirm` is running, the confirm button shows a spinner, cancel is disabled and dragging or tapping outside won't close the sheet. For a one-button status sheet with a tinted [CIconBadge](icon-badge.md), use `CSheet.status`:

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

### CSheet

A panel from the bottom of the screen, with a header, a body and actions.

Creates the content. Open it with `show`.

| Parameter | Default | Description |
| --- | --- | --- |
| `leading`<br>`Widget?` | `null` | Shown above the title, usually a large icon. |
| `title`<br>`String?` | `null` | What the sheet is about. |
| `description`<br>`String?` | `null` | More detail. |
| `header`<br>`Widget?` | `null` | Anything else that stays in place above the body, such as a search field. |
| `child`<br>`Widget?` | `null` | Any other content. It scrolls if it doesn't fit. |
| `actions`<br>`List<Widget>` | `const []` | Buttons, from top to bottom. They fill the width. |
| `centered`<br>`bool` | `false` | Whether to center the icon, title and description. |
| `closeButton`<br>`bool` | `false` | Whether to show a button that closes the sheet. |
| `childScrolls`<br>`bool` | `false` | Whether `child` scrolls by itself, such as a `ListView`.  It then gets all the space, up to the edges of the sheet. |
| `childPadding`<br>`EdgeInsetsGeometry?` | `null` | The space around `child`, unless it scrolls by itself. By default, it lines up with the title. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CDetent

A height a sheet can rest at.

#### CDetent.fraction

A share of the available height. 1 stops just below the status bar.

| Parameter | Default | Description |
| --- | --- | --- |
| `fraction`<br>`double` | **Required** |  |

#### CDetent.height

A height in logical pixels.

| Parameter | Default | Description |
| --- | --- | --- |
| `height`<br>`double` | **Required** |  |



### CSheetVariant

How a sheet sits on the screen.

| Value | Meaning |
| --- | --- |
| `attached` | Grows out of the bottom edge. |
| `floating` | A card with space on all sides. |


### CSheetBarrier

What a sheet does to the page behind it.

| Value | Meaning |
| --- | --- |
| `dim` | Darkens it. |
| `blur` | Blurs it. |
| `none` | Nothing. The page stays visible and usable, like a map behind its details. |


### CSheetRoute

The route behind `CSheet.show`, for pushing a sheet on a navigator yourself.  Sheets stack: one opened from another covers it, and closing it brings the other one back. To close all of them:

Creates a route.

| Parameter | Default | Description |
| --- | --- | --- |
| `builder`<br>`WidgetBuilder` | **Required** | Builds the content, usually a `CSheet`. Any other widget works too.  A vertical list in it moves together with the sheet, as long as it doesn't have a `ScrollController` of its own. |
| `detents`<br>`List<CDetent>` | `const [.fit]` | The heights the sheet can rest at, smallest first. |
| `initialDetent`<br>`int` | `0` | The index of the detent to open at. |
| `variant`<br>`CSheetVariant` | `CSheetVariant.attached` | How the sheet sits on the screen. |
| `barrier`<br>`CSheetBarrier` | `CSheetBarrier.dim` | What the sheet does to the page behind it. |
| `dismissible`<br>`bool` | `true` | Whether the user can close the sheet: by dragging it down, tapping outside or going back. `Navigator.pop` always works. |
| `draggable`<br>`bool` | `true` | Whether the user can drag the sheet. |
| `grabber`<br>`bool?` | `null` | Whether to show the handle at the top. By default, if the sheet is `draggable`. |
| `sheetController`<br>`CSheetController?` | `null` | Moves the sheet while it is open. |
| `onDetentChanged`<br>`ValueChanged<int>?` | `null` | Called with the index of the detent the sheet moves on to. |
| `style`<br>`CSheetStyle?` | `null` | Changes the look of this sheet only. |
| `capturedThemes`<br>`CapturedThemes?` | `null` | The themes to use inside, from `InheritedTheme.capture`. |
| `motion`<br>`CMotion?` | `null` | How the sheet moves. `CSheet.show` passes the motion of the theme at its context. Null uses the one around the navigator. |
| `settings`<br>`RouteSettings?` | `null` |  |



### CSheetStyle

The look of a `CSheet`, or of any other sheet.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The sheet itself. Its padding goes around the content of a `CSheet`. |
| `grabber`<br>`CPartStyle?` | `null` | The handle at the top. |
| `title`<br>`TextStyle?` | `null` | The font of the title. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |
| `barrier`<br>`CColor?` | `null` | The color over the page behind. |
| `margin`<br>`double?` | `null` | The space around a `CSheetVariant.floating` sheet. |
| `maxWidth`<br>`double?` | `null` | The width on large screens. |
| `variants`<br>`Map<CSheetVariant, CSheetStyle>?` | `null` | More changes for one variant. |



### CSheetController

Moves an open sheet, and tells where it is.  It notifies on every frame the sheet moves, so that other things can move along with it:


