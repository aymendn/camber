---
title: Introduction
group: Start
order: 1
description: "Camber is a set of Flutter widgets for building forms, navigation and feedback on mobile, desktop and web."
---

You can add a single control to a Material screen or build an app with Flutter’s widgets layer alone. Camber has no runtime dependency beyond Flutter.

## Try a control

Most controls take a value and a callback. Keep the value in your own state and rebuild when it changes. For example, inside a `State` with a `bool reminders` field:

```dart
CSwitch(
  label: const Text('Daily reminders'),
  value: reminders,
  onChanged: (value) => setState(() => reminders = value),
)
```

Try the [switch](docs/switch/) with a keyboard or touch, or open the [playground](playground/) to compare controls.

## Decide what to adopt

- **Starting a project?** [Install Camber](docs/installation/) and run [your first screen](docs/first-screen/).
- **Working in an existing app?** Keep your [Material theme](docs/material/) and [router](docs/go-router/). Camber reads its own theme and follows the system by default.
- **Building a design system?** Start with [theme tokens](docs/theming/). You can change every button or just the ones in a checkout flow.

## Before you ship

Camber is in development and installed from Git. Pin a revision, review API changes when you upgrade, and check [accessibility](docs/accessibility/) with your own content.
