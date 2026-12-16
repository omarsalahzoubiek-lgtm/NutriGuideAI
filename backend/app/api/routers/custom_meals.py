"""Authenticated private meal library. Does not change the system planner."""

from fastapi import APIRouter, Depends, Query, Request, Response
from sqlalchemy import select

from app.api.deps import CurrentUser, DbSession, Lang, Now, get_current_user
from app.api.errors import PROBLEM_RESPONSES, ApiError, error_codes
from app.api.limiting import DEFAULT_RATE_LIMIT, limiter, plan_generation_key
from app.api.routers.consumption import _out as consumption_out
from app.api.schemas.common import NutrientTotals
from app.api.schemas.consumption import ConsumptionLogOut
from app.api.schemas.custom_meals import (
    CustomMealInput,
    CustomMealLogInput,
    CustomMealOut,
    CustomMealPreview,
)
from app.db.models import CustomMeal, Nutrient
from app.services.consumption import LogStatus
from app.services.custom_meal_logging import (
    MANUAL_CODES,
    CustomMealNotFoundError,
    log_custom_meal,
    per_serving,
    validate_recipe_items,
)
from app.services.logging_requests import _one, ensure_log_instant

router = APIRouter(tags=["custom-meals"], dependencies=[Depends(get_current_user)])


def _owned(session: DbSession, user_id: int, meal_id: int) -> CustomMeal:
    row = session.scalar(
        select(CustomMeal).where(CustomMeal.id == meal_id, CustomMeal.user_id == user_id)
    )
    if row is None:
        raise ApiError(404, "CUSTOM_MEAL_NOT_FOUND", "Custom meal not found")
    return row


def _out(row: CustomMeal) -> CustomMealOut:
    return CustomMealOut.model_validate({**row.recipe, "id": row.id, "name": row.name})


@router.get(
    "/custom-meals",
    response_model=list[CustomMealOut],
    responses=PROBLEM_RESPONSES,
    description=(
        "List saved recipes for the authenticated user.\n"
        + error_codes("UNAUTHORIZED", "VALIDATION_ERROR")
    ),
)
def list_custom_meals(
    session: DbSession,
    user_id: CurrentUser,
    limit: int = Query(default=50, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
) -> list[CustomMealOut]:
    rows = session.scalars(
        select(CustomMeal)
        .where(CustomMeal.user_id == user_id)
        .order_by(CustomMeal.id.desc())
        .offset(offset)
        .limit(limit)
    )
    return [_out(row) for row in rows]


@router.post(
    "/custom-meals",
    status_code=201,
    response_model=CustomMealOut,
    responses=PROBLEM_RESPONSES,
    description=(
        "Save a private recipe without recording consumption.\n"
        + error_codes("UNAUTHORIZED", "VALIDATION_ERROR")
    ),
)
def create_custom_meal(
    body: CustomMealInput, session: DbSession, user_id: CurrentUser
) -> CustomMealOut:
    validate_recipe_items(session, body)
    row = CustomMeal(
        user_id=user_id, name=body.name, recipe=body.model_dump(mode="json", exclude={"name"})
    )
    session.add(row)
    session.flush()
    result = _out(row)
    session.commit()
    return result


@router.put(
    "/custom-meals/{meal_id}",
    response_model=CustomMealOut,
    responses=PROBLEM_RESPONSES,
    description=(
        "Replace a saved recipe without rewriting earlier logs.\n"
        + error_codes("UNAUTHORIZED", "VALIDATION_ERROR", "CUSTOM_MEAL_NOT_FOUND")
    ),
)
def update_custom_meal(
    meal_id: int, body: CustomMealInput, session: DbSession, user_id: CurrentUser
) -> CustomMealOut:
    row = _owned(session, user_id, meal_id)
    validate_recipe_items(session, body)
    row.name = body.name
    row.recipe = body.model_dump(mode="json", exclude={"name"})
    result = _out(row)
    session.commit()
    return result


@router.delete(
    "/custom-meals/{meal_id}",
    status_code=204,
    response_model=None,
    responses=PROBLEM_RESPONSES,
    description=(
        "Remove a saved recipe. Past logs retain their snapshots.\n"
        + error_codes("UNAUTHORIZED", "VALIDATION_ERROR", "CUSTOM_MEAL_NOT_FOUND")
    ),
)
def delete_custom_meal(meal_id: int, session: DbSession, user_id: CurrentUser) -> None:
    session.delete(_owned(session, user_id, meal_id))
    session.commit()


@router.post(
    "/custom-meals/preview",
    response_model=CustomMealPreview,
    responses=PROBLEM_RESPONSES,
    description=(
        "Preview one serving. Unknown nutrient values remain null.\n"
        + error_codes("UNAUTHORIZED", "VALIDATION_ERROR", "INGREDIENT_NOT_FOUND", "RATE_LIMITED")
    ),
)
@limiter.limit(DEFAULT_RATE_LIMIT, key_func=plan_generation_key)
def preview_custom_meal(
    request: Request,
    body: CustomMealInput,
    session: DbSession,
    user_id: CurrentUser,
) -> CustomMealPreview:
    del request, user_id
    base = per_serving(session, body)
    required = set(session.scalars(select(Nutrient.code).where(Nutrient.is_mandatory)))
    return CustomMealPreview(
        nutrients=NutrientTotals(
            **{
                field: None if code not in base else float(base[code])
                for field, code in MANUAL_CODES.items()
            }
        ),
        complete=bool(required) and required.issubset(base),
    )


@router.post(
    "/custom-meal-logs",
    status_code=201,
    response_model=ConsumptionLogOut,
    responses=PROBLEM_RESPONSES,
    description=(
        "Log a private meal using a stable client UUID.\n"
        + error_codes(
            "UNAUTHORIZED",
            "VALIDATION_ERROR",
            "RATE_LIMITED",
            "PROFILE_NOT_FOUND",
            "CLOCK_SKEW",
            "CLIENT_UUID_CONFLICT",
            "PLAN_ITEM_NOT_FOUND",
            "PLAN_ITEM_ALREADY_LOGGED",
            "CUSTOM_MEAL_NOT_FOUND",
            "INGREDIENT_NOT_FOUND",
        )
    ),
)
@limiter.limit(DEFAULT_RATE_LIMIT, key_func=plan_generation_key)
def create_custom_meal_log(
    request: Request,
    response: Response,
    body: CustomMealLogInput,
    session: DbSession,
    user_id: CurrentUser,
    now: Now,
    lang: Lang,
) -> ConsumptionLogOut:
    del request
    # Apply the existing clock-skew and local-day rules.
    ensure_log_instant(session, user_id, body.consumed_at, now)
    try:
        result = log_custom_meal(session, user_id, body, now)
    except CustomMealNotFoundError:
        raise ApiError(404, "CUSTOM_MEAL_NOT_FOUND", "Custom meal not found") from None
    view = consumption_out(_one(session, result, lang))
    session.commit()
    if result.status is LogStatus.DUPLICATE:
        response.status_code = 200
    return view
