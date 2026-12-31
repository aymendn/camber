# Camber API v2

Status: built on 2026-12-31, including the 12-task agent eval suite in [evals/](../evals/README.md). The [docs](../apps/site/content/docs) describe what exists. This file keeps the reasons.

What turned out differently:

- Buttons and chips share one `CVariant`. `.soft` without a color is neutral, and icon buttons are `.ghost`.
- Menu items stay widgets, so your own can stand between them.
- Destinations are called `CDestination`, for the navigation bar and the sidebar.
- `CDateField(time: true)` picks a day and a time. `CTimeField` is for a time alone.
- The skill is `packages/camber/skills/camber-ui`, because the `skills` tool wants the name of the package first. Its reference pages are generated from the docs.
- The Material rule allows an import with `show`, which is how you say that you mean it.
- A page removes the safe areas for what is inside of it, so a nested list does not add them again.

This file has the rules and the plan. Every component, with its full signature and real screens, is in [components.md](components.md).

Based on the source of forui, shadcn_ui, shadcn_flutter, TDesign and Moon, their 1,566 GitHub issues, and a prototype. GPT Astra 6.3 and Gemini Neon 4 each researched, then tried to break the draft.

## The idea

**Everything you customize is a partial.** The app theme, a theme for part of the screen, a component style and a single state all work the same way: say only what you want to change. The rest is worked out from the theme each time a component builds.

There is one rule for conflicts: **the closest one wins.**

## Five depths, same words

```dart
// 0. It just works
CButton('Delete', onPressed: remove)

// 1. One word
CButton('Delete', onPressed: remove, color: .red)

// 2. One line
CButton('Delete', onPressed: remove, style: .new(radius: .full))

// 3. Per state
CButton('Delete', onPressed: remove, style: .new(
  color: .red,
  hovered: .new(background: .pink),
  pressed: .new(scale: .95),
  disabled: .new(opacity: .3),
))

// 4. Your own component, on CPressable, CPopup, CFieldFrame and CStyle
```

`color: .red` also picks the text color, hover and press. It works with every variant: `variant: .soft, color: .red` is a soft red button.

## A design system

```dart
runApp(const CApp(
  theme: CThemeData(accent: .violet, radius: 12, font: 'Geist'),
  home: Home(),
));
```

A full brand is one constant. It covers light and dark:

```dart
abstract final class Brand {
  static const crust = CColor.adaptive(light: .new(0xFFB45309), dark: .new(0xFFE59A4B));
}

abstract final class AppButtons {
  static const promo = CButtonStyle(color: .violet, radius: .full, sizes: {.lg: .new(height: 60)});
}

const bakery = CThemeData(
  accent: Brand.crust,
  background: .adaptive(light: .new(0xFFFAF6F0), dark: .new(0xFF1A1410)),
  headingFont: 'Fraunces',
  radius: 8,
  styles: [
    CButtonStyle(radius: .full, variants: {.ghost: .new(foreground: .accent)}),
    CCardStyle(border: .new(.accent), padding: .all(20)),
    CMenuStyle(item: .new(radius: .sm)),
  ],
);

CButton('Order now', onPressed: order, style: AppButtons.promo)   // a custom variant is a style with a name
CTheme(data: const CThemeData(accent: .pink), child: checkout)    // part of the screen
CTheme(mode: .dark, child: hero)                                  // always dark
```

`CApp` is optional. A single Camber widget also works inside an existing Material app.

## Forms

```dart
CForm(
  onSubmit: signUp,                       // only called when every field is valid
  child: Column(spacing: 16, children: [
    CTextField(label: 'Email', validator: CValidators.email(), onChanged: (v) => email = v),
    CSelect(
      label: 'Role',
      value: role,
      onChanged: (v) => setState(() => role = v),
      validator: CValidators.required(),
      options: const [COption('Admin', value: 'admin'), COption('Member', value: 'member')],
    ),
    const CButton.submit('Create account'),
  ]),
)
```

The submit button shows progress while `signUp` runs. The first invalid field gets the focus. Fields validate on submit, then as they change. Server errors go in `error:`. It builds on Flutter's own `Form`, so there are no string ids and no casts.

## Decisions

| Decision | Why | Rejected |
|---|---|---|
| **Our own `CColor` type** with `.red`, `.accent`, `.surface`, `.new(0xFF…)`, `.from(anyColor)` and `.adaptive(light:, dark:)`. | Autocomplete lists every option, and `.accent` follows dark mode and nested themes, even in a `const`. Mistakes are compile errors. | Flutter's `Color`: Dart can't add `.red` to it. Making theme colors a kind of `Color` crashed in seven framework code paths, including the data the widget inspector reads. |
| **Text is a `String`**, and `.custom(child:)` takes any widget. Required text comes first (`CButton('Save')`), optional text is named (`label:`). | Shorter, and the component controls contrast, overflow and screen readers. Today fields take a `String` and checkboxes a `Widget`. | `child: Text(…)` everywhere. It is familiar from Flutter, but longer. |
| **`variant` is emphasis, `color` is meaning.** `.filled .soft .outline .ghost`, for buttons, chips and alerts. | Four variants and any color replace seven fixed variants. | `primary`, `secondary`, `tertiary`, `danger`, `dangerSoft`. Cards, fields and tabs get names that describe their shape, such as `.segmented`. |
| **One theme for light and dark.** `CThemeData` replaces `CThemeFamily`, `withStyle`, `withAccent`, `map` and `override`. | One concept instead of six, and all of it can be `const`. | Functions that transform a theme. Rare relative changes can read the theme in a `Builder`. |
| **`styles:` is a list.** | Your own components join in the same way as ours. | A named field for each component. |
| **Three kinds of style:** a component names its parts, `CPartStyle` styles any part, `CStateStyle` styles any state. | You learn two types once, and they work in every component. States have no height, padding or radius, so hovering can't make the layout jump. | Separate part and state types for each component. |
| **`radius` is the button radius,** and everything else scales with it. | Today `radius: 12` gives 36 on a button, because it is multiplied by three. The default becomes 24, which keeps the current look. | |
| **Values stay with you:** `value` and `onChanged`, like Flutter. `null` means nothing is selected. | One source of truth. Forms getting out of sync is a repeated complaint in four kits. | A second mode where components keep their own value. Text fields still take a controller or an initial value. |
| **Overlays are static methods:** `CDialog.show`, `CDialog.confirm`, `CSheet.show`, `CToast.show(context, 'Saved')`. | You find them by typing the component's name. | `showCDialog`, `showCSheet`, `showCToast`. |
| **`onPressed` may be async.** The button shows progress and ignores more taps. | Nobody has to manage a loading flag. | `loading: false` turns it off, for example when the button opens a dialog. `loading: true` forces it. |
| **You never run code generation.** | It is the main cost of customizing forui deeply. | We generate the repetitive parts ourselves and check them in. |

| **The scaffold owns the page.** `CScaffold(title:, children:)`, `.list`, `.slivers` and `.custom` handle scrolling, padding, safe areas and the keyboard. | These are written by hand on every screen today, and usually with a mistake. | A `body:` that takes anything, where you bring your own scroll view. That is `.custom` now. |
| **Motion is data.** `CSpring` is one movement, `CTransition` is how something arrives, `CMotion` is the whole app. | One type works for pages, dialogs, menus and your own widgets. All of it can be `const`. | Presets only. |

### Precedence, exactly

1. Component default
2. App styles, in list order
3. Styles from `CTheme`, outer to inner
4. Parameters on the widget, such as `color`
5. `style` on the widget

Within one style, the more specific part wins: base, then size, then variant, then state. States apply in the order hovered, focused, pressed. Disabled replaces all three.

- A closer `color` replaces the whole paint: background, text and border.
- A closer `background` also beats every weaker hover color.
- A text color you set stays, until a closer style sets `.auto`.
- If nothing sets a hover or press color, it is derived from the final background.

## How it works inside

- **Keep:** color derivation, springs, popup positioning, sheets, the theme transition, and overlays that follow the theme. They are ahead of the other kits.
- **Replace:** the public surface, `CThemeData`, and how styles resolve.
- **Style engine:** each layer is flattened for the current size, variant and states, then the layers are stacked. Resolved styles are cached per theme.
- **Fix on the way:** hover and press colors are looked up separately today, so a style can't react to both at once.
- **Parts:** one widget, `CSurface`, draws every part of every component. States resolve per item: `CSelectStyle(menu: .new(item: .new(selected: …)))`. Merging two styles also merges the parts inside them.
- **Dependencies:** still only `widgets.dart`. Flutter 3.50 deprecates the built-in Material library, and upgrades breaking kits is a repeated complaint in four of the five.

## Made for agents

The order matters: make the mistake impossible, then make it a lint, then document it.

1. **Types.** These all fail to compile today against the proposed signatures: a raw `Color`, `child: Text()` on a button, a theme color in a `TextStyle`, a height in a hover state, `radius: 8` in a style, and `variant: .primary`.
2. **One naming law,** checked in CI over the whole public API: `CFoo` has `CFooStyle`, and the same idea always has the same name (`color`, `size`, `variant`, `style`, `label`, `description`, `error`, `leading`, `trailing`, `onPressed`, `onChanged`).
3. **`camber_lints`,** an official analyzer plugin with quick fixes. Start with four rules: wrap a raw color, no Material import, no hard-coded left and right, and don't set both `color` and `style.background`.
4. **One known limit:** Dart can't work out the type of `.light` inside a list, so write it on the component: `CTabs<CThemeMode>(…)`, `CTable<Order>(…)`. The skill teaches it.
5. **A skill inside the package** (`skills/camber`). `dart run skills@ get` installs it for Claude Code, Codex and others. Also `llms.txt` and one Markdown page per component.
6. **Every snippet compiles in CI.** The first example in shadcn_flutter's own skill does not.
7. **Agent evals.** Twelve tasks, several models, on every release. Measure how often the first try passes analysis and its test, and aim for 95%. This is how we find out if agents really make no mistakes.

## Plan

Done: 1 to 5 and the 12-task agent evals ([evals/RESULTS.md](../evals/RESULTS.md)). Left: ready-made languages for `CLabels`, which need native speakers.

### 1. Prove it on the hardest parts
**Built:** `CScaffold`, `CAppBar`, `CSpring`, `CTransition`, `CMotion`, `CReveal`, `CSpringBuilder`.

**Next:** Style engine, `CSurface`, `CColor`, `CRadius`, `CThemeData`, `CTheme`, `CApp`, then `CButton`, `CTextField` and `CSelect`.

**Done when** the login and settings screens are written with it, the first evals run, and you like how it reads. Then the API freezes.

### 2. Move everything over
All 35 components, the gallery and the docs. The naming check, `camber_lints`, the skill and the compiled snippets. The tests from "Bugs to prevent" below.

### 3. Close the gaps people feel first
- **Text field:** clear button, show password, tap outside.
- **Select:** async search, clear, a "Create new…" row.
- **`CForm`** and validators.
- **`CContextMenu`,** on top of the menu we have.
- **Calendar languages.**

### 4. New components

| Order | Component | Demand | Example request |
|---|---|---|---|
| 1 | Time and date-time field | 31, with date pickers | [forui#362](https://github.com/duobaseio/forui/issues/362) |
| 2 | Multi-select | 14 | [shadcn_ui#122](https://github.com/nank1ro/flutter-shadcn-ui/issues/122) |
| 3 | Autocomplete | 28, with searchable select | [forui#667](https://github.com/duobaseio/forui/issues/667) |
| 4 | Side drawer | 22, with bottom sheet | [shadcn_flutter#130](https://github.com/sunarya-thito/shadcn_flutter/issues/130) |
| 5 | Swipeable tab pages | 13 | [forui#618](https://github.com/duobaseio/forui/issues/618) |
| 6 | Sidebar | 32 | [shadcn_ui#239](https://github.com/nank1ro/flutter-shadcn-ui/issues/239) |
| 7 | Table, lazy from the start | 12 | [forui#563](https://github.com/duobaseio/forui/issues/563) |
| 8 | Carousel | 15 | [shadcn_ui#244](https://github.com/nank1ro/flutter-shadcn-ui/issues/244) |
| 9 | Breadcrumb, pagination | 12, 11 | [shadcn_ui#236](https://github.com/nank1ro/flutter-shadcn-ui/issues/236) |
| 10 | Stepper, tree, toggle group | 11, 9, 7 | [shadcn_ui#242](https://github.com/nank1ro/flutter-shadcn-ui/issues/242) |

Demand is user-filed issues, 👍 and distinct commenters added up, as classified by Neon. Read it as a ranking, not as exact numbers. The order puts phone components first, because that is Camber's strength, so the sidebar comes after smaller phone gaps.

### 5. Help people adopt it
Ready-made screens for sign in, settings and dashboards (demand 25). A theme builder on the site that exports one `CThemeData` (24).

### Not in the core package
Charts, file upload, image viewer, phone input and region picker need plugins or large data sets. Icon fonts added 1 to 2 MB to other kits.

## Bugs to prevent

These came back in several kits, so each gets a test:

- An open dialog, sheet or menu follows a theme change.
- Popups stay in place inside nested navigators and near the edges.
- Two quick taps on the backdrop close only the top overlay.
- Closed overlays don't catch taps or stay visible to screen readers.
- Paste works in empty and password fields.
- `onChanged` fires once per action, and never while building.
- Clicking with a mouse shows no focus ring.
- Everything mirrors in right-to-left, except codes and checkmarks.
- Every component survives tight, unbounded and zero sizes.
- Leaving a screen in the middle of an animation throws nothing.

## What is proven, and what isn't

**Proven:** a throwaway prototype of the button and theme passes 16 tests: precedence, nested selectors, hover, radius, dark mode, capturing the theme for overlays, and async presses. The signatures of every component compile, and so do three full screens, a brand and a custom component written with them.

**Not proven yet:** springs between state styles, live theme changes in overlays, styles for compound components, `CForm`, performance on a device, and the web. Phase 1 covers the first four.

**An estimate:** Neon rewrote four screens from 500 lines to 340. The new versions can't run yet.
