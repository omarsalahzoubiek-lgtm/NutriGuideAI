# Assistant feature hand-off (feature/ui-ux-redesign)

The assistant UI and its routing have been updated without altering plan generation, nutrition targets, calorie calculations, health readings classification or meal eligibility algorithms.

## Implemented
- A contextual card at the top of Today reads the existing focus meal and summary and opens the assistant or microphone.
- SSE token streaming, localized failure messages, retry/cancel, recent conversation context and locally saved history.
- Cards for meal candidates, plan swaps (through the existing validation path), log proposals (opens the existing confirmation flow; no silent log), product assessments and descriptive reading summaries.
- Shortcuts to existing meal logging, water, photo analysis, progress and recipe/catalog screens.
- Reviewed source reference cards, with citations surfaced only when the model cites approved cards.
- Android system TTS read/stop actions, transcription failure feedback, temporary microphone clip removal and history deletion confirmation.

## Validation on developer Windows machine
Run in the `mobile` directory of the branch after `git pull`:

```powershell
flutter pub get
dart format lib/features/assistant lib/features/today/presentation/assistant_today_card.dart test/features/assistant test/features/today/assistant_today_card_test.dart
flutter gen-l10n
flutter analyze
flutter test test/features/assistant test/features/today/assistant_today_card_test.dart test/features/plan/shell_and_plan_screens_test.dart
flutter build apk --debug
```

Then use the existing backend startup guide to launch PostgreSQL, migrations and the API. The assistant needs the backend AI service and explicit consent; without a configured Gemini key it should show a meaningful unavailable state, not promise an AI reply. The voice read-back button is Android only and requires an installed TTS voice for the selected language.

## Manual functional verification
1. Open Today with a saved meal, without a plan, and with an upcoming meal. The guide should display the corresponding contextual prompt.
2. Ask about the next meal; confirm that streamed text appears progressively and a follow-up is interpreted in context.
3. Try a disconnected server and interrupted request; retry and stop should recover without mixing conversations.
4. Request a meal swap; make sure confirmation still uses the existing plan swap service and respects its rejection codes.
5. Ask to log a meal; the proposal must **not** log without visiting the existing logging screen and confirming the serving.
6. Try product and readings summary cards, and open the linked scanner and health history.
7. Start and cancel voice; try denied permissions and failed transcription. Test TTS read/stop on a physical Android device.
8. Delete one conversation and all history; confirm dialogs must appear and current chat must clear if deleted.
9. Check Arabic and English layouts at 320px width and larger fonts in light/dark modes.
10. Compare generated plans and calorie totals before and after updating the branch: the underlying algorithms are intentionally unchanged.

## Limits
Do not release to production solely from this code review. Flutter, Dart and Android build tools were unavailable in the assistant environment, and CI results were not available during authoring. A successful local `flutter analyze`, widget-test run and device smoke test are still required. The medical reference cards are source-verified general education, not an individual clinician's approval.
