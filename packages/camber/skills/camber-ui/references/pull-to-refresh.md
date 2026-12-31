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

## API

### CRefresh

Pull down at the top of a vertical scroll view to reload its contents.

Creates a pull-to-refresh control.

| Parameter | Default | Description |
| --- | --- | --- |
| `onRefresh`<br>`Future<void> Function()` | **Required** | Holds the indicator open until this completes. |
| `child`<br>`Widget` | **Required** | The scroll view, which may have less than a screen of content. |
| `controller`<br>`CRefreshController?` | `null` | An optional way to start a refresh without pulling. |
| `semanticLabel`<br>`String?` | `null` | The name of the screen reader action. |
| `style`<br>`CRefreshStyle?` | `null` | Changes the look of this indicator only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CRefreshStyle

The look of a `CRefresh`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`CColor?` | `null` | The moving arc. |
| `track`<br>`CColor?` | `null` | The circle behind the arc. |


