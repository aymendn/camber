---
title: Pagination
group: Navigation
order: 4
description: "Go through the pages of a long list."
example: pagination
demo: 0
---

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

On phones, a list that loads more while scrolling is usually easier. See the [scaffold](docs/scaffold/).

## API

<Api name="CPagination"/>

<Api name="CPaginationStyle"/>
