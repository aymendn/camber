# Camber Agent Evaluations

Twelve realistic UI tasks to measure how reliably coding agents write Camber code on the **first try** using only `packages/camber/skills/camber-ui/` (no reading `packages/camber/lib/`).

Target from [design/api-v2.md](../design/api-v2.md): **>= 95% first-try pass rate** across static analysis, no-Material checks, and behavioral widget tests.

## Tasks

See [tasks.json](tasks.json) for exact prompts and required widget signatures:

1. `01_sign_in_form` — Validated email/password `CForm` with `CButton.submit` and soft error `CAlert`.
2. `02_brand_theme` — Const `CThemeData` brand design system with dark overrides and component styles.
3. `03_async_confirm_delete` — Async `CDialog.confirm(onConfirm:)` locking dismissal + soft `CToast.show`.
4. `04_settings_controls` — `CScaffold` with `CTabs<CThemeMode>`, `CSwitch`, `CSelect`, and `CSlider`.
5. `05_paginated_list` — `CScaffold.list` with search `header`, guarded `onLoadMore`, `listFooter`, and `empty`.
6. `06_async_orders_view` — `CAsyncView` with `CSkeleton` loading, error + retry, empty, and loaded `CList`.
7. `07_onboarding_flow` — `CStepFlow` + `CStepper.dots` multi-step flow with navigation buttons.
8. `08_filterable_chip_group` — Scrollable multi-select `CChipGroup.multiple` with `max` and `CForm` validation.
9. `09_floating_nav_shell` — `CScaffold.custom` with `CNavigationBar(variant: .floating)` and badges.
10. `10_otp_verification` — `CScaffold`, `CIconBadge`, `COtpField`, and verification callback.
11. `11_sortable_orders_table` — Sortable `CTable` with `CColumn`, status `CChip`, and row press callback.
12. `12_custom_pressable_tile` — Custom themed `CStyle` + `CPressable(feedback: .ripple)` + `CSurface` widget.

## Running the scorer

Place one Dart file per task (`<id>.dart`) in a submissions directory, then run from the repository root:

```sh
dart run evals/tool/score.dart <submissions-dir>
```

For each task, the scorer checks:
1. **No Material/Cupertino** — fails if the file imports `package:flutter/material.dart` or `package:flutter/cupertino.dart`.
2. **Static analysis** — runs `dart analyze` against the repo's `analysis_options.yaml` with zero errors or warnings.
3. **Widget tests** — runs the behavioral test in `evals/tests/<id>_test.dart.tmpl` with `flutter test --no-pub`.

Pass `--min-pass 11` (or `12`) to fail CI when the pass count drops below threshold.

## Results

See [RESULTS.md](RESULTS.md) for recorded benchmark runs.
