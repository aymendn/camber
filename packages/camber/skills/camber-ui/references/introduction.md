# Introduction

Camber is a set of Flutter widgets for building forms, navigation and feedback on mobile, desktop and web.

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

- **Starting a project?** [Install Camber](installation.md) and run [your first screen](first-screen.md).
- **Working in an existing app?** Keep your [Material theme](material.md) and [router](go-router.md).
- **Building a design system?** Start with [theming](theming.md), then make [your own components](your-own-component.md).
- **Working with a coding agent?** Give it [the skill](https://aymendn.github.io/camber/docs/agents/).

## Before you ship

Camber is in early development, so expect breaking changes. Review API changes when you upgrade, and check [accessibility](accessibility.md) with your own content.
