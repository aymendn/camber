---
title: Your first screen
group: Start
order: 3
description: "Run a settings screen with dark mode, in about thirty lines."
---

## Run the example

Replace `lib/main.dart` in a new project with the code below, and run `flutter run`.

```dart
import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const CApp(home: Settings()));

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  bool reminders = true;

  @override
  Widget build(BuildContext context) => CScaffold(
    title: 'Settings',
    children: [
      CSwitch(
        label: 'Daily reminders',
        value: reminders,
        onChanged: (value) => setState(() => reminders = value),
      ),
      CSwitch(
        label: 'Dark mode',
        value: context.themeMode == .dark,
        onChanged: (dark) => context.themeMode = dark ? .dark : .light,
      ),
    ],
  );
}
```

## What each part does

- [CApp](docs/app/) sets up the theme, pages and text of the app.
- [CScaffold](docs/scaffold/) is a page. It takes care of the title, scrolling, safe areas and spacing.
- The switches show the values you give them, and tell you when the user wants another one. Without `onChanged` they are disabled.

## Make it yours

Add a design to the app, and everything follows:

```dart
CApp(
  theme: const CThemeData(accent: .green, radius: 12),
  home: const Settings(),
)
```

[Theming](docs/theming/) shows how far that goes.
