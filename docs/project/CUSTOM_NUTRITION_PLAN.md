# Custom nutrition plans: approved scope (2026-12-15)

Phase 1 foundation: private meal library, name-only/ingredient/manual entry,
authenticated CRUD and schema tests. Phase 2 adds per-serving preview, one-time/saved meal consumption with immutable
snapshots, idempotent retry and portion corrections in consumption_logs. Custom
logs are returned as CUSTOM in the existing history and sync feed. Offline
creation and the user-facing meal editor are not yet implemented.

Approved remaining scope:
- Optional saving, immediate consumption, planned addition or replacement.
- One active SYSTEM/USER/NUTRITIONIST plan per local day; explicit activation
  date, preserve past plans and consumption, protect from automatic regeneration.
- Daily/weekly/custom duration and repeat; copy/edit days, slots and custom times.
- Quick eat, portion corrections and undo; reuse consumption_logs, client UUID
  deduplication and nutrient snapshots. Unknown is not zero.
- Separate clinician target, health/allergy warnings, no blocking factual logging.
- Clinician alternatives only on request with non-endorsement notice.
- Manual and reviewed text/image/PDF import, no automatic activation.
- Existing Today/Plan/Smart Add screens, Arabic and English, offline sync.
- Assistant read-only explanation of the active plan; no automatic changes.
- No changes to planner, recommendation or target calculation algorithms.
- Test migrations, ownership, cross-account isolation, historical snapshots,
  concurrency, sync, adherence, and regression before release.

Implementation status: phase 1 and standalone custom meal logging backend;
no release or merge to main. OpenAPI regeneration and full CI verification
are still required.

## Daily plan selection (0014)
Private templates can be activated over a bounded period (1–92 days), with explicit
repetition, warnings, daily copies, custom meal additions/replacements, and return
to system plans. Active custom dates suppress system-plan views and generation.
Planned custom intake links to immutable item snapshots; existing adherence counts
these items while app targets remain unchanged. Template edits do not rewrite history.
The health checks are partial warnings, not validation by a clinician.

## Integration pass (2026-12-16)
The mobile Today, Plan and Smart Add entries now expose private meals and
custom-day workflows; user-entered nutrition remains separate from system
targets, and missing nutrient values remain unknown. Day and meal logging
reuse the existing durable outbox; saved library/template changes, activation,
and correction require network access. Text import is editable before save;
Android image/PDF transcription requires configured vision provider consent
and does not calculate nutrition or activate the plan. Rich saved templates
cannot be edited through the text-only editor without losing data and are
therefore not loaded into that editor. The planner and target algorithms
remain unchanged. See CUSTOM_NUTRITION_VERIFICATION_AR.md for verification
and remaining device/database checks.

## Structured editor update (after ab6c874)
The previous text-editor restriction is superseded. Saved templates with
portions, ingredients and manual nutrients open directly in the editor.
Text, photo and PDF imports are reviewed separately and append days to an
existing schedule. Missing meal types must be selected before review.
[Arabic editor](../../mobile/docs/screenshots/custom_plan/newplan.png) ·
[Meal entry](../../mobile/docs/screenshots/custom_plan/newmeal.png) ·
[Populated day](../../mobile/docs/screenshots/custom_plan/mealadded.png) ·
[Review](../../mobile/docs/screenshots/custom_plan/newreview.png).
