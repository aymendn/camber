# Model selector

Let users pick an AI model from a compact pill button and popover menu.

## Usage

Pass `COption<T>` entries to `CModelSelector` and update your state in `onChanged`. It fits in [CPromptInput](prompt-input.md)'s `trailing` slot or a chat header.

```dart
import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

Widget buildModelSelector({
  required String? model,
  required ValueChanged<String> onChanged,
}) => CModelSelector<String>(
  value: model,
  onChanged: onChanged,
  models: const [
    COption('Fast', value: 'fast', description: 'For everyday questions'),
    COption('Smart', value: 'smart', description: 'Thinks for longer'),
    COption('Deep', value: 'deep', description: 'Multi-step analysis'),
  ],
);
```

## Place the menu

By default the [menu](menu.md) opens above the button aligned to the end (`side: .top`, `align: .end`), which fits a bottom composer. Change `side` and `align` when placing it in a top bar.

## Handle empty and disabled states

When `value` is `null` or not in `models`, the button shows `label`. Pass `onChanged: null` to disable the button, or `enabled: false` on individual options. Screen readers announce `label`, the chosen model and whether the menu is open.

## API

### CModelSelector

A small button to choose which model answers.

Creates a model selector. It is disabled while `onChanged` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `models`<br>`List<COption<T>>` | **Required** | What there is to choose from. |
| `value`<br>`T?` | **Required** | The chosen model. Shows `label` if null or not one of `models`. |
| `onChanged`<br>`ValueChanged<T>?` | **Required** | Called when another model is chosen. |
| `label`<br>`String` | `'Model'` | What is being chosen. Read by screen readers before the chosen model. |
| `side`<br>`CSide` | `CSide.top` | Which side to open on, if there is room. |
| `align`<br>`CAlign` | `CAlign.end` | How the menu lines up with the button. |
| `style`<br>`CButtonStyle?` | `null` | Changes the look of this button only. |
| `menuStyle`<br>`CMenuStyle?` | `null` | Changes the look of this menu only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### COption

One thing to choose from, in a select, radio group, toggle group or autocomplete.

Creates an option.

| Parameter | Default | Description |
| --- | --- | --- |
| `label`<br>`String` | **Required** | The text to show, search and read out. |
| `value`<br>`T` | **Required** | What this option stands for. |
| `description`<br>`String?` | `null` | Shown below the label, while choosing. |
| `leading`<br>`Widget?` | `null` | Shown before the label, such as an icon or flag. |
| `enabled`<br>`bool` | `true` | Whether this option can be chosen. |



### CSide

Which side of its trigger a popup opens on. It moves to the opposite side when there isn't enough room.

| Value | Meaning |
| --- | --- |
| `top` | Above. |
| `bottom` | Below. |
| `start` | Before, in reading direction. Goes below if neither side has room. |
| `end` | After, in reading direction. Goes below if neither side has room. |


### CAlign

How a popup lines up with its trigger, along the side it opens on.

| Value | Meaning |
| --- | --- |
| `start` | With the leading or top edge. |
| `center` | In the middle. |
| `end` | With the trailing or bottom edge. |


### CButtonStyle

The look of a `CButton`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `color`<br>`CColor?` | `null` | The main color. Everything else about the paint follows from it. |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | The label and icons. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `shadow`<br>`CShadow?` | `null` | The elevation. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.lg` by default. |
| `height`<br>`double?` | `null` | The height. Grows if large text needs more room. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the content. |
| `gap`<br>`double?` | `null` | The space between the icon and the label. |
| `iconSize`<br>`double?` | `null` | The size of icons. |
| `text`<br>`TextStyle?` | `null` | The font of the label. |
| `hovered`<br>`CStateStyle?` | `null` | While a mouse is over it. |
| `focused`<br>`CStateStyle?` | `null` | While it has the keyboard focus. |
| `pressed`<br>`CStateStyle?` | `null` | While it is held down. |
| `disabled`<br>`CStateStyle?` | `null` | While it can't be pressed. |
| `sizes`<br>`Map<CSize, CButtonStyle>?` | `null` | More changes for one size. |
| `variants`<br>`Map<CVariant, CButtonStyle>?` | `null` | More changes for one variant. |



### CMenuStyle

The look of a `CMenu`, and of the options of a select.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The box around the items. |
| `item`<br>`CPartStyle?` | `null` | Each item. It is `hovered` with the pointer and with the keyboard. |
| `section`<br>`TextStyle?` | `null` | The font of a section title. |
| `minWidth`<br>`double?` | `null` | The smallest width. |
| `maxWidth`<br>`double?` | `null` | The largest width. |
| `maxHeight`<br>`double?` | `null` | The largest height. The items scroll when they don't fit. |


