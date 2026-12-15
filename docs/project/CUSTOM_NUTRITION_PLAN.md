# Custom nutrition plans: approved scope (2026-12-15)

Phase 1 foundation: private meal library, name-only/ingredient/manual entry,
authenticated CRUD and schema tests. Ingredient mode stores recipes only at
this point; nutrition calculation, consumption and UI are not implemented yet.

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

Implementation status: phase 1 foundation only; no release or merge to main.
