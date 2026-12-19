"""Regressions for the Arabic queries reported during the live Groq trial.

No provider key, database, or network is required for these unit tests.
"""

from datetime import UTC, datetime, time
from types import SimpleNamespace

import pytest

from app.ai.assistant import local_answers, tools
from app.ai.assistant.local_answers import answer_local, tool_reply
from app.ai.assistant.tools import ToolContext


def _ctx() -> ToolContext:
    return ToolContext(None, 1, datetime(2026, 12, 14, 16, tzinfo=UTC), "ar")  # type: ignore[arg-type]


@pytest.mark.parametrize(
    "question",
    [
        "ما هي الوجبات المتاحه حاليا",
        "وجبات تناسبني",
        "ما هي الوجبات التي تناسب احتياجي",
    ],
)
def test_general_meal_queries_do_not_invent_filters(monkeypatch, question: str) -> None:
    calls = []

    def fake_tool(_ctx, name, args):
        calls.append((name, args))
        return {"meals": [], "status": "no_matches"}

    monkeypatch.setattr(local_answers, "run_tool", fake_tool)
    events = answer_local(_ctx(), question)
    assert events is not None
    result = list(events)
    assert calls == [("find_meals", {})]
    assert [event[0] for event in result] == ["card", "token", "done"]
    assert "لا يعني أن الكتالوج فارغ" in result[1][1]["text"]
    assert result[0][1]["title"] == "نتائج البحث"


def test_swap_uses_real_plan_item_id(monkeypatch) -> None:
    calls = []

    def fake_focus(_ctx, *, upcoming_only):
        assert upcoming_only
        return {"plan_item_id": 42, "slot": "DINNER", "meal_name": "شوربة"}

    def fake_tool(_ctx, name, args):
        calls.append((name, args))
        return {
            "plan_item_id": 42,
            "options": [{"meal_id": 7, "meal_name": "سلطة", "kcal": 300}],
            "status": "ok",
        }

    monkeypatch.setattr(local_answers, "get_focus_meal", fake_focus)
    monkeypatch.setattr(local_answers, "run_tool", fake_tool)
    events = answer_local(_ctx(), "الوجبة التالية لم تعجبني كيف استبدلها؟")
    assert events is not None
    result = list(events)
    assert calls == [("propose_swap", {"plan_item_id": 42})]
    assert result[0][1]["type"] == "swap_proposal"
    assert "أكّد" in result[1][1]["text"]


def test_next_meal_uses_local_windows_and_skips_logged_items(monkeypatch) -> None:
    ctx = ToolContext(
        SimpleNamespace(
            get=lambda *_args: SimpleNamespace(
                timezone="Africa/Tripoli",
                wake_time=time(7),
                sleep_time=time(23),
            )
        ),
        1,
        datetime(2026, 12, 14, 15, 30, tzinfo=UTC),
        "ar",
    )  # type: ignore[arg-type]

    def fake_plan(_ctx, args):
        if args["date"] != "2026-12-14":
            return {"items": []}
        return {
            "items": [
                {"plan_item_id": 1, "slot": "SNACK", "logged": True},
                {"plan_item_id": 2, "slot": "DINNER", "logged": False},
            ]
        }

    monkeypatch.setattr(tools, "get_plan_day", fake_plan)
    meal = tools.get_focus_meal(ctx, upcoming_only=True)
    assert meal is not None
    assert meal["plan_item_id"] == 2
    assert meal["starts_at"] == "18:30"


def test_energy_summary_does_not_invent_value() -> None:
    missing = tool_reply("get_today_summary", {"remaining_kcal": None}, "ar")
    assert missing is not None and "لا تتوفر" in missing
    remaining = tool_reply("get_today_summary", {"remaining_kcal": 1750}, "ar")
    assert remaining is not None and "حوالي 1750" in remaining


def test_ambiguous_health_question_is_not_a_meal_search() -> None:
    assert answer_local(_ctx(), "هل الطعام يؤثر على علاج الضغط؟") is None


def test_current_swap_never_selects_tomorrows_meal(monkeypatch) -> None:
    monkeypatch.setattr(
        local_answers, "get_focus_meal", lambda *_args, **_kwargs: {"upcoming": True}
    )
    events = answer_local(_ctx(), "ما بدائل وجبتي الحالية؟")
    assert events is not None
    result = list(events)
    assert [name for name, _ in result] == ["token", "done"]
    assert "استبدل الوجبة القادمة" in result[0][1]["text"]


def test_local_education_requires_the_exact_approved_source(monkeypatch) -> None:
    monkeypatch.setattr(local_answers, "approved_card", lambda _id: None)
    assert answer_local(_ctx(), "كم الملح المسموح في اليوم؟") is None
