"""Versioned daily assignments and non-blocking health warnings for private plans."""

from collections.abc import Mapping, Sequence
from datetime import date, datetime, timedelta
from decimal import Decimal

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.api.schemas.common import NutrientTotals
from app.api.schemas.custom_meals import CustomMealInput
from app.api.schemas.custom_plans import (
    Activation,
    CustomDayOut,
    CustomPlanInput,
    CustomPlanOut,
    DayMealChange,
    PlannedMeal,
    PlannedMealOut,
    TemplateDay,
)
from app.db.models import (
    Allergen,
    ConsumptionLog,
    CustomPlan,
    CustomPlanDay,
    CustomPlanItem,
    DietaryTag,
    IngredientAllergen,
    IngredientTag,
    UserTarget,
)
from app.db.models.user import MealSlot
from app.services.common import InputRejectedError, measure, round_half_up, to_decimal
from app.services.condition_limits import (
    ConditionConflictError,
    ResolvedLimits,
    energy_share_percent,
    resolve_condition_limits,
)
from app.services.consumption import local_date
from app.services.custom_meal_logging import MANUAL_CODES, intersect_totals, per_serving
from app.services.custom_plan_selection import active_custom_day, lock_plan_selection
from app.services.meal_filter import load_user_preferences


class CustomPlanNotFoundError(LookupError):
    pass


class CustomPlanConflictError(InputRejectedError):
    pass


class CustomPlanWarningsError(InputRejectedError):
    def __init__(self, warnings: list[str]) -> None:
        self.warnings = warnings
        super().__init__("Review plan warnings before activating")


def owned_plan(session: Session, user_id: int, plan_id: int) -> CustomPlan:
    row = session.scalar(
        select(CustomPlan).where(
            CustomPlan.id == plan_id,
            CustomPlan.user_id == user_id,
        )
    )
    if row is None:
        raise CustomPlanNotFoundError("Custom plan not found")
    return row


def plan_out(row: CustomPlan) -> CustomPlanOut:
    return CustomPlanOut.model_validate(
        {
            "id": row.id,
            "name": row.name,
            "source": row.source,
            "target_kcal": row.target_kcal,
            "days": row.template,
        }
    )


def store_plan(
    session: Session, user_id: int, body: CustomPlanInput, row: CustomPlan | None = None
) -> CustomPlan:
    # Validate all referenced ingredients before persisting, including quantities.
    for day in body.days:
        for item in day.items:
            per_serving(session, item.meal)
            measure(item.servings, "servings")
    if body.target_kcal is not None:
        measure(body.target_kcal, "target_kcal")
    if row is None:
        row = CustomPlan(user_id=user_id, name=body.name, source=body.source, template=[])
        session.add(row)
    row.name = body.name
    row.source = body.source
    row.target_kcal = body.target_kcal
    row.template = [day.model_dump(mode="json") for day in body.days]
    session.flush()
    return row


def _limits(session: Session, user_id: int) -> ResolvedLimits | None:
    kcal = session.scalar(
        select(UserTarget.target_kcal).where(
            UserTarget.user_id == user_id,
            UserTarget.valid_to.is_(None),
        )
    )
    if kcal is None:
        return None
    try:
        return resolve_condition_limits(session, user_id, kcal)
    except ConditionConflictError:
        return None


def _warnings(
    session: Session, user_id: int, items: Sequence[PlannedMeal], limits: ResolvedLimits | None
) -> list[str]:
    prefs = load_user_preferences(session, user_id)
    warnings: set[str] = set()
    totals: list[dict[str, Decimal]] = []
    if limits is None:
        warnings.add("HEALTH_LIMITS_UNVERIFIED")
    for item in items:
        ids = {part.ingredient_id for part in item.meal.items if part.ingredient_id is not None}
        if not ids or any(part.ingredient_id is None for part in item.meal.items):
            warnings.add("INGREDIENT_SAFETY_UNVERIFIED:" + item.meal.name)
        if ids:
            allergens = session.execute(
                select(IngredientAllergen.allergen_id, Allergen.name_en)
                .join(Allergen, Allergen.allergen_id == IngredientAllergen.allergen_id)
                .where(IngredientAllergen.ingredient_id.in_(ids))
            ).all()
            warnings.update(
                "ALLERGEN:" + name for key, name in allergens if key in prefs.allergen_ids
            )
            if ids & prefs.excluded_ingredient_ids:
                warnings.add("EXCLUDED_INGREDIENT:" + item.meal.name)
            tags = set(
                session.scalars(
                    select(DietaryTag.code)
                    .join(
                        IngredientTag,
                        IngredientTag.tag_id == DietaryTag.tag_id,
                    )
                    .where(IngredientTag.ingredient_id.in_(ids))
                )
            )
            if limits is not None:
                warnings.update(
                    "CONDITION_TAG:" + tag
                    for tag in tags & (limits.avoid_tags | set(limits.limit_tags))
                )
        amount = measure(item.servings, "servings")
        nutrients = {
            code: value * amount for code, value in per_serving(session, item.meal).items()
        }
        totals.append(nutrients)
        if "energy_kcal" not in nutrients:
            warnings.add("NUTRITION_INCOMPLETE:" + item.meal.name)
        if limits is not None:
            for code, limit in limits.max_per_meal.items():
                value = nutrients.get(code)
                if value is None:
                    warnings.add("HEALTH_NUTRIENT_UNKNOWN:" + code)
                elif value > limit.value:
                    warnings.add("HEALTH_MEAL_LIMIT:" + code)
            for code, limit in limits.max_per_meal_percent_energy.items():
                energy, value = nutrients.get("energy_kcal"), nutrients.get(code)
                if energy is None or energy <= 0 or value is None:
                    warnings.add("HEALTH_NUTRIENT_UNKNOWN:" + code)
                elif energy_share_percent(code, value, energy) > limit.value:
                    warnings.add("HEALTH_MEAL_LIMIT:" + code)
    if limits is not None:
        summed = intersect_totals(totals)
        for code, limit in limits.max_per_day.items():
            value = summed.get(code)
            if value is None:
                warnings.add("HEALTH_NUTRIENT_UNKNOWN:" + code)
            elif value > limit.value:
                warnings.add("HEALTH_DAY_LIMIT:" + code)
    return sorted(warnings)


def plan_warnings(session: Session, user_id: int, days: Sequence[TemplateDay]) -> list[str]:
    limits = _limits(session, user_id)
    return sorted(
        {warning for day in days for warning in _warnings(session, user_id, day.items, limits)}
    )


def _item(session: Session, day_id: int, item: PlannedMeal) -> CustomPlanItem:
    return CustomPlanItem(
        day_id=day_id,
        slot=item.slot.value,
        clock_time=item.clock_time,
        servings=item.servings,
        recipe=item.meal.model_dump(mode="json"),
        per_serving={code: str(value) for code, value in per_serving(session, item.meal).items()},
    )


def _items(session: Session, day_id: int) -> list[CustomPlanItem]:
    return list(
        session.scalars(
            select(CustomPlanItem)
            .where(
                CustomPlanItem.day_id == day_id,
                CustomPlanItem.removed.is_(False),
            )
            .order_by(CustomPlanItem.clock_time.asc().nulls_last(), CustomPlanItem.id)
        )
    )


def _check_changeable(session: Session, user_id: int, day: date) -> None:
    # Refuse changing the plan after logging a planned meal on this date.
    if (
        session.scalar(
            select(ConsumptionLog.id)
            .where(
                ConsumptionLog.user_id == user_id,
                ConsumptionLog.log_date == day,
                ConsumptionLog.deleted_at.is_(None),
                (
                    ConsumptionLog.plan_item_id.is_not(None)
                    | ConsumptionLog.custom_plan_item_id.is_not(None)
                ),
            )
            .limit(1)
        )
        is not None
    ):
        raise CustomPlanConflictError("A planned meal was logged; select a later activation date")


def activate(
    session: Session, user_id: int, plan_id: int, body: Activation, now: datetime
) -> list[CustomPlanDay]:
    lock_plan_selection(session, user_id)
    today = local_date(session, user_id, now)
    if body.start_date < today or body.start_date > today + timedelta(days=365):
        raise InputRejectedError("Activation must start today or within the next 365 days")
    plan = owned_plan(session, user_id, plan_id)
    template = plan_out(plan).days
    if body.duration_days > len(template) and not body.repeat:
        raise InputRejectedError("Enable repetition or supply more template days")
    warnings = plan_warnings(session, user_id, template)
    if warnings and not body.acknowledge_warnings:
        raise CustomPlanWarningsError(warnings)
    dates = [body.start_date + timedelta(days=i) for i in range(body.duration_days)]
    for day in dates:
        _check_changeable(session, user_id, day)
        previous = active_custom_day(session, user_id, day)
        if previous is not None:
            previous.active = False
    session.flush()
    result = []
    for i, day in enumerate(dates):
        row = CustomPlanDay(
            user_id=user_id,
            plan_id=plan.id,
            day=day,
            active=True,
            name=plan.name,
            source=plan.source,
            target_kcal=plan.target_kcal,
        )
        session.add(row)
        session.flush()
        session.add_all(_item(session, row.id, item) for item in template[i % len(template)].items)
        result.append(row)
    session.flush()
    return result


def return_to_system(session: Session, user_id: int, start: date, now: datetime) -> None:
    lock_plan_selection(session, user_id)
    if start < local_date(session, user_id, now):
        raise InputRejectedError("Historical plan assignments cannot be changed")
    rows = list(
        session.scalars(
            select(CustomPlanDay).where(
                CustomPlanDay.user_id == user_id,
                CustomPlanDay.active.is_(True),
                CustomPlanDay.day >= start,
            )
        )
    )
    for row in rows:
        _check_changeable(session, user_id, row.day)
    for row in rows:
        row.active = False
    session.flush()


def change_day(
    session: Session, user_id: int, day: date, body: DayMealChange, now: datetime
) -> CustomPlanDay:
    lock_plan_selection(session, user_id)
    if day < local_date(session, user_id, now):
        raise InputRejectedError("Historical plan assignments cannot be changed")
    row = active_custom_day(session, user_id, day)
    if row is None:
        raise CustomPlanNotFoundError("No active custom plan on this date")
    items = _items(session, row.id)
    replaced = None
    if body.replace_item_id is not None:
        replaced = next((item for item in items if item.id == body.replace_item_id), None)
        if replaced is None:
            raise CustomPlanNotFoundError("Plan item not found")
        if (
            session.scalar(
                select(ConsumptionLog.id)
                .where(
                    ConsumptionLog.custom_plan_item_id == replaced.id,
                    ConsumptionLog.deleted_at.is_(None),
                )
                .limit(1)
            )
            is not None
        ):
            raise CustomPlanConflictError("Cannot replace an already consumed meal")
    elif len(items) >= 20:
        raise InputRejectedError("A day can have at most 20 meals")
    desired = [
        PlannedMeal(
            meal=CustomMealInput.model_validate(i.recipe),
            slot=MealSlot(i.slot),
            clock_time=i.clock_time,
            servings=i.servings,
        )
        for i in items
        if i is not replaced
    ]
    warnings = _warnings(session, user_id, [*desired, body.item], _limits(session, user_id))
    if warnings and not body.acknowledge_warnings:
        raise CustomPlanWarningsError(warnings)
    if replaced is not None:
        replaced.removed = True
    session.add(_item(session, row.id, body.item))
    session.flush()
    return row


def _nutrients(values: Mapping[str, Decimal]) -> NutrientTotals:
    return NutrientTotals(
        **{
            field: None if code not in values else float(round_half_up(values[code], 3))
            for field, code in MANUAL_CODES.items()
        }
    )


def day_out(session: Session, row: CustomPlanDay) -> CustomDayOut:
    items = _items(session, row.id)
    logs = {
        log.custom_plan_item_id: log
        for log in session.scalars(
            select(ConsumptionLog).where(
                ConsumptionLog.user_id == row.user_id,
                ConsumptionLog.custom_plan_item_id.in_([item.id for item in items]),
                ConsumptionLog.deleted_at.is_(None),
            )
        )
    }
    totals = []
    views = []
    for item in items:
        values = {
            code: Decimal(value) * to_decimal(item.servings)
            for code, value in item.per_serving.items()
        }
        totals.append(values)
        log = logs.get(item.id)
        views.append(
            PlannedMealOut.model_validate(
                {
                    "id": item.id,
                    "meal": item.recipe,
                    "slot": item.slot,
                    "clock_time": item.clock_time,
                    "servings": item.servings,
                    "nutrients": _nutrients(values),
                    "log_id": None if log is None else log.id,
                    "consumed_servings": None if log is None else log.servings_consumed,
                }
            )
        )
    return CustomDayOut.model_validate(
        {
            "id": row.id,
            "plan_id": row.plan_id,
            "date": row.day,
            "name": row.name,
            "source": row.source,
            "target_kcal": row.target_kcal,
            "items": views,
            "completed": len(logs),
            "total": len(items),
            "totals": _nutrients(intersect_totals(totals)),
        }
    )
