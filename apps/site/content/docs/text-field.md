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
  onChanged: updateEmail,
)
```

## Make a text area

Set `maxLines` above one. The field grows from `minLines` and scrolls at the limit. Use `maxLines: null` for unlimited growth inside a scrolling page.

```dart
const CTextField(
  label: 'Delivery instructions',
  minLines: 2,
  maxLines: 6,
)
```

## Validate and edit

Set `error` to explain how to fix invalid input. It replaces `description`, so keep the field’s name in `label`. Use `readOnly` for text people may select without editing.

Pass a `TextEditingController` when you need to set or clear the text from outside. Create it once in state and dispose it when the screen closes.

## API

<Api name="CTextField"/>

<Api name="CTextFieldVariant"/>

<Api name="CTextFieldStyle"/>
