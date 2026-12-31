# Button

Use a button to run an action, such as saving a draft or opening a dialog.

## Usage

```dart
CButton('Save changes', onPressed: save)
```

## Choose the weight

`.filled` is for the main action. Pair it with `.soft`, `.outline` or `.ghost` for the others.

```dart
CButton('Cancel', variant: .soft, onPressed: cancel)
```

## Change the color

Any color works with every variant. Text, hover and press colors follow. For a destructive action, use `.danger` and name the consequence.

```dart
CButton('Delete file', color: .danger, onPressed: delete)
```

## Wait for something

When `onPressed` returns a future, the button shows a spinner and ignores presses until it is done. Its width stays the same. Set `loading` to control that yourself, and pass `null` to `onPressed` to disable the button.

```dart
CButton('Save changes', onPressed: () => api.save())
```

`CButton.submit('Sign in')` submits the [form](form.md) around it.

## Add icons

```dart
CButton('Continue', trailing: arrowIcon, onPressed: next)
```

`CButton.icon` is only an icon. Its label is for screen readers, so describe the action.

```dart
CButton.icon(closeIcon, label: 'Close preview', onPressed: close)
```

## Style every detail

```dart
CButton(
  'Upgrade',
  onPressed: upgrade,
  style: const .new(
    color: .violet,
    radius: .full,
    padding: .symmetric(horizontal: 28),
    hovered: .new(scale: 1.02),
    pressed: .new(scale: .95),
  ),
)
```

Put the same style into the [theme](theming.md) to change every button.

## Press feedback

The label fades into a spinner while an action runs. It keeps its width and accessible name. Use `haptic: .none` to silence a button or set the [theme](theming.md) for the whole app.

## Explain a button

`hoverLabel` shows a few more words while a mouse rests on the button. `onLongPress` adds a second action. Since nobody can see that one, offer it somewhere else too.

## API

### CButton

A button.

Creates a button. It is disabled while `onPressed` is null.

| Parameter | Default | Description |
| --- | --- | --- |
| `_label`<br>`String` | **Required** |  |
| `onPressed`<br>`FutureOr<void> Function()?` | **Required** | Called when pressed. It may be async. |
| `haptic`<br>`CHaptic?` | `null` | Overrides the feedback chosen from the color and variant. |
| `variant`<br>`CVariant` | `CVariant.filled` | How much the button stands out. |
| `color`<br>`CColor?` | `null` | What the button means. The accent for `CVariant.filled` and gray for the others, unless set. |
| `size`<br>`CSize` | `CSize.md` | 40, 48 or 56 high. |
| `leading`<br>`Widget?` | `null` | Shown before the label, usually an icon. |
| `trailing`<br>`Widget?` | `null` | Shown after the label. |
| `loading`<br>`bool?` | `null` | Shows a spinner and ignores presses. The button keeps its width.  By default, this happens while `onPressed` is running. Use false to turn that off, such as for a button that waits for a dialog. |
| `expand`<br>`bool` | `false` | Whether to fill the available width. |
| `style`<br>`CButtonStyle?` | `null` | Changes the look of this button only. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers instead of the label. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `onLongPress`<br>`VoidCallback?` | `null` | Called when held down. Offer the same in another place too, because it is hard to find. |
| `hoverLabel`<br>`String?` | `null` | A short text shown while a mouse is over the button. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CButton.icon

Creates a square button with only an icon. The `label` is for screen readers.

| Parameter | Default | Description |
| --- | --- | --- |
| `icon`<br>`Widget` | **Required** |  |
| `label`<br>`String` | **Required** | Read by screen readers instead of the label. |
| `onPressed`<br>`FutureOr<void> Function()?` | **Required** | Called when pressed. It may be async. |
| `haptic`<br>`CHaptic?` | `null` | Overrides the feedback chosen from the color and variant. |
| `variant`<br>`CVariant` | `CVariant.ghost` | How much the button stands out. |
| `color`<br>`CColor?` | `null` | What the button means. The accent for `CVariant.filled` and gray for the others, unless set. |
| `size`<br>`CSize` | `CSize.md` | 40, 48 or 56 high. |
| `loading`<br>`bool?` | `null` | Shows a spinner and ignores presses. The button keeps its width.  By default, this happens while `onPressed` is running. Use false to turn that off, such as for a button that waits for a dialog. |
| `style`<br>`CButtonStyle?` | `null` | Changes the look of this button only. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `onLongPress`<br>`VoidCallback?` | `null` | Called when held down. Offer the same in another place too, because it is hard to find. |
| `hoverLabel`<br>`String?` | `null` | A short text shown while a mouse is over the button. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CButton.submit

Creates the button that submits the `CForm` around it.

| Parameter | Default | Description |
| --- | --- | --- |
| `_label`<br>`String` | **Required** |  |
| `haptic`<br>`CHaptic?` | `null` | Overrides the feedback chosen from the color and variant. |
| `variant`<br>`CVariant` | `CVariant.filled` | How much the button stands out. |
| `color`<br>`CColor?` | `null` | What the button means. The accent for `CVariant.filled` and gray for the others, unless set. |
| `size`<br>`CSize` | `CSize.md` | 40, 48 or 56 high. |
| `leading`<br>`Widget?` | `null` | Shown before the label, usually an icon. |
| `trailing`<br>`Widget?` | `null` | Shown after the label. |
| `loading`<br>`bool?` | `null` | Shows a spinner and ignores presses. The button keeps its width.  By default, this happens while `onPressed` is running. Use false to turn that off, such as for a button that waits for a dialog. |
| `expand`<br>`bool` | `true` | Whether to fill the available width. |
| `style`<br>`CButtonStyle?` | `null` | Changes the look of this button only. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers instead of the label. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `enabled`<br>`bool` | `true` | Whether `CButton.submit` can be pressed. For the others, leave out `onPressed`. |
| `hoverLabel`<br>`String?` | `null` | A short text shown while a mouse is over the button. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CButton.custom

Creates a button with any content.

| Parameter | Default | Description |
| --- | --- | --- |
| `_child`<br>`Widget` | **Required** |  |
| `onPressed`<br>`FutureOr<void> Function()?` | **Required** | Called when pressed. It may be async. |
| `haptic`<br>`CHaptic?` | `null` | Overrides the feedback chosen from the color and variant. |
| `variant`<br>`CVariant` | `CVariant.filled` | How much the button stands out. |
| `color`<br>`CColor?` | `null` | What the button means. The accent for `CVariant.filled` and gray for the others, unless set. |
| `size`<br>`CSize` | `CSize.md` | 40, 48 or 56 high. |
| `loading`<br>`bool?` | `null` | Shows a spinner and ignores presses. The button keeps its width.  By default, this happens while `onPressed` is running. Use false to turn that off, such as for a button that waits for a dialog. |
| `expand`<br>`bool` | `false` | Whether to fill the available width. |
| `style`<br>`CButtonStyle?` | `null` | Changes the look of this button only. |
| `semanticLabel`<br>`String?` | `null` | Read by screen readers instead of the label. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `onLongPress`<br>`VoidCallback?` | `null` | Called when held down. Offer the same in another place too, because it is hard to find. |
| `hoverLabel`<br>`String?` | `null` | A short text shown while a mouse is over the button. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CVariant

How much a colored component stands out.  It works with every color: `variant: .soft, color: .red`.

| Value | Meaning |
| --- | --- |
| `filled` | Full strength. For the main action. |
| `soft` | A quiet fill. |
| `outline` | Only an outline. |
| `ghost` | Nothing until touched. |


### CSize

The sizes shared by components, such as `CButton(size: .sm)`.

| Value | Meaning |
| --- | --- |
| `sm` | Compact. |
| `md` | The default. |
| `lg` | Prominent. |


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


