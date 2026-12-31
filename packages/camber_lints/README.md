# camber_lints

Lint rules with quick fixes for apps built with [Camber](../camber).

```yaml
# analysis_options.yaml
plugins:
  camber_lints:
    git:
      url: https://github.com/aymendn/camber
      path: packages/camber_lints
```

Restart the analysis server afterwards.

| Rule | Finds | Fix |
|---|---|---|
| `camber_raw_color` | `color: Colors.red` | `color: .red` |
| `camber_fixed_side` | `EdgeInsets.only(left: 8)`, `Alignment.topRight` | `EdgeInsetsDirectional.only(start: 8)`, `AlignmentDirectional.topEnd` |
| `camber_material_import` | `import 'package:flutter/material.dart'` next to Camber, without `show` | `import 'package:flutter/widgets.dart'` |
| `camber_color_twice` | `color` together with a `background` in `style` | Removes `color` |

They are all on. Turn one off with `diagnostics: {camber_fixed_side: false}` under `camber_lints`.
