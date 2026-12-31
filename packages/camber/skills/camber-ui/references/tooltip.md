# Tooltip

Explain an unfamiliar control on hover, keyboard focus or long press.

## Usage

```dart
CTooltip(
  'Archive',
  excludeFromSemantics: true,
  child: CButton.icon(archiveIcon, label: 'Archive', onPressed: archive),
)
```

## Avoid duplicate speech

Here the button already announces “Archive”. Leave `excludeFromSemantics` off when the message adds information.

## Keep it short

Set `delay` for the hover wait and `side` for preferred placement. Keep required instructions visible. Use a [popover](popover.md) for interactive content.

## Show a shortcut

`shortcut` adds keys after the text. `CTooltip.rich` takes a `TextSpan` for text with several styles. Escape hides a tooltip, and `enabled: false` turns it off.

## API

### CTooltip

Explains what something does, on hover, keyboard focus or long press.

Creates a tooltip.

| Parameter | Default | Description |
| --- | --- | --- |
| `message`<br>`String` | **Required** | The explanation. A few words are enough. |
| `child`<br>`Widget` | **Required** | What it is about. |
| `shortcut`<br>`String?` | `null` | The keys that do the same, like `⌘K`. Shown after the text. |
| `enabled`<br>`bool` | `true` | Whether the tooltip can appear. |
| `side`<br>`CSide` | `CSide.top` | Which side to show it on, if there is room. |
| `delay`<br>`Duration` | `const Duration(milliseconds: 500)` | How long the pointer has to rest on `child`. Moving on to another tooltip shows that one right away. |
| `excludeFromSemantics`<br>`bool` | `false` | Whether to hide `message` from screen readers, for when it only repeats the label of `child`. |
| `style`<br>`CTooltipStyle?` | `null` | Changes the look of this tooltip only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CTooltip.rich

Creates a tooltip with styled text.

| Parameter | Default | Description |
| --- | --- | --- |
| `span`<br>`InlineSpan` | **Required** | The styled text of `CTooltip.rich`. |
| `child`<br>`Widget` | **Required** | What it is about. |
| `shortcut`<br>`String?` | `null` | The keys that do the same, like `⌘K`. Shown after the text. |
| `enabled`<br>`bool` | `true` | Whether the tooltip can appear. |
| `side`<br>`CSide` | `CSide.top` | Which side to show it on, if there is room. |
| `delay`<br>`Duration` | `const Duration(milliseconds: 500)` | How long the pointer has to rest on `child`. Moving on to another tooltip shows that one right away. |
| `excludeFromSemantics`<br>`bool` | `false` | Whether to hide `message` from screen readers, for when it only repeats the label of `child`. |
| `style`<br>`CTooltipStyle?` | `null` | Changes the look of this tooltip only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CTooltipStyle

The look of a `CTooltip`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `panel`<br>`CPartStyle?` | `null` | The box around the text. |
| `maxWidth`<br>`double?` | `null` | The width at which text wraps. |


