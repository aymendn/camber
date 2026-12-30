<p align="center"><img src="brand/camber-banner.png" alt="Camber" width="800"></p>

> [!WARNING]
> **Work in progress.** Camber is in early development, so expect breaking changes.

A premium Flutter UI kit with polished, native-feeling components and fluid animations. Built from scratch, without Material or Cupertino.

## What's here

| Path | What it is |
|---|---|
| [`packages/camber`](packages/camber) | The Flutter package |
| [`apps/gallery`](apps/gallery) | Demo app for trying components, also published as the [playground](https://aymendn.github.io/camber/playground/) |
| [`apps/site`](apps/site) | Landing page, built with Jaspr |
| [`brand`](brand) | Logos, icons and banner |

## Getting started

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

Pushing to `main` deploys `apps/site` to <https://aymendn.github.io/camber/> and the gallery to <https://aymendn.github.io/camber/playground/>.

## License

[MIT](LICENSE)
