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

<Api name="COtpField"/>

<Api name="COtpFieldStyle"/>
