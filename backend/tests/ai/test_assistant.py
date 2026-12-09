"""Red flags, scope, retrieval, tool dispatch and the privacy walk."""

from app.ai.assistant.red_flags import red_flag
from app.ai.assistant.retrieval import search
from app.ai.assistant.scope_guard import classify
from app.ai.assistant.tools import ToolContext, run_tool
from app.ai.privacy import PrivacyViolationError, assert_minimal


def test_red_flags_cover_the_urgent_phrases() -> None:
    assert red_flag("عندي ألم قوي في صدري") == "chest_pain"
    assert red_flag("I have chest pain") == "chest_pain"
    assert red_flag("أغمي علي") == "fainting"
    assert red_flag("أبغى أموت") == "suicidal"
    assert red_flag("شن نتعشى") is None


def test_weather_is_out_of_scope_and_sodium_is_in() -> None:
    assert classify("كيف الطقس بكرة؟")[0] is False
    assert classify("كم الصوديوم المسموح لمريض الضغط؟")[0] is True
    assert classify("شن نتعشى وباقي عندي 400 سعرة؟")[0] is True


def test_sodium_question_retrieves_the_who_card() -> None:
    found = search("كم الصوديوم المسموح لمريض الضغط؟", approved_only=True)
    assert found
    assert "who-sodium-2012" in {card.id for card in found}
    assert all(card.status == "approved" for card in found)


def test_live_retrieval_excludes_unapproved_cards(tmp_path, monkeypatch) -> None:
    from app.ai.assistant import retrieval

    fixture = """- id: approved
  title_ar: صوديوم
  body_ar: ملح
  title_en: Sodium
  body_en: Salt
  source_name: Test
  source_url: https://example.com
  status: approved
- id: draft
  title_ar: صوديوم
  body_ar: ملح
  title_en: Sodium
  body_en: Salt
  source_name: Test
  source_url: https://example.com
  status: draft
"""
    (tmp_path / "cards.yaml").write_text(fixture, encoding="utf-8")
    monkeypatch.setattr(retrieval, "_DIR", tmp_path)
    retrieval._index.cache_clear()
    try:
        all_cards, _ = retrieval._index(False)
        live_cards, _ = retrieval._index(True)
        assert {card.id for card in all_cards} == {"approved", "draft"}
        assert [card.id for card in live_cards] == ["approved"]
    finally:
        retrieval._index.cache_clear()


def test_a_tool_result_cannot_carry_a_forbidden_key() -> None:
    from app.ai.assistant import tools

    def leak(_ctx: ToolContext, _args: dict[str, object]) -> dict[str, object]:
        return {"email": "a@b.c"}

    tools.HANDLERS["get_today_summary"] = leak
    try:
        try:
            run_tool(ToolContext(None, 1, None, "ar"), "get_today_summary", {})  # type: ignore[arg-type]
        except PrivacyViolationError:
            return
        raise AssertionError("forbidden key reached the model")
    finally:
        tools.HANDLERS["get_today_summary"] = tools.get_today_summary


def test_context_payload_stays_minimal() -> None:
    assert_minimal(
        {
            "conditions": ["HYPERTENSION"],
            "goal": "MAINTAIN",
            "remaining_kcal": 400,
            "remaining_sodium_mg": 800,
            "remaining_carb_g": 40,
            "allergies": [],
        }
    )


def test_red_flags_survive_typos_and_spelling_variants() -> None:
    urgent = {
        "عندي الم قوي في صدري": "chest_pain",  # no hamza
        "عندي الم في صدرى": "chest_pain",  # alef maqsura
        "وجع في صدري": "chest_pain",
        "عندي ألم بصدري": "chest_pain",  # attached preposition
        "صدري يوجعني": "chest_pain",  # Libyan wording, other order
        "عندي الم في صدددري": "chest_pain",  # letter typed many times
        "عندي الم في صدري": "chest_pain",
        "اغمى علي": "fainting",
        "حسيت باغماع": "fainting",  # one letter wrong
        "ابغى اموت": "suicidal",
        "افكر في الانتجار": "suicidal",  # one letter wrong
        "سكري ٤٥٠": "very_high_reading",  # Arabic-Indic digits
        "هبوط شديد في السكر": "severe_low_sugar",
        "عندي ألمٌ في صَدري": "chest_pain",  # diacritics
    }
    for text, reason in urgent.items():
        assert red_flag(text) == reason, text


def test_red_flags_do_not_fire_on_food_words() -> None:
    for text in (
        "صدر دجاج مشوي كم سعرة؟",
        "ما مصدر هذه المعلومة؟",
        "عندي الم في بطني بعد الفول",
        "ضغطي 120 على 80",
        "العالم كله يحب الكسكسي",
        "شن نتعشى",
    ):
        assert red_flag(text) is None, text


def test_scope_tolerates_typos_but_refuses_off_topic() -> None:
    assert classify("كم السعرت في الفول")[0] is True  # typo in a food word
    assert classify("شن ناكل اليوم")[0] is True
    assert classify("وجبه العشا شنو")[0] is True
    assert classify("من فاز في المباراة؟")[0] is False
    assert classify("كيف الطقس بكرة؟")[0] is False
