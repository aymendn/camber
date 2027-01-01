---
title: Text field
group: Forms
order: 1
description: "Collect a line of text or let a longer answer grow into a text area."
example: text-field
demo: 0
---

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

In a [form](docs/form/), set `validator`. Elsewhere, set `error` to explain how to fix the input. It replaces `description`, so keep the field’s name in `label`.

Start with `initialValue`. Pass a `TextEditingController` only when you need to change the text from outside.

## Format while typing

Add a `CMaskFormatter` or `CCurrencyFormatter` to `inputFormatters` for phone numbers, cards and money. See [input formatting](docs/input-formatting/).

## Add a unit

`prefixText` and `suffixText` stay around the text, such as `https://` or `per month`. They are not part of the value. `size` changes the height, and `onCleared` is called by the button of a `clearable` field.

## API

<Api name="CTextField"/>

<Api name="CFieldVariant"/>

<Api name="CFieldStyle"/>
