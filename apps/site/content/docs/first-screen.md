---
title: Your first screen
group: Start
order: 3
description: "Run a settings screen that follows the system theme and lets the user change one preference."
---

## Run the example

Replace `lib/main.dart` in a sample project with the code below. Run `flutter run` and toggle reminders.

```dart
import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

void main() {
  final themes = CThemeController();
  runApp(WidgetsApp(
    color: const Color(0xFF0A0A0B),
    pageRouteBuilder: CPageRoute.from,
    builder: (context, child) =>
        CThemeRoot(controller: themes, child: child!),
    home: const Settings(),
  ));
}

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  bool reminders = true;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return ColoredBox(
      color: theme.colors.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: CSwitch(
            label: const Text('Daily reminders'),
            value: reminders,
            onChanged: (value) => setState(() {
              reminders = value;
            }),
          ),
        ),
      ),
    );
  }
}
```

## What owns the state

`WidgetsApp` creates the navigator. Its builder places `CThemeRoot` above that navigator, so new routes share the same controller. Keep the controller alive across builds. If a widget owns it, dispose it with that widget.

The switch reads `reminders` each time the screen builds. This example keeps the preference in memory. Save it in your app’s settings store if it should survive a restart.
