---
title: Installation
group: Start
order: 2
description: "Add Camber to a Flutter project."
---

## Requirements

Use Flutter 3.47.0 or newer with Dart 3.13 or newer in the 3.x series. Check the version with `flutter --version`.

## Add the dependency

Run this from the app directory:

```sh
flutter pub add camber
```

## Import the widgets

```dart
import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
```

The first import includes components, tokens and themes. You can keep your existing `material.dart` import in a Material app. Restart the app after installing so Flutter includes the bundled font.
