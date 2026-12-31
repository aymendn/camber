---
title: Introduction
group: Start
order: 1
description: "Camber is a set of Flutter widgets for building forms, navigation and feedback on mobile, desktop and web."
---

You can add a single control to a Material screen or build a whole app with Camber. It has no runtime dependency beyond Flutter.

## Three ideas

**The first text is a plain string, and the defaults look finished.**

```dart
CButton('Save', onPressed: save)
```

**One word changes the look.** `color` is the meaning, `variant` is the weight, `size` is the size.

```dart
CButton('Delete', color: .red, variant: .soft, onPressed: delete)
```

**One value changes the whole app,** and a style reaches every detail.

```dart
CApp(
  theme: const CThemeData(accent: .violet, radius: 8),
  home: const HomePage(),
)
```

## Find your way

- **Starting a project?** [Install Camber](docs/installation/) and run [your first screen](docs/first-screen/).
- **Working in an existing app?** Keep your [Material theme](docs/material/) and [router](docs/go-router/).
- **Building a design system?** Start with [theming](docs/theming/), then make [your own components](docs/your-own-component/).
- **Working with a coding agent?** Give it [the skill](docs/agents/).

## Before you ship

Camber is in early development, so expect breaking changes. Review API changes when you upgrade, and check [accessibility](docs/accessibility/) with your own content.
