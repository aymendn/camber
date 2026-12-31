# Pull to refresh

Reload a vertical scroll view by pulling down at the top.

## Usage

A [scaffold](scaffold.md) has it built in:

```dart
CScaffold.list(
  title: 'Inbox',
  onRefresh: loadMail,
  itemCount: mail.length,
  itemBuilder: (context, i) => CListItem(mail[i].subject),
)
```

Around any other scroll view, use `CRefresh`:

```dart
CRefresh(
  onRefresh: loadMail,
  child: ListView(children: messages),
)
```

## Finish the refresh

Return a future that completes after loading and updating the content. The scroll view can hold less than a screen of rows.

## Provide a keyboard action

Keep a `CRefreshController` in state, pass it as `controller` and call `refresh` from a button. Calls during a refresh join the same operation.

```dart
CButton('Refresh', loading: false, onPressed: inbox.refresh)
```

The list shows that it loads, so `loading: false` keeps the button from showing it a second time. Listen to `isRefreshing` for anything else that should wait.

## Choose the indicator

Set `variant` to `.arc`, `.spinner` or `.pill`, which also says what happens. `CRefreshStyle` changes the colors, the size and how far to pull, for one list or in the theme. Or draw your own:

```dart
CRefresh(
  onRefresh: loadMail,
  indicatorBuilder: (context, phase, progress) => Opacity(
    opacity: progress,
    child: Text(phase == .refreshing ? 'Loading…' : 'Pull for mail'),
  ),
  child: ListView(children: messages),
)
```

If a bar covers the start of the list, pass its height as `edgeOffset`. A scaffold does this already. `enabled: false` turns off pulling, and leaves the controller working.

## API

### CRefresh

Pull down at the top of a vertical scroll view to reload its contents.

Creates a pull-to-refresh control.

| Parameter | Default | Description |
| --- | --- | --- |
| `onRefresh`<br>`Future<void> Function()` | **Required** | Holds the indicator open until this completes. |
| `child`<br>`Widget` | **Required** | The scroll view, which may have less than a screen of content. |
| `controller`<br>`CRefreshController?` | `null` | An optional way to start a refresh without pulling. |
| `enabled`<br>`bool` | `true` | Whether the list can be pulled. The `controller` always works. |
| `variant`<br>`CRefreshVariant?` | `null` | The indicator. The theme decides by default, or else it is an arc. |
| `indicatorBuilder`<br>`CRefreshIndicatorBuilder?` | `null` | Replaces the indicator. It is in the middle of the space that opens above the list. |
| `edgeOffset`<br>`double` | `0` | Moves the indicator down, such as below a bar that covers the start of the list. `CScaffold.onRefresh` does this by itself. |
| `notificationPredicate`<br>`ScrollNotificationPredicate` | `defaultScrollNotificationPredicate` | Which scroll views can be pulled. Only the closest one by default. |
| `semanticLabel`<br>`String?` | `null` | The name of the screen reader action. |
| `style`<br>`CRefreshStyle?` | `null` | Changes the look of this indicator only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CRefreshController

Lets a button trigger the same refresh as a pull.



### CRefreshStyle

The look of a `CRefresh`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `variant`<br>`CRefreshVariant?` | `null` | The indicator. |
| `color`<br>`CColor?` | `null` | The moving arc. |
| `track`<br>`CColor?` | `null` | The circle behind the arc. |
| `background`<br>`CColor?` | `null` | The fill of a `CRefreshVariant.pill`, or a disc behind the others. |
| `extent`<br>`double?` | `null` | How far to pull, and the space that stays open while loading. |
| `indicatorSize`<br>`double?` | `null` | The width and height of the arc or spinner. |
| `strokeWidth`<br>`double?` | `null` | The width of the arc. |
| `period`<br>`Duration?` | `null` | How long one turn takes while loading. |
| `text`<br>`TextStyle?` | `null` | The font of a `CRefreshVariant.pill`. |


