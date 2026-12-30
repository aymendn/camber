---
title: Theming
group: Theming
order: 1
description: "Set defaults for the app, then change only the tokens or components that need to differ in one place."
---

## Read tokens

Call `CTheme.of(context)` inside `build`. The widget rebuilds when its nearest theme changes. Without an explicit theme, Camber picks light or dark from the platform.

```dart
final theme = CTheme.of(context);
return ColoredBox(
  color: theme.colors.surface,
  child: Text(
    'Order total',
    style: theme.typography.lg.semibold.copyWith(
      color: theme.colors.foreground,
    ),
  ),
);
```

Use `background` for the page, `surface` for a raised section, `foreground` for text and `muted` for secondary information. `radii` scales corners from one base value. `shadows` sets elevation. `CSpacing` supplies fixed gaps in logical pixels.

## Theme the whole app

Create the controller once. A family holds the light and dark themes. Pass `highContrastLight` and `highContrastDark` to `CThemeFamily` if you have separate high-contrast palettes.

```dart
final themes = CThemeController(
  theme: CThemeFamily.accent(const Color(0xFF315ACD))
      .map((t) => t.copyWith(radii: const CRadii(10))),
);
```

Put `CThemeRoot` in the app builder so the navigator and its overlays inherit it. See [your first screen](docs/first-screen/) for a complete app.

```dart
WidgetsApp(
  color: const Color(0xFF0A0A0B),
  pageRouteBuilder: CPageRoute.from,
  builder: (context, child) => CThemeRoot(
    controller: themes,
    transition: .reveal,
    child: child!,
  ),
  home: const Settings(),
)
```

## Change one section

`CTheme.override` runs its transform again when the parent changes. This keeps a section’s accent while the rest of its palette follows the app. Read the result from a descendant context.

```dart
CTheme.override(
  (t) => t.withAccent(const Color(0xFF7042AC)),
  child: checkout,
)
```

Use `CTheme(data: fixedTheme, child: checkout)` when that section should keep an independent theme. A sheet opened with the section’s context follows its overrides even while open.

## Style one component kind

Use `withStyle` to change every instance of a kind. Add `when` for a particular size, variant or color that the component supports.

```dart
themes.theme = themes.theme.map((t) => t
    .withStyle(const CButtonStyle(radius: 12))
    .withStyle(
      const CButtonStyle(height: 60),
      when: CSize.lg,
    ));
```

Button styles merge in order, starting with the built-in defaults, then the general button style, size, variant and finally the instance. Unset fields keep the earlier value.

## Style one instance

Pass `style` directly. This button keeps the theme’s height and colors but has square corners.

```dart
CButton(
  style: const CButtonStyle(radius: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

## Add your own tokens

Store a value by type with `withExtension`. A record gives you value equality. Use a distinct type for each token set and register it in every theme that needs it.

```dart
typedef ChartTokens = ({Color gain, Color loss});

final charts = CThemeData.light().withExtension<ChartTokens>((
  gain: const Color(0xFF176040),
  loss: const Color(0xFFAE2931),
));
```

Below `CTheme(data: charts, child: chart)`, read `CTheme.of(context).extension<ChartTokens>().gain`. Use `maybeExtension<ChartTokens>()` if the tokens are optional. A second value of the same type replaces the first.

## Animate a change

Change the controller from an event handler below the root. Set `mode` to `.system` to follow the device again.

```dart
final controller = CThemeController.of(context);
controller.mode = .dark;
```

The root fades by default. `.reveal` grows from the last touch and `.none` switches immediately. Use `controller.update(mode: .light, animate: false)` to skip a single transition. The root also skips animation when the device requests reduced motion.

## API

<Api name="CThemeRoot"/>

<Api name="CThemeFamily"/>

<Api name="CThemeMode"/>

<Api name="CThemeTransition"/>
