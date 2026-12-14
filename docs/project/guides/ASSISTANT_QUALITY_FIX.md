# Assistant quality follow-up

The live trial showed repeated unsupported text and empty search cards. The assistant
now handles narrow, high-confidence app questions directly in Arabic/English; other
questions still use the selected provider and approved RAG data. The catalog reader
checks all existing slot filters when no slot was specified, uses normalized names
and translations, and distinguishes no matches from no active catalog. The plan reader
uses the stored local date and current-plan selection; focus reads existing meal windows
and ignores logged items. All proposed swaps still use list_alternatives and require
the existing confirmation action.

No changes to plan generation, calorie calculation, health classification, nutrition
limits or evaluate_meal. The pre-existing fixed 2000 kcal input in find_meals is
deliberately left unchanged pending approval to use the user's actual target. Search
results are not represented as guaranteed personally suitable plans.

The model's provisional text is buffered until a tool round is resolved to prevent
unsupported intermediate claims. Provider-only responses can appear later than before.
Tool calls/results are deduplicated within each turn. Old chat history stays on device;
start a new chat to verify the new behavior without prior erroneous model messages.

Test with:
    uv run pytest tests/ai/test_local_answers.py tests/ai/test_assistant.py tests/ai/test_groq_gateway.py -q

Integration test tests/api/test_assistant.py needs the configured throwaway PostgreSQL
test database, not the development database. Live Groq quality and actual catalog
availability must be tested on the user's device.
