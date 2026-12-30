---
title: Installation
group: Start
order: 2
description: "Add Camber to a Flutter project from Git. The package is not on pub.dev yet."
---

## Requirements

Use Flutter 3.47.0 or newer with Dart 3.13 or newer in the 3.x series. Check the version with `flutter --version`. Git must be on your path.

## Add the dependency

Merge this entry into the existing `dependencies` section of `pubspec.yaml`. The repository also contains the gallery and site, so keep the package path.

```yaml
dependencies:
  camber:
    git:
      url: https://github.com/aymendn/camber.git
      path: packages/camber
```

Run `flutter pub get` from the app directory. For a fixed version, add `ref` under `git` at the same indentation as `path` and use a commit SHA. Commit the app’s lockfile.

## Import the widgets

```dart
import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
```

The first import includes components, tokens and themes. You can keep your existing `material.dart` import in a Material app. Restart the app after installing so Flutter includes the bundled font.
