---
title: Icon badge
group: Display
order: 13
description: "Frame an icon in a tinted squircle for list rows, dialogs, sheets and cards."
example: icon-badge
demo: 0
---

## Usage

```dart
CIconBadge(const Icon(checkIcon), color: .success)
CIconBadge(const Icon(trashIcon), color: .danger, size: .lg)
```

`CIconBadge` uses the same `variant`, `color` and `size` options as [CChip](docs/chip/) and [CButton](docs/button/). It is decorative to screen readers unless you set `semanticLabel`.

## API

<Api name="CIconBadge"/>

<Api name="CIconBadgeStyle"/>
