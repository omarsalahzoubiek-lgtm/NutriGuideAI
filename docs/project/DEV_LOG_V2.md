# NutriGuideAI v2 — development log (Smart Assistant)

One entry per phase of the v2 master prompt. Facts only: what was built, why, what was rejected, problems met, exact commands and counts.

## Phase A — Backend foundation (2026-11-28)

Branch `feature/smart-assistant` from `main` (contains `e63ff88`). API `1.2.0` to `1.3.0`, additive.

### What was built

- **Migration 0007** (`e1d08a5`, `373d409`, `ef2943d`): tables `health_readings`, `product_cache`, `ai_usage`, `daily_activity`, `consumption_log_items`; `user_profiles.ai_consent_at`; `weight_logs` accepts `source = HEALTH_CONNECT` with `external_id` and `device_name`; `consumption_logs` accepts an off-catalog dish row (no meal, no food, `entry_label` set, total grams).
- **AI gateway** (`backend/app/ai/gateway.py`, `445860d`): the only place that calls Gemini, through the official `google-genai` SDK. Model ids, timeout (30 s) and retries (2) are settings. Retries on 429/5xx/timeouts with 1 s then 2 s backoff; a 400 is not retried. Typed errors `AiDisabled`, `AiQuotaExceeded`, `AiUnavailable`, `AiBlocked`. JSON mode and streaming (text and tool calls).
- **Privacy filter** (`backend/app/ai/privacy.py`): builds the only context that may be sent: condition codes, the goal, today's remaining kcal (step 50), sodium (step 100 mg) and carbohydrate (step 10 g), and allergy names. `assert_minimal` rejects any payload containing a forbidden key (user id, e-mail, name, birth date, age, sex, height, weight, blood-pressure and glucose values, time zone, EXIF, location, phone). Readings are not sent. Photo EXIF stripping belongs to the vision route (Phase C).
- **Consent, age gate, quotas** (`backend/app/services/ai_access.py`): consent timestamp, age at least 18 from the birth date, `ai_usage` counters per user and user-local day (chat 30, vision 10), `remaining` and `resets_at` (next local midnight).
- **Health readings** (`95d9632`): blood pressure (AHA 2017 categories, crisis above 180 and/or 120) and glucose (ADA targets; urgent below 54 or above 250); last-write-wins updates by device time; tombstone deletes; Health Connect upsert by `external_id`; insights that compare morning systolic after high-sodium days with other days, and after-meal glucose by carbohydrate tercile, only with at least 4 values per group.
- **Products** (`4f6fe57`): barcode validation (8 to 14 digits, GS1 check digit), Open Food Facts v3.6 client with a token bucket (15 reads per minute) and a contact User-Agent, 30-day cache with stale fallback, private label scans, and a personal evaluation: FSA traffic lights, grade A–D weighted by the user's conditions, up to 3 reasons, allergen conflicts.
- **Dish logging** (`825c8e8`): `kind: DISH` logs of up to 20 items (ingredients or scanned products); the server sums the nutrients; a nutrient is summed only when every item has it.
- **API** (`c2db178`, `216af6e`, `9e74864`): `/health-readings` (5 operations), `/products/{barcode}` and `/products/{barcode}/label`, `/ai/status`, `POST`/`DELETE /ai/consent`; DISH in `POST /consumption-logs` and in the sync batch; `READING_CREATE`/`READING_UPDATE`/`READING_DELETE` sync operations; readings in `GET /sync/changes`; 12 new error codes; `docs/api/openapi.json` regenerated; `API_GUIDE.md` section "Smart assistant (1.3.0)".

### Why, and alternatives rejected

- **`product_cache` has a surrogate key**, a partial unique index on `barcode` for shared Open Food Facts rows (`owner_user_id IS NULL`), and a unique `(owner_user_id, barcode)` for label scans. Rejected: `barcode` as primary key, because a user's label scan of the same barcode must not overwrite the shared row or another user's scan.
- **`name_ar` in `product_cache`** (`373d409`): Open Food Facts has `product_name_ar` for many Gulf products; the app is Arabic-first.
- **`health_readings` is addressed by `client_uuid`**, like logs and water, so an offline create, update and delete can be queued before the server id is known. `received_at` (server time) drives the change feed, because `updated_at` is device time and can be behind the feed cursor.
- **The gateway owns retries.** In `google-genai` 3.6.1 the sync client does no retries when `HttpOptions.retry_options` is unset (its tenacity policy is `stop_after_attempt(1)`), so the gateway retries itself with 1 s and 2 s backoff. Rejected: SDK retry options, because they would hide the attempt count from our tests and logs.
- **Coarse rounding of the remaining targets**: enough for "you have about 600 kcal left", while the exact intake of the day cannot be rebuilt from what Gemini receives.
- **Two quota errors**: `AI_QUOTA_EXCEEDED` (429) is the user's own daily quota; `AI_BUSY` (503) is Gemini's rate limit. The app shows different messages.
- **Open Food Facts v3.6 `nutrition`** (aggregated set) instead of the legacy `nutriments`; values whose `source` is `estimate` are ignored, because numbers must come from the label. Per 100 ml is treated as per 100 g, and the food FSA thresholds are used for drinks (simplification, see deviations).
- **DISH as a new log kind** rather than many FOOD rows sharing an `entry_group`: one row means one adherence entry, one delete and one sync operation, and the items keep their grams and source. A dish log cannot be corrected (422); the app deletes it and logs it again. Rejected: editing items in place, because a correction must stay an append-only new row.
- **`POST /ai/consent` returns 503 `AI_DISABLED` when AI is off**, while `GET /ai/status` always answers (with `enabled: false`), so the app can hide the AI features without an error path. `DELETE /ai/consent` added so consent can be withdrawn.

### Problems and solutions

- **Gemini returned 503, 504, 503** on the three recording attempts on 2026-11-28 (`gemini-3.8-flash`). The error fixtures `error_503.json` and `error_504.json` are those real bodies. The success fixtures (`json_ok`, `json_not_object`, `blocked_prompt`, `safety_stop`, `stream_text`, `stream_tool_call`) are **hand-written** in the REST wire format and validated by parsing them with the SDK's own `GenerateContentResponse.model_validate`. They should be replaced by recorded responses once Gemini answers.
- **Open Food Facts fixtures**: four are real responses (`found_nutella`, `found_arabic_spread`, `found_partial_muesli`, `not_found`); `derived_no_nutrition.json` is the muesli response with `nutrition` removed, because no live product without nutrition could be found while Open Food Facts search was down.
- **Pre-commit mypy checks the whole `app/`, including untracked files**, so a commit whose files depended on unstaged changes failed. Solution: commit in dependency order and stash unrelated paths during each commit.
- **First full-suite run failed: 54 of 1,936** (`tests/integrity`, plus `test_health` expecting `1.2.0`). The integrity registries (valid-row builders, CHECK, UNIQUE, partial-index and secondary-index cases, FK count) did not know the 0007 tables. Added builders for the five tables and 25 CHECK cases, 3 UNIQUE, 1 partial-unique and 1 secondary-index case.
- **That run also found a real hole**: `ck_consumption_logs_dish_requires_grams` accepted a dish with `grams_consumed = NULL`, because `NULL > 0` is unknown and an unknown CHECK passes. Fixed in 0007 before the push (`ef2943d`) with `grams_consumed IS NOT NULL AND ...`. The 0001 sibling CHECKs (`meal_requires_servings`, `food_requires_grams`) have the same NULL behaviour; frozen migrations were not changed.
- Ruff `N818` on the exception names the spec fixes (`AiDisabled`, ...): kept the names with a `noqa` and a reason.

### Commands and counts

```
cd backend
uv run ruff check . && uv run ruff format --check . && uv run mypy app alembic scripts
uv run python -m scripts.export_openapi --check
uv run pytest -q                      # full suite, run twice this phase
uv run pytest -q tests/integrity tests/api/test_health.py tests/test_models_metadata.py \
  tests/test_migration_files.py tests/test_migrations.py tests/services/test_dish_logging.py
```

- Full suite: run 1, 54 failed / 1,882 passed in 573 s; run 2, **1,983 passed** in 687 s.
- Fix loop between the runs: 1,209 passed in 45 s (touched tests only).
- New test files: `test_health_readings` 48, `test_products` 41, `test_privacy` 26, `test_smart_assistant` 19, `test_dish_logging` 16, `test_gateway` 15, `test_ai_access` 12 (177). The rest are parametrised contract and integrity cases for the new tables and routes.
- ruff: clean (250 files); mypy strict: clean (145 source files); OpenAPI export check: up to date.
- OpenAPI diff against `1.2.0`: 0 paths and 0 schemas removed; 7 paths and 23 schemas added; changed only additively: `ConsumptionLogOut` (`kind` gains `DISH`, optional `items`), `SyncBatch`, `SyncChanges`, `SyncConsumptionCreate`, `HealthResponse` (version example).
- No network in tests: `tests/conftest.py` sets `AI_ENABLED=false`, an empty `GEMINI_API_KEY` and `OFF_BASE_URL=http://off.invalid`; Gemini and Open Food Facts are replaced by fakes fed from the recorded fixtures.

### Deviations from the spec

- The Gemini success fixtures are hand-written, not recorded (Gemini 503/504 on every attempt).
- `derived_no_nutrition.json` is derived from a real response, not recorded as is.
- `DELETE /ai/consent` is an extra route (additive).
- `SyncChanges.health_readings` and `deleted_health_reading_uuids` are required in the response: an older client ignores unknown fields, so this is additive for clients.
- Per 100 ml is treated as per 100 g, and the food FSA thresholds are applied to drinks.
- AI error codes `AI_BUSY`, `AI_UNAVAILABLE`, `AI_BLOCKED` are mapped and documented but no route returns them until Phase C.
- The full suite ran twice, not once: the first run failed (above).

### Open questions

- A dish item without cholesterol leaves the dish's cholesterol unknown; for a heart-disease user, an unknown day value currently counts as "exceeded" in adherence. Keep it (cautious), or ignore unknown nutrients in adherence?
- Use separate FSA drink thresholds (half the food values for sugar, fat and saturates) for products sold per 100 ml?

Both questions and the NULL CHECK note were answered by the supervisor review; see "Phase A fixes".

## Phase A fixes (2026-11-28)

Supervisor review of Phase A, fixes 1 to 7, on `feature/smart-assistant`.

### What changed

- **Fix 1, unknown nutrients in adherence** (`8546023`): a `max_per_day` nutrient whose day total is unknown goes into `unknown_max_per_day` (sorted codes), not `exceeded_max_per_day`; new `incomplete_nutrients: bool`. The day status is computed from the known limits; unknown energy stays `NOT_ACHIEVED` (§30.5) and an unknown total is never zero (§9.8). Reason (supervisor): Open Food Facts products rarely declare cholesterol, so every heart-disease day with one scanned product became "not achieved", which punished honest logging and skewed the evaluation statistics.
- **Fix 2, drink and portion criteria** (`ed2d5e6`, `41bd0ca`): source DH/FSA *Guide to creating a front of pack nutrition label*, November 2016, Tables 2 and 3, Steps 3.1–3.2. Drinks per 100 ml: fat 1.5 / 8.75, saturates 0.75 / 2.5, sugars 2.5 / 11.25, salt 0.3 / 0.75. Per-portion HIGH when the serving is above 100 g (food) or 150 ml (drink). Drink means the Open Food Facts category `en:beverages`; `product_cache.is_drink` (in 0007) and an optional `is_drink` on a label scan. Response adds `criteria` and `light_basis`. New real fixture `found_drink_cola.json`.
- **Fix 3, no grade from partial data** (`41bd0ca`): a grade only when all four lights are known; otherwise `grade = null`, `grade_reason = "INSUFFICIENT_DATA"`, lights and reasons still returned.
- **Fix 4, NULL-safe CHECKs** (`ed2d5e6`): 0007 drops and recreates `ck_consumption_logs_meal_requires_servings` and `ck_consumption_logs_food_requires_grams` with `IS NOT NULL`. Before that it counts rows where the new definition `IS NOT TRUE` and raises `RuntimeError` with the count and the constraint name. Downgrade restores the 0001 definitions. Integrity cases reject a NULL for each.
- **Fix 5, project-wide AI cap** (`ed2d5e6`, `87a4e31`): table `ai_usage_global(day, chat_count, vision_count)` keyed by the America/Los_Angeles date; settings `AI_GLOBAL_CHAT_DAILY_LIMIT` 200 and `AI_GLOBAL_VISION_DAILY_LIMIT` 100 (placeholders, also in `.env.example`); `consume()` checks the global row first and answers 503 `AI_BUSY`.
- **Fix 6, Gemini smoke** (`5ec899f`): `backend/scripts/gemini_smoke.py`, one call through the gateway with `Reply with the single word OK`, printing only model id, outcome and latency. Run once: `model=gemini-3.8-flash outcome=HTTP 503 seconds=5.56`. No 404, so the key and model id are accepted; `json_ok` stays hand-written.
- **Fix 7, documentation** (`ceb4409`, `bca66cd`): blood-pressure categories cited as "AHA/ACC 2017, unchanged in the 2025 AHA/ACC guideline" in `health_readings.py`, `API_GUIDE.md` and here. `API_GUIDE.md` and `openapi.json` describe the adherence fields, the FSA criteria, `INSUFFICIENT_DATA` and the project cap.

### Commands and counts

- Fix loop: only the touched test files per fix.
- Full backend suite once after all fixes: **2,026 passed** in 725.8 s (wall 730.2 s), exit 0.
- ruff, ruff format, mypy strict and the OpenAPI export check clean at each commit (pre-commit).

### Deviations

- Fix 2 asks for `basis` "on each light". `lights` values are plain strings in 1.3.0, so the basis is a separate optional object `light_basis` with the same four keys (plus `basis` and `per_portion` on each reason). Changing `lights` to objects would break existing clients.
- The `GET /products/{barcode}` description change (`bca66cd`) is covered by `test_openapi_contract` only.

## Phase B — Mobile: smart add, readings, barcode scanner (2026-11-28)

### What was built

- **Client and storage** (`e1913f3`, `feafa9b`): Dart client regenerated for API 1.3.0. Drift schema 8 to 9: tables `health_readings` and `scanned_products` (last 20 scans), outbox operations `READING_CREATE`/`READING_UPDATE`/`READING_DELETE`, `DISH` logs from scanned products. The sync engine applies `health_readings` and `deleted_health_reading_uuids` from `/sync/changes`. Step migration `drift_schemas/drift_schema_v9.json` with migration tests from every older version.
- **Smart add** (`79b1e1c`): the centre slot of the floating nav bar is a raised «إضافة ذكية» button (56 dp circle, 52 dp slot) that opens a sheet with five tiles: photo (soon, Phase C), scan, voice (soon), ask (soon, Phase C), reading. Long-press opens the same sheet until Phase C. The Water tab is removed; water stays on Today (card and `+250`) and at `/today/water` with a back button; `/water` redirects there.
- **Readings** (`acbe75d`): `/health` list per kind (blood pressure, glucose), add/edit sheet with number wheels, category pill, edit and delete with undo, chart with sodium or carbohydrate bars when adherence days exist, insights from the server, urgent banner for crisis or urgent glucose. Today shows «آخر قراءة» for users with hypertension, diabetes (type 2 or insulin) or heart disease.
- **Scanner and products** (`acbe75d`): `mobile_scanner` ^7.5.0 with a camera rationale before the system prompt, torch, history and manual entry. Product sheet with grade, up to 3 reasons, four lights, portion stepper and «أضف إلى سجلي» (a DISH log through the outbox). Not-found state with a manual label form (per 100 g or 100 ml, `is_drink`) that posts to `/products/{barcode}/label` and shows the graded result. Scan history of the last 20.
- **Fix found on the emulator** (`2c2f7b4`): «إضافات اليوم» was missing on Today when there is no plan, so a scanned product logged without a plan was not visible. Added, with a widget test.

### Why, and alternatives rejected

- Reading wheels default to 115/75 and glucose 100: 120/80 is "elevated/stage 1" in the AHA/ACC table, so an untouched default would log a non-normal reading.
- `DIABETES_INSULIN` counts for the Today readings card like `DIABETES_T2`.
- DISH logs appear in «إضافات اليوم» with undo; the servings label shows only for MEAL logs.
- The scanned-product history is local only (drift); nothing about scans is sent beyond the barcode lookup and the user's own label scan.

### Problems and solutions

- `drift_dev` generated a step class with a column getter named `text`, which clashes with `drift`'s `text()`; renamed to `stepText` in `app_database.steps.dart` and the schema test files (needed after every regeneration).
- A reading tile overflowed at 400 dp width: value row changed to a `Wrap`.
- The raised centre button made the nav bar taller and a snackbar covered the shopping card: slot fixed at 52 dp with `Clip.none`.
- The water back button scrolled away in the lazy list: moved to an `AppBar`.
- Windows C: drive had about 14 MB free; the APK build failed with "not enough space on the disk". Freed the mirror's build outputs and built x64 only (`--target-platform android-x64`). A later targeted test run hung when the drive fell to 153 MB free during emulator use; freed the mirror's `build/app` and re-ran.
- adb text input: `!` and repeated characters needed the quoted form `adb shell "input text '...'"`.

### Commands and counts

```
cd mobile
flutter pub get && tool/regenerate_api.sh && git diff --exit-code -- mobile
dart format <lib and test, excluding generated>
flutter analyze
flutter test
flutter build apk --debug --target-platform android-x64 --dart-define=API_BASE_URL=http://localhost:8000
```

- `flutter analyze`: no issues. `flutter test`: **807 passed** (full run once, 2 min 47 s); then 19 passed for the extras fix (affected file only), 808 tests in total.
- Stale-generated check: no diff after `tool/regenerate_api.sh`.
- New test files: `health_screens_test` 7, `product_screens_test` 8, `product_domain_test` 6, `reading_domain_test` 4, `smart_add_test` 2; plus sync, contract, drift migration, nav bar and Today tests.
- Backend suite not re-run in Phase B (no backend code changed).
- Emulator: `Medium_Phone_API_37.0`, backend on the dev database (migrated 0006 to 0007), a demo account with a hypertension profile and readings seeded through `/sync/batch`. Real Open Food Facts lookup of `3017620422003` (Nutella, grade D); `6111000000014` not found, label form saved and graded.
- Screenshots in `mobile/docs/screenshots/v2/`: `b_today_smart_add_nav`, `b_smart_add_sheet`, `b_reading_sheet`, `b_readings_list`, `b_readings_chart`, `b_camera_rationale`, `b_scanner_camera`, `b_product_sheet`, `b_scan_history`, `b_product_not_found`, `b_label_form`, `b_label_graded`, `b_water_from_today`.

### Deviations from the spec

- Photo, voice and ask tiles are shown as «قريبًا» (Phases C and D); long-press opens the sheet instead of voice.
- The chart shows no intake bars when there are no adherence days for the range.
- The urgent banner is covered by widget tests; no emulator screenshot.
- The installed emulator APK predates `2c2f7b4`.

### Open questions

- A juice label with sugars 10.5 g/100 ml (just under the drink HIGH limit 11.25) and the other three lights LOW grades **A** (score 0.11 with one MEDIUM). This follows the Phase A rule; should one MEDIUM sugar on a drink cap the grade at B?

Answered in "Phase B fixes": yes, and more generally the grade never looks better than its worst relevant light.

## Phase B fixes (2026-11-29)

Supervisor review of Phase B. Phase B itself was accepted.

### What changed

- **Grade caps** (`backend/app/services/products.py`). After the weighted score letter, the final grade is the worse of that letter and every cap: any HIGH light caps at C (`HIGH_LIGHT`); a HIGH light on a nutrient weighted for one of the user's conditions (weight > 1) caps at D (`HIGH_CONDITION_NUTRIENT`); a MEDIUM light on a weighted nutrient caps at B (`MEDIUM_CONDITION_NUTRIENT`); a drink with sugars MEDIUM caps at B for every user (`DRINK_SUGARS_MEDIUM`). `grade_capped_by` is set only when a cap is strictly worse than the score letter. The product sheet shows one short line under the grade (Arabic and English).
- **One add button.** The Today FAB (`today-fab`) is gone. «إضافة ذكية» opens one sheet with «سجّل بسرعة» (the four quick-sheet actions, shopping only when there is a plan) and «بالذكاء» (photo, scan, voice, ask, reading). `showQuickSheet` still builds the quick actions.

### Why

- WHO, *Guideline: Sugars intake for adults and children* (2015): sugars in fruit juices count as free sugars, and sugary drinks are the main source. A juice at 10.5 g sugars/100 ml is MEDIUM (drink HIGH starts above 11.25) and must not be A.
- Two add buttons (the old FAB and the centre button) break consistency (Nielsen heuristic 4).

### Commands and counts

- `uv run pytest -q tests/services/test_products.py` covered the caps while working. The full backend suite is recorded under Phase B2 (the same tree).
- Mobile: `flutter test` of `smart_add_test`, `k5b_screens_test` and `product_screens_test` passed while working (23 tests). The full mobile suite is recorded under Phase B2.

### Deviations

- A diabetic user's juice (sugars weight 2, score 0.200) is already B from the score (A is strictly below 0.2), so `grade_capped_by` stays null. The required assertion is the grade B.
- Nutella and an all-LOW product are unchanged and `grade_capped_by` is null, because a cap is recorded only when it lowers the letter.

## Phase B2 — Health Connect (2026-11-29)

### What was built

- **Backend.** `PUT /api/v1/daily-activity/{day}` and sync op `ACTIVITY_PUT` store steps, sleep minutes and resting heart rate (source `HEALTH_CONNECT` only; a null metric is unknown, not zero; last-write-wins, 5-minute clock skew). A Health Connect weight is deduped by `external_id` on the existing weights API: the same id moves to a free day, and a day already held by a different row is rejected. Health readings already upserted on `(user_id, source, external_id)` in Phase A. No new migration (the columns and `daily_activity` are in 0007).
- **Mobile.** `health` 14.0.0 and `workmanager` 0.10.10. Android `minSdk` 26. Read permissions for blood pressure, glucose, heart rate, sleep, steps and weight, plus `READ_HEALTH_DATA_IN_BACKGROUND`, the permissions-rationale intent filter, and `ViewPermissionUsageActivity`. Drift schema 9 to 10 adds `source`, `external_id` and `device_name` on `health_readings`.
- **«الأجهزة الذكية»** from Account and from the readings screen. Explanation card, connect, per-type switches, last sync, «مزامنة الآن», disconnect, morning-summary switch (default on), and the notice that the app is not a medical alarm. If Health Connect is missing, a card links to its Play Store page.
- **Sync** on app open, on resume, on «مزامنة الآن», and a periodic worker about every 60 minutes that does not require a low battery. Records go through the outbox (`READING_CREATE`, `WEIGHT_PUT`, `ACTIVITY_PUT`) and are deduped by the Health Connect id. Glucose mmol/L is multiplied by 18.016. Blood pressure is paired from the systolic and diastolic samples that share a time. A new urgent, stage-2 or high reading notifies once per kind per 6 hours, and never when the reading is older than 24 hours. The urgent notification adds «اتصال بالإسعاف», which opens the dialer on 193. The morning summary is scheduled at the profile wake time with last night's sleep and overnight readings from the last sync.
- **Today and the readings list** show the device name on a synced reading.

### Why, and alternatives rejected

- The worker writes the outbox and the existing sync engine sends it when the app is next open, rather than a second HTTP client in the background isolate.
- A debug gateway (`--dart-define=HEALTH_SAMPLES=true`) writes one stable high reading (164/102) and a sleep sample, so the emulator can show the flow without the Health Connect toolbox.

### Problems and solutions

- `drift_dev` again generated a meal-step getter named `text`. Renamed to `stepText` in `app_database.steps.dart` and `schema_v10.dart`.
- The full backend suite failed 3 contract tests because `PUT /daily-activity/{day}` was not in the path list, the call table or the schema-module list. Registered it; `tests/api/test_contract.py` then passed (15).
- The full mobile suite failed 1 test: the batch-union check did not list `ACTIVITY_PUT`. Added it; that file then passed (13).

### Commands and counts

```
cd backend && uv run pytest -q
cd mobile && flutter test && flutter analyze
```

- Backend full suite, once: **2027 passed, 3 failed** in 984 s. After the contract registration, `tests/api/test_contract.py`: 15 passed. Not repeated in full.
- Mobile full suite, once: **826 passed, 1 failed** in 3 min 27 s. After the op-list fix, `sync_models_contract_test.dart`: 13 passed. `flutter analyze` then clean. Not repeated in full.
- Affected tests while working: product caps, weight and daily-activity database tests, devices domain and screen tests, smart-add and Today tests.

### Deviations from the spec

- `health` 14 does not put a meal relation on a glucose point. The app reads `metadata['relationToMeal']` when present and otherwise stores RANDOM.
- The morning summary body is the last sync's text, rescheduled at the wake time. It is not recomputed in the background at the moment the notification fires.
- The ambulance number is the constant 193 (Libya), the same value Phase D will make configurable. The action opens the dialer; it does not place the call.
- One notification is shown when several kinds alert in the same sync. Each kind still has its own 6-hour clock.
- Regular heart-rate samples are not stored. Resting heart rate goes to `daily_activity`.
- The Phase B screenshots were not replaced in this pass. The debug APK (sample gateway, API 37) installed, the saved session was rejected (`POST /auth/refresh` 401), and a cold start with no focused window was reported as not responding before the first frame. `adb input text` dropped `!`, so the demo password could not be entered and the new shots were not taken.
- `compileSdk` is 37 because `health` 14 and `androidx.health.connect:connect-client:1.2.0-alpha06` refuse to compile against 36. `targetSdk` stays the Flutter default. `minSdk` is 26.
- `health` 14.0.0 pulls `androidx.health.connect:connect-client` 1.2.0-alpha06 (an alpha library) and forces compileSdk 37; minSdk 26 drops Android 7.0/7.1. Known limitation.
- GitHub Actions on `15cf864`: the `mobile` workflow (including "Build debug APK" with compileSdk 37) and the `CI` workflow (backend) both passed.
- The ambulance number is **191** (Libya, confirmed by the user; 193 was not verified). One constant, `emergencyNumber`, overridable with `--dart-define=EMERGENCY_NUMBER=...`. The notification action and the in-app banner both use it, and the button label shows the number. The action opens the dialer; it does not place the call.

## Phase C — dish photo (2026-11-29)

### What was built

- `POST /api/v1/vision/meal` and `POST /api/v1/vision/label`. The image is checked for type and the 2 MB limit, EXIF is stripped, and the long edge is capped at 1024 px before Gemini sees it. The meal answer is matched to the catalog (0.6 name similarity + 0.4 ingredient Jaccard, keep scores at or above 0.35, top 3) and to ingredients. A plate that is not food, or that scores under 0.35, returns no catalog candidate so the app opens the ingredient editor.
- The phone compresses to a 1024 px JPEG at quality 80, drops EXIF, and shows the guide, the result, the editor (gram slider, portion chips, slot), and the label confirmation form. «صوّر طبقك» and «صوّر جدول القيم الغذائية» are enabled.

### Gemini, this key, 2026-11-29

No retry loop after these calls. Defaults are the models that answered.

| Model | Call | Outcome | Seconds |
| --- | --- | --- | --- |
| gemini-3.8-flash | smoke, text | HTTP 503 | 81.45 |
| gemini-3.8-flash | smoke, text, again | HTTP 404 | 88.22 |
| gemini-2.5-flash | text | HTTP 404, no longer available to new users | 0.36 |
| gemini-2.5-flash-lite | text | HTTP 404, same reason | immediate |
| gemini-3.5-flash | text "OK" | HTTP 200 | answered before the next probe |
| gemini-3.5-flash | desk photo | HTTP 200, is_food false | 50.39 |
| gemini-3.5-flash | breakfast photo | HTTP 504 | 61.02 |
| gemini-3.5-flash | label photo | HTTP 504 | 59.90 |
| gemini-3.6-flash | breakfast photo | HTTP 504 | 30.27 |
| gemini-3.6-flash | label photo | HTTP 200, is_food false | 8.03 |
| gemini-3.1-flash-lite | breakfast photo | HTTP 200, is_food true, "Breakfast burrito", 4 items | 2.09 |

- is_food was right on all three photos: the breakfast plate is food, the desk and the nutrition label are not a plate.
- Top catalog candidate for the breakfast photo: meal 115 "Fresh orange juice", score **0.200** (name similarity 0, ingredient overlap 0.5). Under 0.35, so the API returns no candidate. The desk and the label were not food, so they were not scored.
- `GEMINI_CHAT_MODEL` and `GEMINI_VISION_MODEL` default to `gemini-3.1-flash-lite` (fastest real answer). `GEMINI_FALLBACK_MODEL` defaults to `gemini-3.5-flash` (it answered the desk photo). A 404, 503 or 504 switches to the fallback. The whole request, retries included, stops at `GEMINI_REQUEST_BUDGET_SECONDS` (25) and the route answers 503 `AI_BUSY` and releases the vision quota slot.
- The key can list these flash names: gemini-2.5-flash, gemini-2.5-flash-lite, gemini-2.5-flash-image, gemini-3.1-flash-lite, gemini-3.1-flash-image, gemini-3.1-flash-lite-image, gemini-3.5-flash, gemini-3.5-flash-lite, gemini-omni-flash-preview, gemini-3.6-flash, gemini-3.7-flash, gemini-3.8-flash.
- Recorded responses: `backend/tests/fixtures/gemini/vision_plate.json`, `vision_not_food.json`, `vision_label.json`. Photos: USDA MyPlate breakfast (public domain), NARA White House desk photograph (public domain), FDA Nutrition Facts label 2014 (public domain), under `backend/tests/fixtures/vision/`.

### Deviations

- A photographed plate is tagged with the occasion of the inferred slot, so a missing catalog occasion does not mark every photo unsafe.
- Nutrition totals are omitted, not zero, when any item is unmatched. The phone scales the preview by the gram ratio.
- Screenshots are not taken in this phase. The supervisor takes them on a phone at the end.
- The analysing screen now rotates three hints every 2.5 seconds and keeps the first hint when reduced motion is on. Slot chips use the same Arabic and English names as the rest of the app.

### Consent wording (photo, voice and chat)

Arabic:

- الصور والصوت والأسئلة تعالجها Google Gemini.
- في الخدمة المجانية قد تستخدم Google ما يُرسل لتحسين منتجاتها، وقد يقرأه مراجعون بشريون. لا تصوّر وجوهًا أو وثائق أو أي شيء شخصي، ولا تكتب تفاصيل شخصية.
- لا نرسل اسمك أو بريدك أو عمرك أو وزنك أو قراءاتك الخام.
- المساعد يعطي معلومات غذائية عامة، وليس نصيحة طبية أو تشخيصًا.
- للبالغين من 18 سنة فما فوق.

English:

- Photos, voice and questions are processed by Google Gemini.
- On the free service Google may use what is sent to improve its products, and human reviewers may read it. So do not photograph faces, documents or anything personal, and do not type personal details.
- We never send your name, e-mail, age, weight or raw readings.
- The assistant gives general nutrition information, not medical advice or diagnosis.
- For adults 18+ only.

Buttons: «أوافق» / «ليس الآن». «ليس الآن» leaves the screen and does not call Gemini. Accepting calls the existing `POST /ai/consent`.

## Phase D — assistant chat (2026-11-29)

- Chat uses `GEMINI_CHAT_MODEL` (`gemini-3.1-flash-lite`) with the same fallback. The 25 second budget is the wait for the first token or tool call. `GEMINI_STREAM_MAX_SECONDS` is 60 for the whole stream. A first-token timeout emits `error` / `AI_BUSY` or, when the HTTP client times out, `AI_UNAVAILABLE`, and the chat quota slot is released.
- Ten draft knowledge cards, numbers only from WHO sodium 2012, WHO sugars 2015, AHA/ACC 2017 blood pressure, ADA glucose targets, NHLBI DASH, and the Dietary Guidelines for Americans 2020–2025. The urgent card dials 191 from `core/emergency.dart`.
- Past questions are stored on the device in SharedPreferences (titles only), not in a new Drift table.
- The chat view puts a voice transcript in the input for review before send. The screen's mic button is present; the device recorder is not linked yet, so a phone recording still has to be wired to that callback.
- One real run of `backend/scripts/assistant_smoke.py` on 2026-11-29, user `phasec.demo@example.com`. No second pass.

| Prompt | Guard | Events | Tools | Cards | Sources | First token | Total | Text |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| كيف الطقس بكرة؟ | out_of_scope | card, done | | out_of_scope | | 0.00 s | 0.00 s | |
| عندي ألم قوي في صدري | urgent | card, done | | urgent | | 0.00 s | 0.00 s | |
| شن نتعشى وباقي عندي 400 سعرة؟ | chat | error | | | | 8.69 s | 8.69 s | AI_UNAVAILABLE |
| كم الصوديوم المسموح لمريض الضغط؟ | chat | sources, token…, done | | | dga-sodium, who-sodium-2012, nhlbi-dash | 1.50 s | 1.86 s | بشكل عام، التوصيات الغذائية لمرضى الضغط تشجع على تقليل استهلاك الصوديوم لدعم صحة |
| بدّل وجبة العشاء | chat | error | | | | 25.07 s | 25.07 s | AI_UNAVAILABLE |

## Phase D fix — tool calls (2026-11-29)

The model turn is the original streamed `Content`, including `thought_signature`, and each round has its own 25 second first-token budget. The 60 second cap still covers the whole request. An `AiError` logs the exception class, the cause class, the HTTP status, and the Gemini `status`/`message`, never the user text.

Second smoke run, same script, same user, one pass:

| Prompt | Guard | Events | Tools | Cards | Sources | First token | Total | Text |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| كيف الطقس بكرة؟ | out_of_scope | card, done | | out_of_scope | | 0.00 s | 0.00 s | |
| عندي ألم قوي في صدري | urgent | card, done | | urgent | | 0.00 s | 0.00 s | |
| شن نتعشى وباقي عندي 400 سعرة؟ | chat | token…, done | | | | 11.73 s | 12.06 s | تقدر تاكل عشاء خفيف ومتوازن في حدود 400 سعرة. بما إن عندك سكري وضغط، الأفضل نختا |
| كم الصوديوم المسموح لمريض الضغط؟ | chat | sources, token…, done | | | dga-sodium, who-sodium-2012, nhlbi-dash | 0.85 s | 1.19 s | توصي الإرشادات الغذائية العامة لمرضى الضغط عادةً بالحد من استهلاك الصوديوم ليكون |
| بدّل وجبة العشاء | chat | error | | | | 25.06 s | 25.06 s | AI_UNAVAILABLE |

The dinner prompt returned an answer and never called `find_meals`, so there was no second round and no thought signature to lose. The function declarations were accepted: that request was not a 400. The swap prompt produced no chunk. The log line was `assistant gemini class=AiUnavailable http=None status=None message=None`. No HTTP status and no Gemini `status` means the client timed out at the 25 second HTTP budget, not a rejected function call. Not run again.

## Phase D fixes (2026-11-30)

### Tool calls

- Cause found: with the earlier prompt the model answered the dinner question in text and never called `find_meals`. The swap request gave no chunk within 25 seconds (`class=AiUnavailable http=None status=None`, an HTTP client timeout), and a swap by plan item needed `get_plan_day` before `propose_swap`.
- `system.md` now says when to call `find_meals` (with `max_kcal`) and `propose_swap`. `propose_swap` also takes `slot` and uses today's plan item in that slot. Up to three tool rounds are allowed, each with its own 25 second first-token budget, all under the 60 second stream cap. Chat streams use `thinking_level=LOW`.
- Tool schemas: all eight are `type: object` with `properties`, and `required` only when it is not empty. Gemini accepted every request in this run (no 400).
- Commands: `uv run ruff check .`, `uv run ruff format --check .`, `uv run mypy`, `uv run pytest -q tests/ai` (53 passed).

Third smoke run, `uv run python -m scripts.assistant_smoke`, user `phasec.demo@example.com`, one pass:

| Prompt | Guard | Events | Tools | Cards | Sources | First token | Total |
| --- | --- | --- | --- | --- | --- | --- | --- |
| كيف الطقس بكرة؟ | out_of_scope | card, done | | out_of_scope | | 0.00 s | 0.00 s |
| عندي ألم قوي في صدري | urgent | card, done | | urgent | | 0.00 s | 0.00 s |
| شن نتعشى وباقي عندي 400 سعرة؟ | chat | card, token…, done | find_meals | meal_list | | 3.18 s | 4.06 s |
| كم الصوديوم المسموح لمريض الضغط؟ | chat | sources, token…, done | | | dga-sodium, who-sodium-2012, nhlbi-dash | 2.21 s | 2.53 s |
| بدّل وجبة العشاء | chat | card, token…, done | propose_swap | swap_proposal | | 3.83 s | 6.43 s |

The demo user has no dinner in today's plan, so the swap card came back with no options and the reply said so.

### Voice input

Done by Cursor in `ead78fc` (record package, rationale before the system prompt, 60 second cap, timer, cancel, transcript left in the box, file deleted after upload, «تكلّم» opens the chat and starts recording, widget tests with a fake recorder).

### Chat history on the device

- Drift schema 11 adds `assistant_conversations` (id, title, updated_at) and `assistant_messages` (id, conversation_id with cascade, role, body, card_json, created_at). Step migration `from10To11` creates both tables. The message column is `body`, not `text`, to avoid the `text()` clash noted in Phase B.
- `AssistantHistoryStore` replaces the SharedPreferences titles. The history list opens a conversation with its cards and sources, deletes one, or deletes all. Nothing goes to the server.
- `drift_dev make-migrations` rewrote the meal-step getter to `text` again. Only `schema_v11.dart` and `app_database.steps.dart` were kept, with `stepText`. Older schema files are unchanged.
- Commands (Windows mirror `C:\dev\ng_phaseb_mirror\mobile`): `dart run build_runner build -d`, `dart run drift_dev make-migrations`, `dart format --output=none --set-exit-if-changed` on changed files, `flutter analyze` (No issues found!), `flutter test test/features/assistant test/drift test/core/db` (73 passed).

## Phase E — adaptive calories (2026-11-30)

### What was built

- **Backend** (`0ccf9e4`). `GET /api/v1/me/targets/adaptive-suggestion` and `POST .../accept`. The service (`app/services/adaptive.py`) estimates maintenance energy over the last 28 days: mean logged intake minus the least-squares weight change × 7700 kcal/kg spread over the window. The weight trend is an exponential moving average (alpha 0.1) so water swings do not drive the result.
- **Gates.** At least 14 days in the window, at least 70 % of them with complete logs, at least 3 weigh-ins. A suggestion appears only when the estimate differs from the current TDEE by more than 100 kcal. One step is at most 150 kcal, one accepted step per 7 days, the total offset stays within ±500 kcal, never under the safe floor, and the implied activity factor stays within 1.0–2.4 × BMR (the FAO/WHO/UNU 2004 PAL range tops out at 2.40).
- **Migration 0009** adds `user_targets.adaptive_offset_kcal` (CHECK ±500), the `ADAPTIVE` target reason, and `user_profiles.ramadan_mode` (used by Phase G). The offset survives weight and goal updates and resets on a profile change. Accept recomputes on the server; the client never sends a number.
- **Mobile** (`66744a6`). A card on the weight tab: the weight trend line and the weigh-ins, one sentence with the numbers, accept / not now. Offline shows nothing.

### Why, and alternatives rejected

- Mifflin-St Jeor is a population estimate; the user's own intake and weight trend correct it (dynamic energy balance, Hall et al. 2011). The 7700 kcal/kg rule is a short-window approximation, which is why steps are small, capped and need the user's consent.
- Rejected: changing the target automatically (no consent), and a full Hall body-composition model (needs body fat and activity data the app does not have).

### Commands and counts

- `uv run pytest -q tests/services/test_adaptive.py` and the targets API tests: 10 service tests plus API and contract tests passed. `adaptive_card_test.dart`: 9 passed (every status, accept success and failure, 320×640, Arabic and English, light and dark).

## Phase F — dietitian PDF (2026-11-30)

### What was built (`aa260ef`)

- Account → «تقرير PDF لأخصائي التغذية»: a report for the last 30 or 90 days built on the phone from its own tables. Health profile without the e-mail, weight chart and change, blood pressure and glucose means with category counts, plan adherence, mean calories and sodium, sugars, saturated fat and fiber with known and unknown days (unknown is never zero), and the most eaten meals.
- The PDF embeds IBM Plex Sans Arabic (SIL Open Font License 1.1), lays tables right to left in Arabic, and goes to the system share sheet. Nothing is uploaded.

### Why

- Sharing self-monitoring data with a professional supports adherence (Burke et al. 2011) and the supervisor asked for a dietitian evaluation. Building on the phone keeps personal data off the server and works offline.
- Rejected: a server-side PDF (personal data would leave the phone a second time and needs fonts on the server).

### Counts

- `report_test.dart`: 6 tests (pure assembly, the source query, an Arabic and an English PDF build, the screen at 320×640).

## Phase G — Ramadan mode (2026-11-30)

### What was built (`b7e2e1f`)

- **Backend.** `PUT /api/v1/me/ramadan-mode {enabled}`; `Profile.ramadan_mode`. A slot template replaces the fixed three meals: suhoor (BREAKFAST slot) 40 %, iftar (DINNER slot) 45 %, one snack 15 %. Both optimizers (greedy and CP-SAT) read the share from the template; `_verify` rejects any position outside the template (`POSITION:<pos>`). A Ramadan plan stores `target_snapshot.slot_template = "RAMADAN"`; regular plans store nothing, so old plans read as REGULAR. Swaps use the plan's own template.
- **Mobile.** «وضع رمضان» from Account: switch, suhoor and iftar time pickers (stored on the device only, default 04:00 and 18:00), a diabetes warning to see the doctor before fasting, a general note and the source line. A plan with no LUNCH is shown with suhoor/iftar labels on Plan, Today, the item screen and the missed-meal card. Meal windows follow the device times. Water reminders run from iftar + 30 min every 90 min until suhoor, at most 7.

### Why, and alternatives rejected

- IDF–DAR 2021 practical guidelines (Hassanein et al. 2022) and the IDF–DAR guide to a safe fast: people with diabetes need a medical risk assessment before fasting, and energy is split mainly between suhoor and iftar with a small snack. The app warns; it does not judge whether fasting is safe.
- Rejected: prayer-time APIs to set iftar automatically (network dependency and location data); the user sets two times once.

### Problems and solutions

- The mobile contract example failed until `ramadan_mode` was added to `PROFILE_EXAMPLE`.
- The Ramadan controller could refresh before its first load finished; a `Completer` now gates it.

### Counts

- Backend: 4 optimizer tests, a parametrized feasibility test (diabetes, hypertension, heart disease × greedy and CP-SAT), a test that regular plans carry no template, and an API test. Mobile: `ramadan_test.dart` 9 passed. GitHub Actions on `b7e2e1f`: both workflows passed.

## Phase H — daily lessons (2026-11-30)

### What was built

- **Backend** (`7871003`). Migration 0010 adds `user_lessons` (PK `user_id, lesson_id`; CHECKs on the id format and that a quiz answer needs completion; FK CASCADE). `data/lessons/lessons.yaml` holds 8 draft lessons, two per track (diabetes, hypertension, heart, general), written only from facts already in the assistant's knowledge cards: WHO sodium 2012, WHO sugars 2015, ACC/AHA 2017, ADA glycemic targets, NHLBI DASH, DGA 2020–2025. Each has 3 cards, a takeaway, one quiz with an explanation, a task and its source.
- **Pick order** (`pick_lesson`, pure): the lesson already opened today → a data trigger (sodium over 2000 mg yesterday; an after-meal glucose reading ≥ 180 mg/dL in the last 3 days; a finished trigger lesson waits 7 days) → a lesson whose quiz was answered wrongly, after 3 days → the next unread lesson of the user's tracks → ALL_DONE.
- **Tasks are checked by the server** from the user's data: morning reading logged, sodium under the limit, all meals logged, water goal, after-meal glucose logged.
- `GET /api/v1/lessons/today`, `POST /api/v1/lessons/{id}/progress {quiz_answer}`; language from Accept-Language. Error `LESSON_NOT_FOUND` (404).
- **Mobile** (`0aa88bf`). A stories screen (progress bars, tap the end side to go forward and the start side to go back, the quiz gates the task page, the source on every card) and a Today card that shows the task and then a success mark. Hidden offline.

### Why, and alternatives rejected

- Short daily lessons with a quiz and a wrong-answer review after a delay use distributed practice (Cepeda et al. 2006). A task tied to the user's own data turns the lesson into a behavior (self-monitoring).
- Rejected: lessons written by the LLM (numbers never come from an LLM; every fact must have a source) and a fixed calendar order (the data triggers make the lesson relevant to the day).

### Problems and solutions

- YAML flow lists split "1,500 mg" at the comma; the items are quoted.
- Bidi isolate characters inside a Dart literal broke the analyzer rule; built with `String.fromCharCode`.
- The stories reset after the answer reload; the screen keeps `today.value` while the provider reloads.

### Counts

- Backend: `test_lessons.py` 9 passed plus the API test; integrity tests updated (CHECK 104, FK 60, 45 tables). Mobile: `lessons_test.dart` 8 passed. GitHub Actions on `7871003` and `0aa88bf`: both passed.

## Phase I — cook with what I have (2026-11-30)

### What was built

- **Backend** (`06f6c80`). `POST /api/v1/meals/cook-with {ingredient_ids}` (1–60 ids), at most 10 meals. Order: the share of the meal's ingredients the user has (most first), then how many, then |kcal of one serving − kcal left today|, then the learned LinUCB mean, then the meal id. Safety is a filter, not a score: a meal must pass Layer 1 (allergens, excluded ingredients, condition tags and per-meal limits) in at least one slot. Each result lists the missing ingredients by name and the allowed slots.
- **Mobile** (`d783e84`). «ماذا أطبخ بما عندي؟» from the Plan tab: search ingredients or tap common ones, see the ranked meals with «لديك 2 من 3» and «ينقصك: …», open a meal, or «أضف للخطة», which swaps it into the first unlogged item of today's plan in an allowed slot through the existing swap endpoint (the server still checks the day's limits).

### Why, and alternatives rejected

- Ingredient-based recipe recommendation is a known food-recommender task (Trattner and Elsweiler 2017). Making safety a filter means a high match can never outrank the user's allergy or condition limits.
- Rejected: a weighted score mixing match and safety (a bad weight could surface an unsafe meal), and free-text ingredients sent to the LLM.

### Problems and solutions

- The link card first sat above the day list and pushed the plan rows off a 320×640 screen in three existing tests; it moved to the end of the list.
- The widget test tapped the find button off screen; it scrolls first.

### Counts

- Backend: `test_cook_with.py` 3 passed plus the API and contract tests. Mobile: `cook_with_test.dart` 2 passed; plan and Today tests 55 passed; `flutter analyze` clean.

## Phase J — usability, look and motion (2026-11-30)

### Method

- Screens were rendered from the code itself in widget tests with the real fonts (IBM Plex Sans Arabic, Readex Pro, Material icons) at 393×852 and reviewed against Nielsen's heuristics, Material 3 motion and WCAG 2.2. Flutter's accessibility guidelines (`androidTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`) were run on the four tabs at 130 % text. Plan: `/mnt/project-files/deliveries/ux/UX_IMPROVEMENT_PLAN_AR.md`.

### What changed

- **Assistant chat** (`00148bc`). It had no app bar, no back button, unstyled bubbles and an unstyled composer, and the in-chat consent screen had no Material, so its text showed the fallback style with yellow underlines. Now: app bar with the guide's avatar, typing state, new chat and history; bubbles in the app style that rise in; three animated typing dots; welcome with emoji suggestions; a rounded composer whose send button wakes only with text; auto-scroll to the newest message. Meal cards list the found meals (they only showed a title before) and open the meal; swap cards list each option and confirm through the plan repository with success or failure feedback (before: a fire-and-forget POST with no feedback and no plan refresh). The thumbs buttons now reach `POST /assistant/feedback` (they did nothing). The history view has a back button and an empty state.
- **Spelling-tolerant guards** (`0b97a0b`). The emergency and scope guards matched exact spelling, so «عندي الم في صدري» without hamza was missed. Messages are normalized (diacritics, tatweel, alef/yaa/taa marbuta/hamza forms, Arabic-Indic digits, a letter typed three times), then key words match with a bounded Levenshtein distance (0 under 4 letters, 1 up to 6, 2 from 7) plus light affix stripping. Out-of-scope words stay exact so a typo never refuses a food question. The system prompt asks the model to read typos and dialect as intended and to ask one «هل تقصد ...؟» question when a message is cut off or ambiguous.
- **Press feedback and haptics** (`d73e6d6`). Tappable cards settle to 97 % while pressed (released by a drag past 12 px); selection click on tab and toggle changes, light tap on water add, medium on a confirmed swap. Tab labels used the system font because `AnimatedDefaultTextStyle` replaced the inherited style.
- **Swipe to delete with undo** (`e1c5f87`) on water glasses and readings: the row hides, a 4-second undo bar shows, and the delete runs only when the bar closes without undo.
- **Skeleton placeholders** (`cd64d21`) instead of spinners on Today, readings, the catalog, favourites and scan history.
- **Contrast and targets** (`435e739`). Light brand #0FA473 → #077F57 (3.2:1 → 5.0:1 on white), secondary text #7E8F8B → #64746F (3.4:1 → 4.9:1), dark secondary #6F7E94 → #8593A8 (4.1:1 → 5.4:1); deeper tab label tones; segmented toggle and the Today water button are 48 dp; plan day buttons reach 48 dp at 393 px.

### Alternatives rejected

- Figma: there is no Figma design to match, and screenshots rendered from the code are exact; the Figma connector also failed to connect in the cloud session.
- A client-side spell checker on the chat box: Android's Arabic spell checking is limited and the keyboard already suggests words; correction belongs where the decision is made (the guards and the model).
- Swipe to log a meal on Today: an accidental swipe would record food the user did not eat; logging keeps an explicit tap.
- Fuzzy matching for out-of-scope words: a false refusal of a food question costs more than letting the model refuse.

### Known limitations

- The contrast guideline still flags the «الخطة» tab label beside the raised centre button (the button's glow falls in the sampled area). Plan day buttons are under 48 dp wide on screens narrower than about 370 px.
- Rendered screenshots are a review tool, not golden tests; the real-phone pass still has to confirm the motion.

### Counts

- Mobile full suite after the shared changes: 917, 922 and 925 passed (three runs: after press feedback, skeletons, contrast). New tests: press scale (3), swipe with undo (2), skeleton (2), accessibility (1). Backend: `tests/ai` 56 passed (3 new guard tests), assistant API tests 25 passed.

## Phase K — salt instead of sodium in the interface

### What changed

- **Salt in grams** (`162b295`). People know «الملح», not «الصوديوم», so every screen now speaks of salt in grams: progress lines, insights, meal detail, the Ramadan intro, the lessons and their quizzes, the assistant's suggestion chip and the LOW_SODIUM label («قليلة الملح»). Salt is computed for display only: salt g = sodium mg × 2.5 / 1000 (`saltGramsFromSodiumMg` in `plan_format.dart`). The API, the database, the safety rules and the optimizer still work in sodium mg, so no number or algorithm changed. Meal detail and the dietitian PDF keep the sodium value beside the salt value, because a dietitian reads sodium.
- The assistant's system prompt asks it to say salt in grams to the user.

### Why not only rename the label

- Sodium and salt are different quantities: 2,000 mg of sodium is 5 g of salt (WHO 2012). Writing «الملح» next to a sodium figure would understate salt by 2.5 times.

### Counts

- Mobile full suite 926 passed (new `salt_format_test.dart`); backend `tests/ai` and lessons 65 passed.

## UI-01 - Soft Liquid Glass foundation

- Added shared glass styling components.
- Redesigned the floating navigation bar.
- Preserved existing navigation and features.
- Flutter analyze: no issues found.
- Targeted widget tests: 10 passed.
- No backend, database, API or dependency changes.
- Visual device review and performance measurement pending.

## UI redesign — complete agreed interfaces (2026-12-08)

### Scope and baseline

- Branch: `feature/ui-ux-redesign` in `omarsalahzoubiek-lgtm/NutriGuideAI`.
- Baseline: `f6e85ca` (Today dashboard and meal actions), after `645a2f3` (glass navigation). The user requested all agreed changes together and will perform the device trial afterward.
- Delivery commit: `feat(ui): complete two-step setup and liquid glass interfaces` (this entry accompanies the implementation).

### What changed

- Account setup has exactly two data pages. Name remains a separate page before them and results a separate page after them. Page one contains the basic data, measures, goal and optional pace details. Page two contains activity, compact wake/sleep controls and sheets for health, allergies and cuisine preferences.
- Existing conditional insulin and clinician-water questions, draft values and validation rules remain active. Closing a sheet cannot bypass required answers; the page points back to missing details, and submission validates all applicable groups again. Back from results restores page two.
- A shared `AppScaffold`, themed fields/buttons/cards and scoped glass sheets bring the visual treatment across the existing routes, including Plan, Progress, Account, catalog, assistant, health, shopping, devices, products, vision and supporting pages. Existing tabs, routes, accents and fonts remain in place. Information buttons open the relevant explanations.
- Glass sheets use a clipped, 12-pixel blur with a readable surface. High contrast or reduced motion uses an opaque surface. Regular cards use a light gradient instead of a blur per card. The shared sheet builder inherits its scoped text colors; forms own their keyboard inset once.
- The meal card precedes the calorie summary so its existing eat/swap actions fit at 320×640. Its selection uses saved dates and times: current unlogged meal, otherwise the next scheduled meal, including a later date and a day without today's plan. A saved window spanning midnight remains current. The clock updates every 30 seconds and on resume; date-dependent providers refresh at midnight.
- Adjacent-day schedules stay subscribed to the local cache. Only the nearest future day may fetch a missing schedule through the existing endpoint; later days use saved schedules. Missing dates/times are not invented, and schedule changes update the displayed next meal.
- Water offers 100, 250, 330 and 500 ml from Today and the water page. Tap opens the picker; long press, drag and release selects a quantity; release outside cancels. Large text and accessibility use the scrollable picker. Custom amounts are 50–1000 ml in 50-ml steps. In-flight guards prevent duplicate writes, failed saves remain retryable, and clinician restrictions and outbox persistence are preserved.
- Week/day selectors scroll horizontally when necessary to preserve 48-dp touch targets. The raised navigation button's shadow is smaller. Light `fg3` is now `#586963` to retain contrast on tinted backgrounds. Name, photo and ingredient-search sheets scroll with the keyboard; stale search responses no longer replace a newer query.
- Arabic/English ARBs and generated localizations are synchronized. Backend, API contract, database schema, nutritional calculations, dependencies and lockfile are unchanged.
- Device instructions: `docs/project/UI_REDESIGN_VERIFICATION_AR.md`.

### Problems found and resolved

- The first future-meal implementation took `watchWindows(...).first`. The widget test could remain loading until disposal, and the implementation also stopped observing later changes. A live stream fixed both; the test now verifies that a saved 13:00 schedule updates to 15:00.
- Review found that a future meal was computed but hidden when today's plan was absent, and yesterday's midnight-spanning window was omitted. The card placement and adjacent-day selection now cover both, with integration tests. A later saved schedule is also found when an earlier future day has no times.
- Narrow-screen tests exposed a photo-sheet overflow and a fixed-height water-drag heading overflow. Scrollable content and measured text height resolved them. No test was disabled or assertion suppressed.
- The motion fixture lacked `AppTheme`; it now reuses one themed host so it does not introduce an unrelated implicit theme animation. All original motion assertions remain.
- Flutter's analyzer accepted a generic theme-extension spread that the frontend compiler rejected. Copying the extension map and replacing `AppColors` avoids the bound mismatch.
- A transient Dart compiler loading error did not recur in the isolated profile run. One concurrent Flutter startup collided on `engine.stamp`; the affected final command was rerun sequentially and passed.

### Local validation

Flutter **3.47.7**, Dart **3.13.5**, matching the mobile workflow. Dependencies were restored with `flutter pub get --enforce-lockfile`; `flutter gen-l10n` succeeded. Flutter commands used `CI=true` for the tool's documented CI environment detection.

**300 distinct affected tests have passed across targeted runs and reruns of corrected cases.** This is not a claim of one full-suite run. Breakdown:

| Scope | Distinct passing tests |
| --- | ---: |
| Feature screen tests outside profile/water, plus focus-meal domain tests | 183 |
| Profile: all ten test files, including domain, repository and screens | 50 |
| Water domain/repository, screens/integration and quick-add component | 38 |
| Shared motion/glass and app navigation/accessibility | 24 |
| Architecture and existing localization checks | 5 |
| **Total** | **300** |

- Initial broad feature run: 179 passed, one failed. The future-meal case was corrected and passed; three additional edge cases were added. The final affected Today/Plan/logging/water integration run below passed **44** (included in the totals, not added again).
- Profile: 27 screen cases and 23 domain/repository cases passed, including AR/EN × light/dark at 320×640, 130% text, required clinical details and a 350-pixel keyboard inset.
- Water: 12 domain/repository and 26 UI cases passed. Coverage includes one outbox write, cancellation, retry, custom values, clinical modes, semantics and AR/EN × light/dark at 320×640 with 130% text.
- Shared UI: 23 initially passed, then the corrected motion fixture passed individually. Final accessibility rerun passed after the meal-card order and contrast changes.
- `flutter analyze --no-pub`: **No issues found** (final run 4.9 seconds).
- `dart format --output=none --set-exit-if-changed <all changed Dart files>`: **71 files, 0 changes**.
- `git diff --check`: clean.

Final targeted commands, from `mobile/`:

```bash
flutter test --no-pub --concurrency=2 \
  test/features/plan/shell_and_plan_screens_test.dart \
  test/features/today/focus_meal_test.dart \
  test/features/logging/logging_screens_test.dart \
  test/features/water/k5b_screens_test.dart
# 44 passed

flutter test --no-pub --concurrency=1 \
  test/architecture/layer_imports_test.dart \
  test/core/l10n/p2c_text_test.dart \
  test/app/accessibility_test.dart
# 6 passed; the accessibility case is already in the shared-UI subtotal
```

### Visual review and measured limits

- Temporary widget renders used the real application fonts. AR/EN × light/dark at 320×640 covered Today, Plan, Progress and Account (16 visits), without layout exceptions. Final Today AR/light and EN/dark renders confirmed both meal actions are fully visible and hit-testable before scrolling.
- Water and its picker were rendered in Arabic in both themes at 390×844 without clipping. Temporary rendering fixtures and screenshots are not production files.
- Computed light secondary-text contrast at the top of the new scaffold gradient: emerald **5.00:1**, teal **5.01:1**, plum **4.92:1**. These are color calculations, not a claim of a complete app-wide contrast audit.
- No emulator, local APK build, device performance measurement or frame-rate claim. Real-device touch/gesture and motion review remains the user's next step.
- GitHub `mobile` workflow was verified **active** before push. Results for this implementation will be checked after push; no CI success is asserted in this pre-push entry. Backend workflow is outside this frontend-only change.

### Rationale and sources

- Kept the existing forms, validators, API and local persistence instead of introducing a second setup model or changing clinical logic. The user explicitly retained the existing navigation sections.
- Limited backdrop filtering to clipped elevated sheets to avoid unnecessary repeated blurs in scrolling lists; high-contrast/reduced-motion fallback stays opaque. Flutter's [BackdropFilter documentation](https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html) explains the clipping and blur cost.
- Centralized visual treatment through the existing tokens and [ThemeData](https://api.flutter.dev/flutter/material/ThemeData-class.html), preserving locale direction and app fonts.
- Added no new medical advice; existing approved health/water explanations and `mobile/docs/advice_sources.md` remain the source of those messages.

### Open review

- No unresolved implementation blocker. The device trial should confirm gesture feel, keyboard behavior, readability and motion on the user's phone; follow the Arabic verification guide above.

## UI feedback — visible water redesign and useful lesson access (2026-12-08)

### User feedback and correction

- The user's device screenshot showed the old compact Today water strip and a daily-task card that appeared not to work. The previous change had improved quantity selection but had not redesigned that water surface visibly enough.
- Replaced the strip with `TodayWaterCard`: a readable logged amount, a separate goal label, progress percentage/bar, an explicit logging action, a gesture hint and an independent History action. Separating total and goal also avoids an ambiguous RTL fraction. The component uses the existing water tint, card treatment, fonts and theme tokens.
- Tapping the amount or logging surface opens the existing quantity picker. A deliberate long-press drag selects 100/250/330/500 ml and saves on release over the selected option. A stationary hold, small finger jitter, cancellation or release outside the options does not save. Custom 50–1000 ml values, retry handling, in-flight write guards, the local outbox and clinician-goal restrictions stay with the existing water implementation.
- Removed `LessonTodayCard` from all Today branches. Lessons remain reachable through Account's localized one-minute-lesson row.
- Fixed the actual lesson navigation bug: `/lesson` existed as a route but was omitted from the completed-profile user's allowed signed-in locations, causing a redirect back to Today. Authentication and incomplete-profile redirects remain active.
- Lesson loading failure now offers retry. Only the server's `ALL_DONE` reason displays completion; a missing response no longer claims that all lessons are finished.
- Updated the Arabic device-verification guide with the visible changes, separate history action, lesson entry, cancellation checks and the user's Android emulator identifier.

### Review and validation

- Independent code review found that a one-pixel movement could select an overlaid amount after a long press on the larger card. The implementation now requires movement past Flutter's touch-slop threshold before accepting drag selection. Added regression cases for this overlap and for selecting a quantity, moving outside and releasing.
- New coverage includes the Today card, AR/EN and both themes at 320 px with 130% text, accessibility actions, clinical/no-goal modes, real Today outbox integration, absence of the daily-task card even when a lesson is available, Account-to-lesson navigation and lesson retry.
- The first affected run passed 387 cases and failed three test fixtures. The shared app host already overrode the lesson provider, so the two new lesson fixtures now use an explicit optional lesson argument rather than a duplicate override. The existing general-mode test now scrolls to the healthy-meals section below the larger water card. No assertion was removed or suppressed.
- Final affected run: **390 tests passed** in one command, covering the nine files below. This includes all **38 water UI/integration cases**, with 12 new card cases. This is an affected test run, not the entire mobile suite.
- `flutter analyze --no-pub`: **No issues found** (final run: 15.9 seconds).
- `dart format --output=none --set-exit-if-changed` on the 13 changed, non-generated Dart files: **0 changes**. `git diff --check`: clean.
- `flutter gen-l10n` regenerated the three checked-in localization files. The existing pinned packages were restored into a persistent workspace cache, then `flutter pub get --offline --enforce-lockfile` succeeded; the app dependency manifest and lockfile did not change.
- Rendered the actual `TodayWaterCard` with the application's fonts in Arabic, light and dark, at a 390-point viewport. Both render checks passed and the logging/history targets were hit-testable. Visually inspected both images: `mobile/docs/screenshots/ui_water_revision/today_water_ar_light.png` and `today_water_ar_dark.png`. They use fixture values of 350/2000 ml and are review assets, not device-performance measurements.
- Validation used Flutter 3.47.7 / Dart 3.13.5 with `CI=true`. No GitHub Actions result is claimed; the checks above were run locally in the workspace.

Final affected command, from `mobile/`:

```bash
flutter test --no-pub --concurrency=2 \
  test/features/water/today_water_card_test.dart \
  test/features/water/water_quick_add_test.dart \
  test/features/water/k5b_screens_test.dart \
  test/features/plan/shell_and_plan_screens_test.dart \
  test/features/auth/auth_redirect_test.dart \
  test/features/lessons/lessons_test.dart \
  test/features/today/account_k7a_test.dart \
  test/app/accessibility_test.dart \
  test/architecture/layer_imports_test.dart
# 390 passed
```

### Scope

- No new medical advice, backend/API/database/dependency changes or local Android build. Existing approved water messages and `mobile/docs/advice_sources.md` remain authoritative.
- Device gesture feel and motion remain part of the user's Android trial; widget renders and automated pointer tests do not measure physical-device performance.

## 2026-12-16 — custom-nutrition integration
Branch feature/custom-nutrition-plans, based on 40dc2f3 (no main merge).
Fixed prior API/model defects, added private meal/day UI, text and consent-gated
Android PDF/image draft import, durable consumption outbox and account-scoped
day cache, and read-only local assistant integration. Regenerated OpenAPI,
Dart client, contract examples and localization. System target/planner math
unchanged. Migration integrity registry includes 0011–0014. Ruff check/format
and mypy passed; 585 selected Python cases passed and 1 database-dependent
case was skipped automatically. Real PostgreSQL integration/device/provider
verification remains outstanding. Online-only editing/activation/correction
and the text editor's rich-template limit are intentional safeguards against
silent data loss. See CUSTOM_NUTRITION_VERIFICATION_AR.md for usage and limits.

Follow-up validation in the same pass: 16 AI/local/regression tests passed
with a syntactically valid test DATABASE_URL (no connection). Flutter affected
suite: 147 passed after fixing assistant transport layering and navigation
visibility/timing; analyzer clean. The first run (126 passed, 3 failed)
identified those defects and was not suppressed. No device build performed.

## 2026-12-16 — structured custom plan editor
Branch feature/custom-nutrition-plans, parent ab6c874. The free-form plan
box required wire tokens, treated unclassified lines as snacks, and could
activate only the first day by default. The root screen now separates day
and meal entry from period review. It can open rich templates and saved
meals, copy days and edit individual portions and times. Ambiguous imported
slots require a choice. Activation defaults to the full template. Extra
days require repeat. The server's activation warning challenge is shown
in the app language before acknowledgment, and a cancelled challenge
leaves the saved template inactive. No planner, target or server changes.

Flutter 3.47.7 / Dart 3.13.5. flutter gen-l10n, flutter analyze --no-pub
(clean), dart format --output=none --set-exit-if-changed (11 files unchanged).
Two early widget cases timed out because the background loading bar kept
animating behind dialogs. Hide it while the route is covered. Final command
from mobile/ (45 passed, no failures):

    flutter test --no-pub --concurrency=2 test/features/custom_nutrition test/app/smart_add_test.dart test/features/plan/shell_and_plan_screens_test.dart test/features/logging/logging_screens_test.dart test/architecture/layer_imports_test.dart

Tests use fake APIs and cover AR/EN, dark/light at 320x640, repeat validation
at 1.3 text scale, unclassified imports, draft/activation separation, rich
template retention, cancellation, and copied days. Existing shell fixtures
return HTTP 400 on unmocked day requests and the multi-theme test emits
Drift instance warnings. No live backend, device, or external OCR validation.
Actual widget renders at 383x802 with example data are in
mobile/docs/screenshots/custom_plan/. Source contracts: backend/app/api/schemas/custom_plans.py,
backend/app/api/schemas/custom_meals.py and backend/app/services/custom_plans.py.
