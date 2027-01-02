# Accordion

Let people expand the sections they need in a long list of details.

## Usage

```dart
const CAccordion(
  items: [
    CAccordionItem(
      'When will it arrive?',
      child: Text('Allow two business days.'),
    ),
  ],
)
```

## Start expanded

Set `initiallyOpen: const {0}` to show the first item. Use `multiple: true` to keep several sections open.

## Choose the look

`.plain` separates items with lines. `variant: .surface` puts them on a card.

## Show a status

Set `trailing` on an item to show a short status after its title. It moves below the title when there is no room.

## Track changes

`onChanged` reports a set of open indexes. Keep titles meaningful when read alone and set `enabled: false` for unavailable sections.

## Decide what is open

Pass the open rows as `open` and change them in `onChanged` to control the accordion yourself. Set `collapsible: false` to always keep one row open.

## API

### CAccordion

A list of titles that unfold their content.

Creates an accordion.

| Parameter | Default | Description |
| --- | --- | --- |
| `items`<br>`List<CAccordionItem>` | **Required** | The items, from top to bottom. |
| `variant`<br>`CAccordionVariant` | `CAccordionVariant.plain` | How the accordion sits on the page. |
| `multiple`<br>`bool` | `false` | Whether several items can be open at once. Otherwise, opening one closes the other. |
| `initiallyOpen`<br>`Set<int>` | `const {}` | The indexes of the items that start open. At most one, unless `multiple` is true. |
| `open`<br>`Set<int>?` | `null` | The indexes of the open items. With it, the accordion no longer decides itself: store what `onChanged` reports. |
| `collapsible`<br>`bool` | `true` | Whether the last open item can be closed too. |
| `onChanged`<br>`ValueChanged<Set<int>>?` | `null` | Called with the indexes of the open items whenever that changes. |
| `style`<br>`CAccordionStyle?` | `null` | Changes the look of this accordion only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAccordionItem

One item of a `CAccordion`.

Creates an item.

| Parameter | Default | Description |
| --- | --- | --- |
| `title`<br>`String` | **Required** | Always visible. Pressing it shows or hides `child`. |
| `child`<br>`Widget` | **Required** | The content. |
| `leading`<br>`Widget?` | `null` | Shown before the title, usually an icon. |
| `trailing`<br>`Widget?` | `null` | Shown after the title, such as a status. It moves below the title when there is no room beside it. |
| `enabled`<br>`bool` | `true` | Whether it can be opened and closed. |



### CAccordionVariant

How a `CAccordion` sits on the page.

| Value | Meaning |
| --- | --- |
| `plain` | Directly on the page. |
| `surface` | In a card. |


### CAccordionStyle

The look of a `CAccordion`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `group`<br>`CPartStyle?` | `null` | The box around all items. |
| `header`<br>`CPartStyle?` | `null` | The title of each item. |
| `content`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. It lines up with the title by default. |
| `separator`<br>`CColor?` | `null` | The lines between items. Use `CColor.transparent` to remove them. |
| `text`<br>`TextStyle?` | `null` | The font of plain text in the content. |
| `variants`<br>`Map<CAccordionVariant, CAccordionStyle>?` | `null` | More changes for one variant. |


