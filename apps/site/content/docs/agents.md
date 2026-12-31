---
title: Coding agents
group: Guides
order: 4
description: "Teach your coding agent to use Camber well."
---

## Give it the skill

The package comes with a [skill](https://github.com/aymendn/camber/tree/main/packages/camber/skills/camber-ui) for coding agents: the rules of the API, whole screens, and these docs for every component. Run this in your project to install it for Claude Code, Codex, Cursor and others:

```sh
dart run skills@ get camber
```

It always matches the version of Camber you use.

## Give it the docs

[llms.txt](llms.txt) lists every page of these docs as plain Markdown. Each page has a button to copy it.

## Let it check itself

Add `camber_lints` to the `analysis_options.yaml` of your project:

```yaml
plugins:
  camber_lints:
    git:
      url: https://github.com/aymendn/camber
      path: packages/camber_lints
```

`flutter analyze` then finds these mistakes too, and your editor fixes them:

| Rule | Finds |
|---|---|
| `camber_raw_color` | A Flutter color where a `CColor` belongs. |
| `camber_fixed_side` | Left and right, which do not follow the reading direction. |
| `camber_material_import` | A whole Material or Cupertino import next to Camber. |
| `camber_color_twice` | A `color` that has no effect because `style` sets the background. |

Ask your agent to run `flutter analyze` after every change. The names in Camber follow a few rules, so wrong guesses fail right away:

- The first text is a plain string: `CButton('Save')`.
- `color` is the meaning, `variant` the weight and `style` the details.
- Everything people choose from is a `COption('Label', value: …)`.
- Overlays open with `show` and take the context first: `CToast.show(context, 'Saved')`.
