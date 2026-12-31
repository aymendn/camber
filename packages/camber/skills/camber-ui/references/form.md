# Form

Check a group of fields together and submit them once they are valid.

## Usage

```dart
CForm(
  onSubmit: () => api.signUp(email, password),
  child: Column(
    spacing: 16,
    children: [
      CTextField(
        label: 'Email',
        validator: CValidators.all([
          CValidators.required(),
          CValidators.email(),
        ]),
        onChanged: (value) => email = value,
      ),
      CTextField.password(
        validator: CValidators.all([
          CValidators.required(),
          CValidators.minLength(8),
        ]),
        onChanged: (value) => password = value,
      ),
      const CButton.submit('Create account'),
    ],
  ),
)
```

Fields say what is wrong after the first try, then keep up while the user types. The first one with a problem gets the focus. The button shows progress until `onSubmit` is done.

## Check values

`CValidators` has `required`, `email`, `minLength`, `maxLength`, `min`, `max`, `match` and `pattern`, each with an optional message. All but `required` accept an empty field, so combine them with `all` when there has to be something. A validator is a function that returns what is wrong, or `null`:

```dart
CNumberField(
  label: 'Guests',
  value: guests,
  validator: (int? value) => value! > 8 ? 'We have eight seats' : null,
  onChanged: (value) => setState(() => guests = value),
)
```

Every field takes one, also selects, checkboxes, radios and dates.

## Show errors from a server

Set `error` on the field. It stays until you remove it.

## Submit from elsewhere

Pass a `CFormController` and call `submit`, `validate` or `reset`. `isSubmitting` is true while `onSubmit` runs. Another `submit` in the meantime waits for the same one instead of sending twice.

## Add your own field

Wrap any widget in a `CFormField`. Its builder receives the error to show.

## Keyboard focus

Tapping outside a text or code field dismisses the keyboard. Wrap custom field actions in Flutter’s `TextFieldTapRegion` to keep focus while using them. A valid submission releases focus inside the form. A failed check focuses the first invalid field. Field messages animate as they appear or disappear.

## API

### CForm

Checks a group of fields together, and submits them once they are valid.

Creates a form.

| Parameter | Default | Description |
| --- | --- | --- |
| `onSubmit`<br>`FutureOr<void> Function()` | **Required** | Called when the user submits and every field is valid. |
| `child`<br>`Widget` | **Required** | The fields, in any layout. |
| `controller`<br>`CFormController?` | `null` | Submits or resets the form from elsewhere. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CFormField

Adds your own kind of input to a `CForm`.

Creates a field.

| Parameter | Default | Description |
| --- | --- | --- |
| `value`<br>`T?` | **Required** | The current value. It stays with you, like everywhere in Camber. |
| `builder`<br>`Widget Function(BuildContext context, String? error)` | **Required** |  |
| `validator`<br>`FormFieldValidator<T>?` | `null` | An optional method that validates an input. Returns an error string to display if the input is invalid, or null otherwise. |
| `onReset`<br>`VoidCallback?` | `null` | An optional method to call when the form field is reset via `FormFieldState.reset`. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |


