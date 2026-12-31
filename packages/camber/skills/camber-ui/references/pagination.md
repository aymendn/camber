# Pagination

Go through the pages of a long list.

## Usage

```dart
CPagination(
  page: page,
  pageCount: 20,
  onChanged: (value) => setState(() => page = value),
)
```

The first page is 1. The row keeps its width, so the arrows stay under the pointer. On narrow screens it shows fewer numbers.

## Show more numbers

`siblings` is how many pages to show on each side of the current one.

On phones, a list that loads more while scrolling is usually easier. See the [scaffold](scaffold.md).

## API

### CPagination

Goes through the pages of a long list.

Creates a row of pages. It is disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `page`<br>`int` | **Required** | The current page, starting with 1. |
| `pageCount`<br>`int` | **Required** | How many pages there are. |
| `onChanged`<br>`ValueChanged<int>?` | **Required** | Called with the page to go to. |
| `siblings`<br>`int` | `1` | How many numbers to show on each side of the current page. |
| `style`<br>`CPaginationStyle?` | `null` | Changes the look of this row only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CPaginationStyle

The look of a `CPagination`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `item`<br>`CPartStyle?` | `null` | Each number and arrow. The current page is `selected`. |
| `gap`<br>`double?` | `null` | The space between items. |


