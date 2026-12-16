"""Read-only and proposal-only tools. None of them writes a plan or a log."""

from collections import Counter
from datetime import date, datetime, timedelta
from decimal import Decimal
from typing import Any

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.ai.gateway import ToolSpec
from app.ai.privacy import PrivacyViolationError, assert_minimal
from app.core.text import normalize_search_text
from app.db.models import HealthReading, MealPlan, MealPlanItem, MealTranslation, UserProfile
from app.services.common import zone
from app.services.consumption import has_active_log, local_date
from app.services.custom_plan_selection import active_custom_day
from app.services.custom_plans import day_out
from app.services.health_readings import classify
from app.services.meal_catalog import summaries_for
from app.services.meal_filter import evaluate_meal, load_meal_facts, load_user_preferences
from app.services.meal_windows import meal_windows
from app.services.plan_requests import list_alternatives
from app.services.planner import current_plan_id
from app.services.products import lookup_product

_SLOTS = ("BREAKFAST", "LUNCH", "DINNER", "SNACK")
_SLOT = {"type": "string", "enum": list(_SLOTS)}


def _schema(properties: dict[str, Any], required: list[str] | None = None) -> dict[str, Any]:
    schema: dict[str, Any] = {"type": "object", "properties": properties}
    if required:
        schema["required"] = required
    return schema


SPECS: tuple[ToolSpec, ...] = (
    ToolSpec("get_today_summary", "Today's remaining energy and the plan's progress."),
    ToolSpec(
        "get_plan_day",
        "Meals planned on a date (YYYY-MM-DD). Omit date for the user local today.",
        _schema({"date": {"type": "string"}}),
    ),
    ToolSpec(
        "explain_plan_item",
        "Why a planned meal is there.",
        _schema({"plan_item_id": {"type": "integer"}}, ["plan_item_id"]),
    ),
    ToolSpec(
        "find_meals",
        "Up to five matching catalog meals. Omit slot to search all meal types. "
        "Only specify a food query or calorie limit if explicitly requested.",
        _schema(
            {
                "slot": _SLOT,
                "max_kcal": {"type": "number"},
                "query": {"type": "string"},
            }
        ),
    ),
    ToolSpec(
        "propose_swap",
        "Suggest a swap for a planned meal. Give plan_item_id, or slot for today's meal"
        " in that slot. Does not change the plan.",
        _schema({"plan_item_id": {"type": "integer"}, "slot": _SLOT}),
    ),
    ToolSpec(
        "propose_log",
        "Suggest logging a meal. Does not write a log.",
        _schema({"meal_id": {"type": "integer"}, "slot": _SLOT}, ["meal_id"]),
    ),
    ToolSpec(
        "get_product",
        "A product already in the cache.",
        _schema({"barcode": {"type": "string"}}, ["barcode"]),
    ),
    ToolSpec(
        "get_readings_summary",
        "Category counts and rounded means. No raw readings.",
        _schema({"days": {"type": "integer"}}, ["days"]),
    ),
)


class ToolContext:
    def __init__(self, session: Session, user_id: int, now: datetime, lang: str) -> None:
        self.session = session
        self.user_id = user_id
        self.now = now
        self.lang = lang


def _plan_on(session: Session, user_id: int, day: date) -> MealPlan | None:
    if active_custom_day(session, user_id, day) is not None:
        return None
    plan_id = current_plan_id(session, user_id, day)
    return None if plan_id is None else session.get(MealPlan, plan_id)


def get_today_summary(ctx: ToolContext, _args: dict[str, Any]) -> dict[str, Any]:
    from app.ai.privacy import build_context

    context = build_context(ctx.session, ctx.user_id, ctx.now)
    day = local_date(ctx.session, ctx.user_id, ctx.now)
    plan = _plan_on(ctx.session, ctx.user_id, day)
    private = active_custom_day(ctx.session, ctx.user_id, day)
    if private is not None:
        view = day_out(ctx.session, private)
        return {
            **context.to_prompt(),
            "has_plan": True,
            "source": view.source,
            "completed": view.completed,
            "total": view.total,
        }
    return {**context.to_prompt(), "has_plan": plan is not None}


def get_plan_day(ctx: ToolContext, args: dict[str, Any]) -> dict[str, Any]:
    raw = args.get("date")
    day = (
        date.fromisoformat(raw)
        if isinstance(raw, str) and raw.strip()
        else local_date(ctx.session, ctx.user_id, ctx.now)
    )
    private = active_custom_day(ctx.session, ctx.user_id, day)
    if private is not None:
        view = day_out(ctx.session, private)
        # Free-text private recipe names are never sent through external AI tools.
        return {
            "date": day.isoformat(),
            "has_plan": True,
            "items": [],
            "source": view.source,
            "completed": view.completed,
            "total": view.total,
            "private_details": "Open Today or ask for today's plan directly.",
        }
    plan = _plan_on(ctx.session, ctx.user_id, day)
    if plan is None:
        return {"date": day.isoformat(), "has_plan": False, "items": []}
    index = (day - plan.date_from).days
    rows = list(
        ctx.session.scalars(
            select(MealPlanItem)
            .where(MealPlanItem.plan_id == plan.plan_id, MealPlanItem.day_index == index)
            .order_by(MealPlanItem.id)
        )
    )
    stored = summaries_for(ctx.session, ctx.user_id, [row.meal_id for row in rows], ctx.lang)
    items = [
        {
            "plan_item_id": row.id,
            "slot": row.slot,
            "meal_id": row.meal_id,
            "meal_name": stored[row.meal_id].summary.name if row.meal_id in stored else "",
            "logged": has_active_log(ctx.session, row.id),
        }
        for row in rows
    ]
    return {"date": day.isoformat(), "has_plan": True, "items": items}


def get_focus_meal(ctx: ToolContext, *, upcoming_only: bool = False) -> dict[str, Any] | None:
    """Use saved meal windows and unlogged plan items, not an AI-invented meal time.

    Only reads plans. Today's focus may be a current window or the next upcoming window.
    Include yesterday for overnight windows, and tomorrow when a plan exists.
    """
    profile = ctx.session.get(UserProfile, ctx.user_id)
    if profile is None:
        return None
    now = ctx.now.astimezone(zone(profile.timezone)).replace(second=0, microsecond=0, tzinfo=None)
    windows = {
        window.slot: window for window in meal_windows(profile.wake_time, profile.sleep_time)
    }
    candidates: list[tuple[bool, datetime, dict[str, Any]]] = []
    for offset in (-1, 0, 1):
        day = now.date() + timedelta(days=offset)
        items = get_plan_day(ctx, {"date": day.isoformat()})["items"]
        for item in items:
            window = windows.get(item["slot"])
            if window is None or item["logged"]:
                continue
            start = datetime.combine(day, window.start)
            end = datetime.combine(day, window.end)
            if end < start:
                end += timedelta(days=1)
            upcoming = now < start
            if now > end or (upcoming_only and not upcoming):
                continue
            candidates.append(
                (
                    upcoming,
                    start,
                    {
                        **item,
                        "date": day.isoformat(),
                        "starts_at": start.strftime("%H:%M"),
                        "upcoming": upcoming,
                    },
                )
            )
    if not candidates:
        return None
    return min(candidates, key=lambda candidate: (candidate[0], candidate[1]))[2]


def explain_plan_item(ctx: ToolContext, args: dict[str, Any]) -> dict[str, Any]:
    item_id = int(args.get("plan_item_id") or 0)
    row = ctx.session.get(MealPlanItem, item_id)
    plan = None if row is None else ctx.session.get(MealPlan, row.plan_id)
    if row is None or plan is None or plan.user_id != ctx.user_id:
        return {"error": "not_found"}
    return {
        "plan_item_id": row.id,
        "slot": row.slot,
        "meal_id": row.meal_id,
        "reason_codes": list(row.reason_codes),
    }


def find_meals(ctx: ToolContext, args: dict[str, Any]) -> dict[str, Any]:
    slot = args.get("slot")
    if slot is not None and (not isinstance(slot, str) or slot not in _SLOTS):
        return {"meals": [], "status": "invalid_slot"}
    slots = (slot,) if isinstance(slot, str) else _SLOTS
    query = normalize_search_text(str(args.get("query") or ""))
    max_kcal = args.get("max_kcal")
    preferences = load_user_preferences(ctx.session, ctx.user_id)
    from app.services.condition_limits import (
        ConditionConflictError,
        apply_general_limits,
        resolve_condition_limits,
    )

    try:
        # Keep the existing eligibility input unchanged pending nutrition-rule approval.
        limits = apply_general_limits(
            resolve_condition_limits(ctx.session, ctx.user_id, Decimal(2000))
        )
    except ConditionConflictError:
        return {"meals": [], "status": "condition_conflict"}
    facts = load_meal_facts(ctx.session)
    if not any(meal.is_active for meal in facts):
        return {"meals": [], "status": "no_active_catalog"}
    translated: dict[int, list[str]] = {}
    if query:
        for meal_id, name in ctx.session.execute(
            select(MealTranslation.meal_id, MealTranslation.name)
        ).tuples():
            translated.setdefault(meal_id, []).append(name)
    found: list[dict[str, Any]] = []
    for meal in facts:
        names = [meal.name, *translated.get(meal.meal_id, [])]
        if query and not any(query in normalize_search_text(name) for name in names):
            continue
        kcal = meal.amount("energy_kcal", Decimal(1))
        if max_kcal is not None and kcal is not None and kcal > Decimal(str(max_kcal)):
            continue
        eligible_slot = next(
            (
                candidate
                for candidate in slots
                if evaluate_meal(meal, preferences, candidate, limits).eligible
            ),
            None,
        )
        if eligible_slot is None:
            continue
        found.append(
            {
                "meal_id": meal.meal_id,
                "meal_name": meal.name,
                "kcal": None if kcal is None else int(kcal),
                "slot": eligible_slot,
            }
        )
        if len(found) == 5:
            break
    localized = summaries_for(
        ctx.session, ctx.user_id, [item["meal_id"] for item in found], ctx.lang
    )
    for item in found:
        stored = localized.get(item["meal_id"])
        if stored is not None:
            item["meal_name"] = stored.summary.name
    return {"meals": found, "status": "ok" if found else "no_matches"}


def propose_swap(ctx: ToolContext, args: dict[str, Any]) -> dict[str, Any]:
    item_id = int(args.get("plan_item_id") or 0)
    slot = args.get("slot")
    if not item_id and isinstance(slot, str):
        today = get_plan_day(ctx, {})["items"]
        candidates = [item for item in today if item["slot"] == slot and not item["logged"]]
        if len(candidates) != 1:
            return {"plan_item_id": 0, "options": [], "status": "choose_meal"}
        item_id = candidates[0]["plan_item_id"]
    if not item_id:
        return {"plan_item_id": 0, "options": [], "status": "choose_meal"}
    try:
        options = list_alternatives(ctx.session, ctx.user_id, item_id, ctx.lang)
    except Exception:
        return {"plan_item_id": item_id, "options": [], "status": "lookup_failed"}
    return {
        "plan_item_id": item_id,
        "options": [
            {"meal_id": option.meal.meal_id, "meal_name": option.meal.name, "kcal": option.kcal}
            for option in options[:5]
        ],
        "status": "ok" if options else "no_matches",
    }


def propose_log(ctx: ToolContext, args: dict[str, Any]) -> dict[str, Any]:
    return {
        "meal_id": args.get("meal_id"),
        "slot": args.get("slot") or "DINNER",
        "logged": False,
    }


def get_product(ctx: ToolContext, args: dict[str, Any]) -> dict[str, Any]:
    barcode = str(args.get("barcode") or "")
    try:
        from app.services.off_client import get_off_client

        view = lookup_product(ctx.session, ctx.user_id, barcode, ctx.now, get_off_client(), 7)
    except Exception:
        return {"found": False, "barcode": barcode}
    return {
        "found": True,
        "barcode": barcode,
        "grade": view.evaluation.grade,
        "reasons": [str(reason) for reason in view.evaluation.reasons],
    }


def get_readings_summary(ctx: ToolContext, args: dict[str, Any]) -> dict[str, Any]:
    days = int(args.get("days") or 7)
    start = ctx.now - timedelta(days=max(1, min(days, 30)))
    rows = ctx.session.execute(
        select(HealthReading).where(
            HealthReading.user_id == ctx.user_id, HealthReading.measured_at >= start
        )
    ).scalars()
    counts: Counter[str] = Counter()
    systolic: list[int] = []
    glucose: list[int] = []
    for row in rows:
        counts[classify(row).category.value] += 1
        if row.systolic is not None:
            systolic.append(row.systolic)
        if row.glucose_mgdl is not None:
            glucose.append(row.glucose_mgdl)
    summary: dict[str, Any] = {"days": days, "category_counts": dict(counts)}
    if systolic:
        summary["bp_mean_rounded"] = int(round(sum(systolic) / len(systolic), -1))
    if glucose:
        summary["glucose_mean_rounded"] = int(round(sum(glucose) / len(glucose), -1))
    return summary


HANDLERS = {
    "get_today_summary": get_today_summary,
    "get_plan_day": get_plan_day,
    "explain_plan_item": explain_plan_item,
    "find_meals": find_meals,
    "propose_swap": propose_swap,
    "propose_log": propose_log,
    "get_product": get_product,
    "get_readings_summary": get_readings_summary,
}

CARD_TYPES = {
    "find_meals": "meal_list",
    "propose_swap": "swap_proposal",
    "propose_log": "log_proposal",
    "get_product": "product",
    "get_readings_summary": "readings",
}


def run_tool(ctx: ToolContext, name: str, args: dict[str, Any]) -> dict[str, Any]:
    handler = HANDLERS.get(name)
    if handler is None:
        result: dict[str, Any] = {"error": "unknown_tool"}
    else:
        try:
            result = handler(ctx, args)
        except Exception as exc:
            if isinstance(exc, PrivacyViolationError):
                raise
            result = {"error": type(exc).__name__}
    assert_minimal(result)
    return result
