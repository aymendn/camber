# Empty

Say why there is nothing here, and what to do about it.

## Usage

```dart
CEmpty(
  'No orders yet',
  description: 'They show up here as soon as someone buys something.',
  icon: const Icon(boxIcon),
  actions: [CButton('Share your shop', onPressed: share)],
)
```

## Use it in a list

```dart
CScaffold.list(
  title: 'Orders',
  itemCount: orders.length,
  itemBuilder: (context, i) => OrderRow(orders[i]),
  empty: const CEmpty('No orders yet'),
)
```

It also fits the `empty` of a [table](table.md).

## API

### CEmpty

Says why there is nothing here, and what to do about it.

Creates a message in the middle of its space.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | What is missing. |
| `description`<br>`String?` | `null` | Why, or what to do about it. |
| `icon`<br>`Widget?` | `null` | A picture of what is missing. |
| `actions`<br>`List<Widget>` | `const []` | Buttons to do something about it. |
| `size`<br>`CSize` | `CSize.md` | How much room it takes. A small one fits in a card or menu. |
| `color`<br>`CColor?` | `null` | Tints the icon. Gray by default. |
| `style`<br>`CEmptyStyle?` | `null` | Changes the look of this message only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CEmptyStyle

The look of a `CEmpty`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `icon`<br>`CPartStyle?` | `null` | The box around the icon. A size of `Size.zero` makes the box as large as the icon. |
| `title`<br>`TextStyle?` | `null` | The font of the title. |
| `description`<br>`TextStyle?` | `null` | The font of the description. |
| `maxWidth`<br>`double?` | `null` | The width of the text on large screens. |


