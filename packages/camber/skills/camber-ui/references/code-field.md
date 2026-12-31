# Code field

Collect a short verification code in a single input displayed as separate characters.

## Usage

```dart
COtpField(
  label: 'Verification code',
  groupLength: 3,
  onCompleted: verify,
)
```

## Match the code format

`length` is six by default, and `groupLength` adds a gap between groups. Set `digitsOnly: false` for codes that include letters, or `obscureText: true` for a PIN.

## Handle completion

Codes can be pasted, or filled in by the system. If verification fails, set `error` and let the user correct the code.

## Fill it in

`initialValue` is there from the start, for example from a link. `semanticLabel` says what the code is for, and `readOnly: true` only shows it.

## API

### COtpField

Lets the user enter a short code, such as one sent by text message.  The code can be pasted, and the system offers to fill it in when it arrives.

Creates a code field.

| Parameter | Default | Description |
| --- | --- | --- |
| `length`<br>`int` | `6` | How many characters the code has. |
| `groupLength`<br>`int?` | `null` | How many characters to show before a dash, such as 3 for `123-456`. Null for no dashes. |
| `controller`<br>`TextEditingController?` | `null` | Holds the code. The field makes its own if there is none. |
| `initialValue`<br>`String?` | `null` | The code to start with, without a `controller`. |
| `focusNode`<br>`FocusNode?` | `null` | Controls the keyboard focus. |
| `label`<br>`String?` | `null` | Shown above the field. |
| `description`<br>`String?` | `null` | Shown below the field, unless there is an `error`. |
| `error`<br>`String?` | `null` | What is wrong with the code. Also highlights the field. |
| `validator`<br>`FormFieldValidator<String>?` | `null` | Returns what is wrong with the code, or null. See `CValidators`. |
| `variant`<br>`CFieldVariant` | `CFieldVariant.surface` | How the field sits on the page. |
| `semanticLabel`<br>`String?` | `null` | Names the field for screen readers. By default, they read the `label`. |
| `enabled`<br>`bool` | `true` | Whether the field can be used. |
| `readOnly`<br>`bool` | `false` | Whether the code can only be read and copied. |
| `autofocus`<br>`bool` | `false` | Whether to take focus when first shown. |
| `obscureText`<br>`bool` | `false` | Whether to hide the code, for PINs. |
| `digitsOnly`<br>`bool` | `true` | Whether to accept only 0 to 9, or any letter as well. |
| `onChanged`<br>`ValueChanged<String>?` | `null` | Called on every edit. |
| `onCompleted`<br>`ValueChanged<String>?` | `null` | Called when the last character is entered. |
| `style`<br>`COtpFieldStyle?` | `null` | Changes the look of this field only. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### COtpFieldStyle

The look of a `COtpField`.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `cell`<br>`CFieldStyle?` | `null` | Each box. Every kind of field follows `CFieldStyle` in the theme. |
| `width`<br>`double?` | `null` | The largest width of a box. |
| `gap`<br>`double?` | `null` | The space between boxes. |


