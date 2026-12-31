# Separator

Draw a line between neighboring sections of content.

## Usage

```dart
const CSeparator()
```

## Add a word

```dart
const CSeparator(label: 'or')
```

## Set the direction

The default horizontal line fills the available width. For a vertical line, give its parent a finite height and set `axis: Axis.vertical`.

## Change the line

`CSeparatorStyle` has the color, the thickness and an indent. Add spacing around the line in its parent.

## API

### CSeparator

A hairline between content.

Creates a separator along `axis`.

| Parameter | Default | Description |
| --- | --- | --- |
| `axis`<br>`Axis` | `Axis.horizontal` | The direction of the line. |
| `label`<br>`String?` | `null` | Shown in the middle of the line. |
| `style`<br>`CSeparatorStyle?` | `null` | Changes the look of this separator only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSeparatorStyle

The look of a `CSeparator`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`CColor?` | `null` | The line. |
| `thickness`<br>`double?` | `null` | How thick the line is. |
| `indent`<br>`double?` | `null` | The space at both ends. |
| `text`<br>`TextStyle?` | `null` | The font of the label. |


