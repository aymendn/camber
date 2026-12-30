---
title: Code field
group: Forms
order: 2
description: "Collect a short verification code in a single input displayed as separate characters."
example: code-field
demo: 0
---

## Usage

```dart
COtpField(
  label: 'Verification code',
  length: 6,
  groupLength: 3,
  onCompleted: verify,
)
```

## Match the code format

`groupLength` adds visual separators. The callback receives the code without those separators. Set `digitsOnly: false` for codes that include letters, or `obscureText: true` for a PIN.

## Handle completion

The field supplies the one-time-code autofill hint. A paste can complete the field in one edit. Guard against duplicate requests if you verify automatically, then set `error` and let the user correct the code if verification fails.

## API

<Api name="COtpField"/>

<Api name="CTextFieldStyle"/>
