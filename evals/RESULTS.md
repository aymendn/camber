# Camber Agent Eval Results

Evaluated against `packages/camber/skills/camber-ui/` in **blind single-shot mode**: each worker could read only `evals/tasks.json`, `SKILL.md`, and `references/*.md` (no `packages/camber/lib/`, no `apps/`, no `evals/tests/`, and no analyzer/test runs prior to submission).

Scored with `dart run evals/tool/score.dart <dir>`.

## Baseline run (2026-12-31)

| Task | Gemini Neon (`inherit`) | Gemini Flash (`flash`) |
|---|---|---|
| `01_sign_in_form` | PASS | PASS |
| `02_brand_theme` | PASS | PASS |
| `03_async_confirm_delete` | PASS | FAIL (trigger button spun behind dialog — omitted `loading: false`) |
| `04_settings_controls` | PASS | PASS |
| `05_paginated_list` | PASS | PASS |
| `06_async_orders_view` | PASS | PASS |
| `07_onboarding_flow` | PASS | PASS |
| `08_filterable_chip_group` | PASS | PASS |
| `09_floating_nav_shell` | PASS | PASS |
| `10_otp_verification` | PASS | PASS |
| `11_sortable_orders_table` | PASS | PASS |
| `12_custom_pressable_tile` | PASS | PASS |
| **No-Material** | **12 / 12 (100.0%)** | **12 / 12 (100.0%)** |
| **Static analysis** | **12 / 12 (100.0%)** | **12 / 12 (100.0%)** |
| **Behavioral tests** | **12 / 12 (100.0%)** | **11 / 12 (91.7%)** |
| **Overall first-try pass** | **12 / 12 (100.0%)** | **11 / 12 (91.7%)** |

**Combined first-try pass rate across both models:** **23 / 24 (95.8%)** — meeting the `>= 95%` target in [design/api-v2.md](../design/api-v2.md).

## Action taken from eval findings

- **`03_async_confirm_delete` (`flash`):** The submission passed no-Material and `dart analyze`, but omitted `loading: false` on the `CButton` whose async `onPressed` awaited `CDialog.confirm(...)`, leaving a spinner running behind the modal.
- **Fix:** Added an explicit reminder in `packages/camber/skills/camber-ui/SKILL.md` (rule 10) and `apps/site/content/docs/dialog.md` to pass `loading: false` when an async `CButton` opens a dialog or sheet.
