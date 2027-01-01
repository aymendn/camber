# Text field

Collect a line of text or let a longer answer grow into a text area.

## Usage

```dart
CTextField(
  label: 'Email',
  placeholder: 'name@example.com',
  keyboardType: TextInputType.emailAddress,
  onChanged: (value) => email = value,
)
```

## Ready-made fields

```dart
CTextField.password(onChanged: (value) => password = value)
```

```dart
CTextField.search(placeholder: 'Search orders', onChanged: filter)
```

The password has a button to show it, and the search one to clear it.

## Make a text area

Set `maxLines` above one. The field grows from `minLines` and scrolls at the limit. Use `maxLines: null` for unlimited growth inside a scrolling page.

```dart
const CTextField(
  label: 'Delivery instructions',
  minLines: 2,
  maxLines: 6,
  maxLength: 500,
)
```

## Validate and edit

In a [form](form.md), set `validator`. Elsewhere, set `error` to explain how to fix the input. It replaces `description`, so keep the field’s name in `label`.

Start with `initialValue`. Pass a `TextEditingController` only when you need to change the text from outside.

## Format while typing

Add a `CMaskFormatter` or `CCurrencyFormatter` to `inputFormatters` for phone numbers, cards and money. See [input formatting](input-formatting.md).

## Add a unit

`prefixText` and `suffixText` stay around the text, such as `https://` or `per month`. They are not part of the value. `size` changes the height, and `onCleared` is called by the button of a `clearable` field.

## API

### CTextField

Lets the user type text.

Creates a text field.

| Parameter | Default | Description |
| --- | --- | --- |
| `controller`<br>`TextEditingController?` | `null` | Holds the text. You only need one to change the text from outside. |
| `initialValue`<br>`String?` | `null` | The text to start with, without a `controller`. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `label`<br>`String?` | `null` | Shown above the field. |
| `description`<br>`String?` | `null` | Shown below the field, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the current text. Also highlights the field. |
| `placeholder`<br>`String?` | `null` | Shown while the field is empty. "Search" for a search field, unless set. |
| `leading`<br>`Widget?` | `null` | Shown before the text, usually an icon. |
| `trailing`<br>`Widget?` | `null` | Shown after the text, such as an icon or a small button. |
| `clearable`<br>`bool` | `false` | Whether to show a button that empties the field. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on the page. |
| `size`<br>`CSize` | `CSize.md` | How large the field is. |
| `enabled`<br>`bool` | `true` | Whether the field can be used. |
| `readOnly`<br>`bool` | `false` | Whether the text can be selected but not changed. |
| `obscureText`<br>`bool` | `false` | Whether to hide the text, for passwords. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `maxLines`<br>`int?` | `1` | How many lines to show before scrolling. Null for no limit.  Anything but 1 makes this a text area, which grows from `minLines` as the user types. |
| `minLines`<br>`int?` | `null` | How many lines to show while there is less text. By default 3, or `maxLines` if that is less. |
| `maxLength`<br>`int?` | `null` | The most characters the user can type. Also shows how many there are. |
| `keyboardType`<br>`TextInputType?` | `null` | Which keyboard to show. By default the one that suits a `CMaskFormatter` or `CCurrencyFormatter` in `inputFormatters`. |
| `textInputAction`<br>`TextInputAction?` | `null` | The action button on the keyboard. |
| `textCapitalization`<br>`TextCapitalization` | `TextCapitalization.none` | When the keyboard switches to capitals. |
| `autofillHints`<br>`Iterable<String>?` | `null` | What the system can fill in, such as `AutofillHints.email`. |
| `inputFormatters`<br>`List<TextInputFormatter>?` | `null` | Restricts or formats what is typed. See `CMaskFormatter` for phone and card numbers, and `CCurrencyFormatter` for money. |
| `onChanged`<br>`ValueChanged<String>?` | `null` | Called on every edit. |
| `onSubmitted`<br>`ValueChanged<String>?` | `null` | Called when the user is done typing. |
| `onCleared`<br>`VoidCallback?` | `null` | Called when the clear button was pressed, after `onChanged`. |
| `onTapOutside`<br>`TapRegionCallback?` | `null` | Called for a tap next to the field, in place of taking the focus away. |
| `autocorrect`<br>`bool` | `true` | Whether the device may correct what is typed. Never for hidden text. |
| `textAlign`<br>`TextAlign` | `TextAlign.start` | How the text lines up in the field. |
| `textDirection`<br>`TextDirection?` | `null` | The direction of the text, if it is not that of the page. Phone numbers and links read from left to right everywhere. |
| `prefixText`<br>`String?` | `null` | Text in front of what is typed, such as `https://`. Not a part of it. |
| `suffixText`<br>`String?` | `null` | Text behind what is typed, such as `kg`. Not a part of it. |
| `validator`<br>`FormFieldValidator<String>?` | `null` | Returns what is wrong with the text, or null. See `CValidators`.  It runs when the `CForm` around the field is submitted. |
| `style`<br>`CFieldStyle?` | `null` | Changes the look of this field only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CTextField.password

Creates a field that hides what is typed, with a button to show it.

| Parameter | Default | Description |
| --- | --- | --- |
| `controller`<br>`TextEditingController?` | `null` | Holds the text. You only need one to change the text from outside. |
| `initialValue`<br>`String?` | `null` | The text to start with, without a `controller`. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `label`<br>`String?` | `'Password'` | Shown above the field. |
| `description`<br>`String?` | `null` | Shown below the field, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the current text. Also highlights the field. |
| `placeholder`<br>`String?` | `null` | Shown while the field is empty. "Search" for a search field, unless set. |
| `leading`<br>`Widget?` | `null` | Shown before the text, usually an icon. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on the page. |
| `size`<br>`CSize` | `CSize.md` | How large the field is. |
| `enabled`<br>`bool` | `true` | Whether the field can be used. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `textInputAction`<br>`TextInputAction?` | `null` | The action button on the keyboard. |
| `autofillHints`<br>`Iterable<String>?` | `const [AutofillHints.password]` | What the system can fill in, such as `AutofillHints.email`. |
| `onChanged`<br>`ValueChanged<String>?` | `null` | Called on every edit. |
| `onSubmitted`<br>`ValueChanged<String>?` | `null` | Called when the user is done typing. |
| `onTapOutside`<br>`TapRegionCallback?` | `null` | Called for a tap next to the field, in place of taking the focus away. |
| `validator`<br>`FormFieldValidator<String>?` | `null` | Returns what is wrong with the text, or null. See `CValidators`.  It runs when the `CForm` around the field is submitted. |
| `style`<br>`CFieldStyle?` | `null` | Changes the look of this field only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CTextField.search

Creates a field with a search icon and a button to clear it.

| Parameter | Default | Description |
| --- | --- | --- |
| `controller`<br>`TextEditingController?` | `null` | Holds the text. You only need one to change the text from outside. |
| `initialValue`<br>`String?` | `null` | The text to start with, without a `controller`. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `label`<br>`String?` | `null` | Shown above the field. |
| `placeholder`<br>`String?` | `null` | Shown while the field is empty. "Search" for a search field, unless set. |
| `trailing`<br>`Widget?` | `null` | Shown after the text, such as an icon or a small button. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.inset` | How the field sits on the page. |
| `size`<br>`CSize` | `CSize.md` | How large the field is. |
| `enabled`<br>`bool` | `true` | Whether the field can be used. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `onChanged`<br>`ValueChanged<String>?` | `null` | Called on every edit. |
| `onSubmitted`<br>`ValueChanged<String>?` | `null` | Called when the user is done typing. |
| `onCleared`<br>`VoidCallback?` | `null` | Called when the clear button was pressed, after `onChanged`. |
| `onTapOutside`<br>`TapRegionCallback?` | `null` | Called for a tap next to the field, in place of taking the focus away. |
| `style`<br>`CFieldStyle?` | `null` | Changes the look of this field only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CFieldVariant

How a field sits on the page.

| Value | Meaning |
| --- | --- |
| `surface` | Raised, for forms on the page. |
| `inset` | A translucent inset, for forms inside cards and dialogs. |
| `outline` | Only an outline. |


### CFieldStyle

The look of everything that is filled in: text, number and date fields, and selects. In a theme, it changes all of them at once.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `background`<br>`CColor?` | `null` | The fill. |
| `foreground`<br>`CColor?` | `null` | What is filled in. |
| `placeholder`<br>`CColor?` | `null` | The placeholder and the icons. |
| `border`<br>`CBorder?` | `null` | The outline. |
| `shadow`<br>`CShadow?` | `null` | The elevation. |
| `radius`<br>`CRadius?` | `null` | The corners. `CRadius.md` by default. |
| `height`<br>`double?` | `null` | The height of a single line. Grows if large text needs more room. |
| `padding`<br>`EdgeInsetsGeometry?` | `null` | The space around the text. |
| `text`<br>`TextStyle?` | `null` | The font of what is filled in. |
| `label`<br>`TextStyle?` | `null` | The font of the label above the field. |
| `hovered`<br>`CStateStyle?` | `null` | While a mouse is over it. |
| `focused`<br>`CStateStyle?` | `null` | While it is being filled in. A border here replaces the focus ring. |
| `disabled`<br>`CStateStyle?` | `null` | While it can't be used. |
| `error`<br>`CStateStyle?` | `null` | While something is wrong with the value. |
| `readOnly`<br>`CStateStyle?` | `null` | Changes for a field that only shows its text. |
| `sizes`<br>`Map<CSize, CFieldStyle>?` | `null` | More changes for one size. |
| `variants`<br>`Map<CFieldVariant, CFieldStyle>?` | `null` | More changes for one variant. |


