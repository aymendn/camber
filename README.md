<p align="center"><img src="brand/camber-banner-animated.svg" alt="Camber, work in progress. Polished, native-feeling Flutter components with fluid animations." width="800"></p>

<p align="center">
  <a href="https://aymendn.github.io/camber/">Website</a> ·
  <a href="https://aymendn.github.io/camber/docs/">Docs</a> ·
  <a href="https://aymendn.github.io/camber/playground/">Playground</a>
</p>

> [!WARNING]
> **Work in progress.** Camber is in early development, so expect breaking changes.

A premium Flutter UI kit with polished, native-feeling components and fluid animations. Built from scratch, without Material or Cupertino.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="brand/showcase-dark.png">
    <img src="brand/showcase-light.png" alt="A payment card, notification switches, a team list, a code field and a calendar, all built with Camber" width="800">
  </picture>
</p>

## Why Camber

- **Feels native.** Sheets follow your finger, pages swipe back on iOS and follow the back gesture on Android, and motion runs on springs.
- **One theme, any scope.** Change the whole app, one part of the screen, one kind of component or a single one.
- **For every screen size.** A select opens in a sheet on phones and in a menu on larger screens. A navigation bar becomes a rail.
- **For everyone.** Works with screen readers, the keyboard, large text, right-to-left languages and reduced motion.

## Quick look

```dart
CTheme.override(
  (theme) => theme.withAccent(pink),
  child: CButton(
    onPressed: () => showCToast(
      context: context,
      toast: const CToast(color: .success, title: Text('Saved')),
    ),
    child: const Text('Save'),
  ),
);
```

Follow the [installation guide](https://aymendn.github.io/camber/docs/installation/) to add it to an app, or start with [your first screen](https://aymendn.github.io/camber/docs/first-screen/).

## Components

| | |
|---|---|
| **Actions** | [Button](https://aymendn.github.io/camber/docs/button/) |
| **Forms** | [Text field](https://aymendn.github.io/camber/docs/text-field/), [Code field](https://aymendn.github.io/camber/docs/code-field/), [Select](https://aymendn.github.io/camber/docs/select/), [Switch](https://aymendn.github.io/camber/docs/switch/), [Checkbox](https://aymendn.github.io/camber/docs/checkbox/), [Radio](https://aymendn.github.io/camber/docs/radio/), [Slider](https://aymendn.github.io/camber/docs/slider/), [Number field](https://aymendn.github.io/camber/docs/number-field/) |
| **Dates** | [Calendar](https://aymendn.github.io/camber/docs/calendar/), [Date field](https://aymendn.github.io/camber/docs/date-field/) |
| **App structure** | [Scaffold](https://aymendn.github.io/camber/docs/scaffold/), [App bar](https://aymendn.github.io/camber/docs/app-bar/), [Navigation bar](https://aymendn.github.io/camber/docs/navigation-bar/) |
| **Gestures** | [Pull to refresh](https://aymendn.github.io/camber/docs/pull-to-refresh/), [Swipe actions](https://aymendn.github.io/camber/docs/swipe-actions/) |
| **Overlays** | [Dialog](https://aymendn.github.io/camber/docs/dialog/), [Bottom sheet](https://aymendn.github.io/camber/docs/bottom-sheet/), [Menu](https://aymendn.github.io/camber/docs/menu/), [Popover](https://aymendn.github.io/camber/docs/popover/), [Tooltip](https://aymendn.github.io/camber/docs/tooltip/) |
| **Navigation** | [Tabs](https://aymendn.github.io/camber/docs/tabs/), [Page transitions](https://aymendn.github.io/camber/docs/page-transitions/) |
| **Display** | [Accordion](https://aymendn.github.io/camber/docs/accordion/), [Avatar](https://aymendn.github.io/camber/docs/avatar/), [Card](https://aymendn.github.io/camber/docs/card/), [Chip](https://aymendn.github.io/camber/docs/chip/), [Separator](https://aymendn.github.io/camber/docs/separator/), [Badge](https://aymendn.github.io/camber/docs/badge/), [List](https://aymendn.github.io/camber/docs/list/) |
| **Feedback** | [Toast](https://aymendn.github.io/camber/docs/toast/), [Alert](https://aymendn.github.io/camber/docs/alert/), [Skeleton](https://aymendn.github.io/camber/docs/skeleton/), [Spinner](https://aymendn.github.io/camber/docs/spinner/), [Progress](https://aymendn.github.io/camber/docs/progress/) |

## What's in this repo

| Path | What it is |
|---|---|
| [`packages/camber`](packages/camber) | The Flutter package |
| [`apps/gallery`](apps/gallery) | Demo app for trying components, also published as the [playground](https://aymendn.github.io/camber/playground/) |
| [`apps/site`](apps/site) | Landing page and docs, built with Jaspr |
| [`brand`](brand) | Logos, icons, banner and screenshots |

## Working on it

The repo is a [pub workspace](https://dart.dev/tools/pub/workspaces), so one command sets up everything:

```sh
flutter pub get
```

```sh
dart analyze                                  # check all projects
(cd packages/camber && flutter test)          # test the package
(cd apps/gallery && flutter run)              # run the demo app
(cd apps/site && jaspr serve)                 # preview the site
```

## Deploying the site

Pushing to `main` deploys the landing page and docs to <https://aymendn.github.io/camber/> and the gallery to <https://aymendn.github.io/camber/playground/>.

## License

[MIT](LICENSE)
