---
title: Accessibility
group: Guides
order: 1
description: "Check that people can understand and operate your screen with touch, a keyboard and a screen reader."
---

## Name each action

Prefer a visible label. For an icon, name the result of activating it. Avoid repeating its role in the label.

```dart
CButton.icon(searchIcon, label: 'Search messages', onPressed: search)
```

## Translate the built-in words

Camber says a few words by itself, such as “Close” and “Loading”. They are in English until you put a `CLabels` in the theme:

```dart
const CThemeData(
  extensions: [CLabels(close: 'Schließen', search: 'Suche')],
)
```

## Test the whole flow

1. Use Tab and Shift+Tab to move through controls. Check for a visible focus ring and a way to close overlays without touching the screen.
2. Turn on TalkBack or VoiceOver. Listen for the name, role, state and value of each control. Check that labels are spoken once.
3. Increase text size and try a narrow screen. Let labels wrap and keep actions reachable by scrolling.
4. Check both themes, high contrast and [reduced motion](docs/motion/). Pair error colors with text explaining how to recover.

## API

<Api name="CLabels"/>
