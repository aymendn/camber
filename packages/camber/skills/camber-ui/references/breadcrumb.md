# Breadcrumb

Show where a page is, and the way back up.

## Usage

```dart
CBreadcrumb(
  items: [
    CCrumb('Projects', onPressed: openProjects),
    CCrumb('Camber', onPressed: openProject),
    const CCrumb('Settings'),
  ],
)
```

The last item is the current page, so it needs no `onPressed`.

## Shorten a long path

With more than `maxVisible` items, the ones in the middle move into a menu.

## API

### CBreadcrumb

Shows where a page is, and the way back up.

Creates a path.

| Parameter | Default | Description |
| --- | --- | --- |
| `items`<br>`List<CCrumb>` | **Required** | The steps, from the top to the current page. |
| `maxVisible`<br>`int` | `4` | How many steps to show at most. |
| `style`<br>`CBreadcrumbStyle?` | `null` | Changes the look of this path only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CCrumb

One step of a `CBreadcrumb`.

Creates a step.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | The name of the page. |
| `onPressed`<br>`VoidCallback?` | `null` | Goes to the page. Leave it out for the current one. |



### CBreadcrumbStyle

The look of a `CBreadcrumb`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `item`<br>`CPartStyle?` | `null` | Each step. The last one is `selected`. |
| `gap`<br>`double?` | `null` | The space around the arrows. |


