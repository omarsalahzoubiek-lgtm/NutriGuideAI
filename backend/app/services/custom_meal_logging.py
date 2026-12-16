"""Private meal nutrition and ledger writes. No recommendation or target changes."""

from __future__ import annotations

from collections.abc import Mapping, Sequence
from datetime import UTC, datetime
from decimal import Decimal
from typing import Any, Final
from uuid import UUID

from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.api.schemas.custom_meals import CustomMealInput, CustomMealLogInput
from app.db.models import (
    ConsumptionLog,
    CustomMeal,
    CustomPlanDay,
    CustomPlanItem,
    FoodNutrient,
    Ingredient,
    Nutrient,
)
from app.services.common import InputRejectedError, measure, round_half_up, to_decimal
from app.services.consumption import (
    SNAPSHOT_NUTRIENTS_KEY,
    SNAPSHOT_VERSION_KEY,
    ClientUuidConflictError,
    LogNotFoundError,
    LogResult,
    LogStatus,
    PlanItemAlreadyLoggedError,
    PlanItemNotFoundError,
    checked_slot,
    local_date,
)
from app.services.custom_plan_selection import lock_plan_selection
from app.services.dish_logging import IngredientNotFoundError

MANUAL_CODES: Final = {
    "kcal": "energy_kcal",
    "protein_g": "protein",
    "carb_g": "carbohydrate",
    "fat_g": "total_fat",
    "fiber_g": "fiber",
    "sodium_mg": "sodium",
    "sugars_g": "sugars",
    "saturated_fat_g": "saturated_fat",
}
_VERSION = "custom_v1"


def intersect_totals(parts: Sequence[Mapping[str, Decimal]]) -> dict[str, Decimal]:
    """A nutrient is known only if every component has a value for it."""
    if not parts:
        return {}
    known = set(parts[0])
    for part in parts[1:]:
        known.intersection_update(part)
    return {code: sum((part[code] for part in parts), Decimal(0)) for code in known}


def validate_recipe_items(session: Session, body: CustomMealInput) -> None:
    """Keep the saved recipe usable by the preview and the ledger."""
    for item in body.items:
        measure(item.grams, "grams")
    ids = {item.ingredient_id for item in body.items if item.ingredient_id is not None}
    if ids:
        found = set(
            session.scalars(
                select(Ingredient.ingredient_id).where(Ingredient.ingredient_id.in_(ids))
            )
        )
        if ids != found:
            raise InputRejectedError("Unknown ingredient")


def per_serving(session: Session, meal: CustomMealInput) -> dict[str, Decimal]:
    if meal.mode == "NAME_ONLY":
        return {}
    if meal.mode == "MANUAL":
        assert meal.nutrients is not None
        return {
            code: to_decimal(value)
            for field, code in MANUAL_CODES.items()
            if (value := getattr(meal.nutrients, field)) is not None
        }

    parts: list[dict[str, Decimal]] = []
    for item in meal.items:
        grams = measure(item.grams, "grams")
        if grams <= 0:
            raise InputRejectedError("grams must be positive")
        if item.ingredient_id is None:
            parts.append({})
            continue
        ingredient = session.get(Ingredient, item.ingredient_id)
        if ingredient is None:
            raise IngredientNotFoundError("Unknown ingredient")
        if ingredient.default_food_id is None:
            parts.append({})
            continue
        rows = session.execute(
            select(Nutrient.code, FoodNutrient.amount_per_100g)
            .join(FoodNutrient, FoodNutrient.nutrient_id == Nutrient.nutrient_id)
            .where(FoodNutrient.food_id == ingredient.default_food_id)
        ).all()
        parts.append({code: to_decimal(amount) * grams / 100 for code, amount in rows})
    return intersect_totals(parts)


def _servings(value: float) -> Decimal:
    amount = measure(value, "servings")
    if not Decimal("0.001") <= amount <= 10:
        raise InputRejectedError("servings must be between 0.001 and 10")
    return amount


def snapshot(
    meal: CustomMealInput,
    base: Mapping[str, Decimal],
    servings: Decimal,
    request: dict[str, Any],
) -> dict[str, Any]:
    return {
        SNAPSHOT_VERSION_KEY: _VERSION,
        SNAPSHOT_NUTRIENTS_KEY: {
            code: str(round_half_up(value * servings, 3)) for code, value in sorted(base.items())
        },
        "custom_recipe": meal.model_dump(mode="json"),
        "custom_per_serving": {code: str(value) for code, value in sorted(base.items())},
        "custom_request": request,
    }


def _duplicate(
    session: Session,
    user_id: int,
    key: UUID,
    request: dict[str, Any],
) -> LogResult | None:
    row = session.scalar(select(ConsumptionLog).where(ConsumptionLog.client_uuid == key))
    if row is None:
        return None
    if (
        row.user_id != user_id
        or not row.is_custom
        or row.nutrients_snapshot.get("custom_request") != request
    ):
        raise ClientUuidConflictError("client_uuid already belongs to different content")
    return LogResult(row, LogStatus.DUPLICATE)


def _insert(
    session: Session,
    row: ConsumptionLog,
    request: dict[str, Any],
    old: ConsumptionLog | None = None,
) -> LogResult:
    # Savepoint makes a concurrent retry safe under the unique client_uuid constraint.
    key = row.client_uuid
    assert key is not None
    user_id = row.user_id
    try:
        with session.begin_nested():
            if old is not None:
                old.deleted_at = row.created_at
                session.flush()
            session.add(row)
            session.flush()
    except IntegrityError:
        duplicate = _duplicate(session, user_id, key, request)
        if duplicate is not None:
            return duplicate
        raise
    return LogResult(row, LogStatus.CREATED)


def log_custom_meal(
    session: Session,
    user_id: int,
    body: CustomMealLogInput,
    now: datetime,
) -> LogResult:
    amount = _servings(body.servings)
    consumed_at = body.consumed_at.astimezone(UTC)
    slot = checked_slot(None if body.slot is None else body.slot.value)
    request = body.model_dump(mode="json", exclude={"client_uuid"})
    request["consumed_at"] = consumed_at.isoformat()
    request["operation"] = "create"
    duplicate = _duplicate(session, user_id, body.client_uuid, request)
    if duplicate is not None:
        return duplicate

    planned = None
    base: dict[str, Decimal] | None = None
    if body.custom_plan_item_id is not None:
        lock_plan_selection(session, user_id)
        duplicate = _duplicate(session, user_id, body.client_uuid, request)
        if duplicate is not None:
            return duplicate
        match = session.execute(
            select(CustomPlanItem, CustomPlanDay)
            .join(
                CustomPlanDay,
                CustomPlanDay.id == CustomPlanItem.day_id,
            )
            .where(
                CustomPlanItem.id == body.custom_plan_item_id,
                CustomPlanDay.user_id == user_id,
                CustomPlanDay.active.is_(True),
                CustomPlanItem.removed.is_(False),
            )
        ).one_or_none()
        if match is None:
            raise PlanItemNotFoundError("Custom plan item not found or inactive")
        planned, day = match
        if day.day != local_date(session, user_id, consumed_at):
            raise InputRejectedError("Plan item must be logged on its assigned date")
        if slot is not None and slot != planned.slot:
            raise InputRejectedError("Plan item slot cannot be changed")
        slot = planned.slot
        if (
            session.scalar(
                select(ConsumptionLog.id)
                .where(
                    ConsumptionLog.custom_plan_item_id == planned.id,
                    ConsumptionLog.deleted_at.is_(None),
                )
                .limit(1)
            )
            is not None
        ):
            raise PlanItemAlreadyLoggedError("Custom plan item already logged")
        meal = CustomMealInput.model_validate(planned.recipe)
        base = {code: Decimal(value) for code, value in planned.per_serving.items()}
    elif body.custom_meal_id is not None:
        saved = session.scalar(
            select(CustomMeal).where(
                CustomMeal.id == body.custom_meal_id,
                CustomMeal.user_id == user_id,
            )
        )
        if saved is None:
            # Same response for nonexistent and someone else's recipe.
            raise CustomMealNotFoundError("Custom meal not found")
        meal = CustomMealInput.model_validate({**saved.recipe, "name": saved.name})
    else:
        assert body.meal is not None
        meal = body.meal

    row = ConsumptionLog(
        user_id=user_id,
        consumed_at=consumed_at,
        log_date=local_date(session, user_id, consumed_at),
        slot=slot,
        servings_consumed=float(amount),
        grams_consumed=None,
        meal_id=None,
        food_id=None,
        plan_item_id=None,
        custom_plan_item_id=None if planned is None else planned.id,
        entry_label=meal.name,
        entry_group=body.client_uuid,
        client_uuid=body.client_uuid,
        created_at=now,
        is_custom=True,
        nutrients_snapshot=snapshot(
            meal,
            per_serving(session, meal) if base is None else base,
            amount,
            request,
        ),
    )
    return _insert(session, row, request)


class CustomMealNotFoundError(LookupError):
    pass


def correct_custom_meal(
    session: Session,
    user_id: int,
    log_id: int,
    *,
    new_client_uuid: UUID,
    now: datetime,
    servings_consumed: float | None = None,
    consumed_at: datetime | None = None,
    slot: str | None = None,
) -> LogResult:
    lock_plan_selection(session, user_id)
    old = session.scalar(
        select(ConsumptionLog)
        .where(
            ConsumptionLog.id == log_id,
            ConsumptionLog.user_id == user_id,
            ConsumptionLog.is_custom.is_(True),
        )
        .with_for_update()
        .execution_options(populate_existing=True)
    )
    if old is None:
        raise LogNotFoundError("Custom consumption log not found")
    if servings_consumed is None and consumed_at is None and slot is None:
        raise InputRejectedError("Correction requires a changed field")
    assert old.servings_consumed is not None
    amount = _servings(old.servings_consumed if servings_consumed is None else servings_consumed)
    when = (old.consumed_at if consumed_at is None else consumed_at).astimezone(UTC)
    new_slot = old.slot if slot is None else checked_slot(slot)
    if old.custom_plan_item_id is not None and (
        local_date(session, user_id, when) != old.log_date or new_slot != old.slot
    ):
        raise InputRejectedError("Custom plan log must keep its assigned date and slot")
    request = {
        "operation": "correct",
        "old_log_id": log_id,
        "servings": str(amount.normalize()),
        "consumed_at": when.isoformat(),
        "slot": new_slot,
    }
    duplicate = _duplicate(session, user_id, new_client_uuid, request)
    if duplicate is not None:
        return duplicate
    if old.deleted_at is not None:
        raise LogNotFoundError("Custom consumption log is no longer active")

    # Corrections use the original recipe and per-serving snapshot, never the live library.
    data = old.nutrients_snapshot
    meal = CustomMealInput.model_validate(data["custom_recipe"])
    base = {code: Decimal(value) for code, value in data["custom_per_serving"].items()}
    row = ConsumptionLog(
        user_id=user_id,
        consumed_at=when,
        log_date=local_date(session, user_id, when),
        slot=new_slot,
        servings_consumed=float(amount),
        grams_consumed=None,
        meal_id=None,
        food_id=None,
        plan_item_id=None,
        entry_label=old.entry_label,
        custom_plan_item_id=old.custom_plan_item_id,
        entry_group=new_client_uuid,
        client_uuid=new_client_uuid,
        created_at=now,
        is_custom=True,
        nutrients_snapshot=snapshot(meal, base, amount, request),
    )
    return _insert(session, row, request, old)
