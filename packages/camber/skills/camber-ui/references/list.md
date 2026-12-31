# List

Group related rows under one heading with optional leading and trailing controls.

## Usage

```dart
CList(
  header: 'Account',
  children: [
    CListItem(
      'Profile',
      description: 'Name, photo and email',
      leading: personIcon,
      onPressed: openProfile,
    ),
    CListItem('Sign out', color: .danger, onPressed: signOut),
  ],
)
```

Rows that open something get an arrow at the end. Turn it off with `chevron: false`.

## Put controls in a row

Use `trailing` for a value or a switch. If only the switch is interactive, leave out `onPressed`.

## Build your own row

`CListItem.custom` takes any widget as its content and keeps the spacing and press effect. `children` accepts all widgets, so a [swipe action](swipe-actions.md) can wrap a row.

## Long lists

A list builds all of its rows, which is right for settings. Use [`CScaffold.list`](scaffold.md) for hundreds of them.

## API

### CList

Groups related settings. For long lists, return plain `CListItem` rows directly from a ListView.builder.

Creates a rounded group with inset separators.

| Parameter | Default | Description |
| --- | --- | --- |
| `children`<br>`List<Widget>` | **Required** | Rows in reading order, usually `CListItem`s. They can be wrapped, for example in a `CSwipeActions`. |
| `header`<br>`String?` | `null` | A heading above the group. |
| `footer`<br>`String?` | `null` | Help text below the group. |
| `style`<br>`CListStyle?` | `null` | Changes the look of the group and its rows. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CListItem

A plain row, or one setting in a `CList`. Give it a trailing `CSwitch` or `CCheckbox` without a label to make the entire row toggle it.

Creates a row.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | The main label. |
| `leading`<br>`Widget?` | `null` | An icon or avatar before the title. |
| `description`<br>`String?` | `null` | Supporting text below the title. |
| `trailing`<br>`Widget?` | `null` | A short value such as `Text('On')`, a switch or a checkbox. |
| `onPressed`<br>`VoidCallback?` | `null` | Opens the destination. A trailing toggle supplies its own action. |
| `chevron`<br>`bool?` | `null` | Whether to show an arrow. By default, if the row can be pressed and has no `color` of its own. |
| `enabled`<br>`bool` | `true` | Whether the row accepts input. |
| `selected`<br>`bool` | `false` | Whether to highlight this choice. |
| `color`<br>`CColor?` | `null` | What the row means, such as `CColor.danger` for a destructive action. |
| `focusNode`<br>`FocusNode?` | `null` | Controls keyboard focus. |
| `style`<br>`CListStyle?` | `null` | Changes the look of this row. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CListItem.custom

Creates a row with any content.

| Parameter | Default | Description |
| --- | --- | --- |
| `_child`<br>`Widget` | **Required** |  |
| `leading`<br>`Widget?` | `null` | An icon or avatar before the title. |
| `trailing`<br>`Widget?` | `null` | A short value such as `Text('On')`, a switch or a checkbox. |
| `onPressed`<br>`VoidCallback?` | `null` | Opens the destination. A trailing toggle supplies its own action. |
| `chevron`<br>`bool?` | `null` | Whether to show an arrow. By default, if the row can be pressed and has no `color` of its own. |
| `enabled`<br>`bool` | `true` | Whether the row accepts input. |
| `selected`<br>`bool` | `false` | Whether to highlight this choice. |
| `color`<br>`CColor?` | `null` | What the row means, such as `CColor.danger` for a destructive action. |
| `focusNode`<br>`FocusNode?` | `null` | Controls keyboard focus. |
| `style`<br>`CListStyle?` | `null` | Changes the look of this row. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CListStyle

The look of a `CList` and its rows.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `group`<br>`CPartStyle?` | `null` | The box around the rows. |
| `item`<br>`CPartStyle?` | `null` | Each row. |
| `separator`<br>`CColor?` | `null` | The lines between rows. Use `CColor.transparent` to remove them. |
| `title`<br>`TextStyle?` | `null` | The font of titles. |
| `description`<br>`TextStyle?` | `null` | The font of descriptions and trailing text. |
| `header`<br>`TextStyle?` | `null` | The font of the heading above the group. |


