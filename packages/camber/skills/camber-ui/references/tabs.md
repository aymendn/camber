# Tabs

Switch between related views while keeping the surrounding screen in place.

## Usage

```dart
CTabs(
  value: tab,
  onChanged: (value) => setState(() => tab = value),
  tabs: const [
    CTab('Current', value: 0),
    CTab('Archived', value: 1, badge: 3),
  ],
)
```

## Connect the content

Use the same value to select the content below the tabs. A [tab view](tab-view.md) does it for you, with swiping:

```dart
CTabView(
  value: tab,
  onChanged: (value) => setState(() => tab = value),
  children: const {0: CurrentOrders(), 1: ArchivedOrders()},
)
```

## Choose the look

`.segmented` is for a few short choices. `variant: .underline` scrolls sideways when there are many.

## Fit the labels

Use `expand: true` to fill available width. Keep labels short and test the longest translation with enlarged text. Set `enabled: false` on a tab that cannot be opened.

## Use the keyboard

The row is one stop for the Tab key. The arrow keys, Home and End select another tab.

## Change the size or color

`size` is `.sm`, `.md` or `.lg`. `color` fills the segment, or colors the line of `.underline`. In the theme, `CTabsStyle.variants` and `CTabsStyle.sizes` change only some of them.

## API

### CTabs

Switches between views, or between a few options.

Creates a row of tabs.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T` | **Required** | The selected tab. |
| `onChanged`<br>`ValueChanged<T>` | **Required** | Called with the newly selected tab. |
| `tabs`<br>`List<CTab<T>>` | **Required** | The tabs, in reading order. |
| `variant`<br>`CTabsVariant` | `CTabsVariant.segmented` | How the selected tab is marked. |
| `size`<br>`CSize` | `CSize.md` | How large the tabs are. |
| `color`<br>`CColor?` | `null` | The color of the segment, or of the line under the selected tab. |
| `expand`<br>`bool` | `false` | Whether to fill the available width with equally wide tabs. Otherwise the row scrolls when it doesn't fit. |
| `style`<br>`CTabsStyle?` | `null` | Changes the look of these tabs only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CTab

One tab of a `CTabs`.

Creates a tab.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | The name of the tab. |
| `value`<br>`T` | **Required** | What this tab stands for. |
| `leading`<br>`Widget?` | `null` | Shown before the label, usually an icon. |
| `badge`<br>`int?` | `null` | A count after the label, or null for none. |
| `enabled`<br>`bool` | `true` | Whether this tab can be selected. |

#### CTab.custom

Creates a tab with any content, such as only an icon. The `label` is for screen readers.

| Parameter | Default | Description |
| --- | --- | --- |
| `_child`<br>`Widget` | **Required** |  |
| `label`<br>`String` | **Required** | The name of the tab. |
| `value`<br>`T` | **Required** | What this tab stands for. |
| `badge`<br>`int?` | `null` | A count after the label, or null for none. |
| `enabled`<br>`bool` | `true` | Whether this tab can be selected. |



### CTabsVariant

How a `CTabs` marks the selected tab.

| Value | Meaning |
| --- | --- |
| `segmented` | A raised segment sliding in a track. |
| `underline` | A line under the label. |


### CTabsStyle

The look of a `CTabs`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `track`<br>`CPartStyle?` | `null` | The box around the tabs. For `CTabsVariant.underline`, its background is the line below them. |
| `tab`<br>`CPartStyle?` | `null` | The label of each tab. |
| `indicator`<br>`CPartStyle?` | `null` | The segment, or the line under the selected tab. |
| `sizes`<br>`Map<CSize, CTabsStyle>?` | `null` | More changes for one size. |
| `variants`<br>`Map<CTabsVariant, CTabsStyle>?` | `null` | More changes for one variant. |


