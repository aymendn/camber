# App bar

Give a page a title, a way back and a place for common actions.

## Usage

Most pages only need `title` and `actions` on the [scaffold](scaffold.md). Pass an app bar for more control:

```dart
CScaffold(
  appBar: CAppBar('Lisbon', cover: photo, actions: [share]),
  children: details,
)
```

## Size the title

The first page of a flow starts with a large title that folds into the bar. Pages after it have a compact one. Set `size` to `.large` or `.compact` to decide yourself.

## Add more to the bar

- `bottom` stays below the title while scrolling, for a search field or tabs.
- `cover` fills the open bar and fades out while scrolling. The title and buttons turn white on top of it.
- `CAppBar.custom` takes any widget as the title, such as a logo.

A back button appears when there is a page to go back to. Localize it with `semanticLabel`, or replace it with `leading`.

## Use your own scroll view

Start a `CustomScrollView` with `CAppBar.sliver('Messages')`. Follow it with `SliverSafeArea(top: false, sliver: list)`.

## Say more about the page

`description` adds a short line below the title, such as "Online". `onBack` replaces what the back button does, and shows it even on the first page. `actionsSpacing` puts space between the actions.

A bar also works without a scaffold. It is then as tall as it needs to be, with its `bottom` below it.

## API

### CAppBar

The title of a page, with room for navigation and actions.  Most pages don't need to write one: `CScaffold(title: 'Inbox')` makes it. Pass one to `CScaffold.appBar` for more control:

Creates a bar.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | The title of the page. |
| `description`<br>`String?` | `null` | A short line below the title. |
| `leading`<br>`Widget?` | `null` | Replaces the automatic back button. Use `SizedBox.shrink` to hide it. |
| `onBack`<br>`VoidCallback?` | `null` | Called by the back button instead of closing the page. The button is there even if there is no page to go back to. |
| `actions`<br>`List<Widget>` | `const []` | Controls at the end of the bar. |
| `actionsSpacing`<br>`double` | `0` | The space between `actions`. |
| `size`<br>`CTitleSize` | `CTitleSize.auto` | How large the title starts out. |
| `bottom`<br>`Widget?` | `null` | Stays under the title while scrolling, such as a search field or tabs. |
| `cover`<br>`Widget?` | `null` | Fills the open bar behind the title, usually an image. It fades out while scrolling. |
| `coverHeight`<br>`double` | `280` | The height of the open bar when it has a `cover`. |
| `style`<br>`CAppBarStyle?` | `null` | Changes the look of this bar only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CAppBar.custom

Creates a bar with any widget as the title, such as a logo.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | Replaces `title` with any widget. |
| `description`<br>`String?` | `null` | A short line below the title. |
| `leading`<br>`Widget?` | `null` | Replaces the automatic back button. Use `SizedBox.shrink` to hide it. |
| `onBack`<br>`VoidCallback?` | `null` | Called by the back button instead of closing the page. The button is there even if there is no page to go back to. |
| `actions`<br>`List<Widget>` | `const []` | Controls at the end of the bar. |
| `actionsSpacing`<br>`double` | `0` | The space between `actions`. |
| `size`<br>`CTitleSize` | `CTitleSize.compact` | How large the title starts out. |
| `bottom`<br>`Widget?` | `null` | Stays under the title while scrolling, such as a search field or tabs. |
| `cover`<br>`Widget?` | `null` | Fills the open bar behind the title, usually an image. It fades out while scrolling. |
| `coverHeight`<br>`double` | `280` | The height of the open bar when it has a `cover`. |
| `style`<br>`CAppBarStyle?` | `null` | Changes the look of this bar only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CAppBar.sliver

Creates a folding bar for your own `CustomScrollView`.  Inside of a `CScaffold`, use the default constructor instead.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | The title of the page. |
| `description`<br>`String?` | `null` | A short line below the title. |
| `leading`<br>`Widget?` | `null` | Replaces the automatic back button. Use `SizedBox.shrink` to hide it. |
| `onBack`<br>`VoidCallback?` | `null` | Called by the back button instead of closing the page. The button is there even if there is no page to go back to. |
| `actions`<br>`List<Widget>` | `const []` | Controls at the end of the bar. |
| `actionsSpacing`<br>`double` | `0` | The space between `actions`. |
| `cover`<br>`Widget?` | `null` | Fills the open bar behind the title, usually an image. It fades out while scrolling. |
| `coverHeight`<br>`double` | `280` | The height of the open bar when it has a `cover`. |
| `style`<br>`CAppBarStyle?` | `null` | Changes the look of this bar only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAppBarStyle

The look of a `CAppBar`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `background`<br>`CColor?` | `null` | The fill, made translucent over scrolling content. |
| `foreground`<br>`CColor?` | `null` | The color of the title and icons. |
| `title`<br>`TextStyle?` | `null` | The font of the centered title. |
| `largeTitle`<br>`TextStyle?` | `null` | The font of the open title. |
| `description`<br>`TextStyle?` | `null` | The font of the line below the title. |



### CTitleSize

How large the title of a `CAppBar` starts out.

| Value | Meaning |
| --- | --- |
| `auto` | Large on the first page of a flow, compact on the pages after it. |
| `large` | Starts large and folds into the bar while scrolling. |
| `compact` | Always in the bar. |

