"""Private plan APIs; no external AI or provider required for the core workflow."""

from datetime import date

from fastapi import APIRouter, Depends, Query
from sqlalchemy import select

from app.api.deps import CurrentUser, DbSession, Now, get_current_user
from app.api.errors import PROBLEM_RESPONSES, ApiError, error_codes
from app.api.schemas.custom_plans import (
    Activation,
    CustomDayOut,
    CustomPlanInput,
    CustomPlanOut,
    DayMealChange,
    PlanWarnings,
    ReturnToSystem,
)
from app.db.models import CustomPlan
from app.services.custom_plan_selection import active_custom_day
from app.services.custom_plans import (
    CustomPlanConflictError,
    CustomPlanNotFoundError,
    CustomPlanWarningsError,
    activate,
    change_day,
    day_out,
    owned_plan,
    plan_out,
    plan_warnings,
    return_to_system,
    store_plan,
)

router = APIRouter(tags=["custom-plans"], dependencies=[Depends(get_current_user)])


@router.get(
    "/custom-plans",
    response_model=list[CustomPlanOut],
    responses=PROBLEM_RESPONSES,
    description=(
        "List private plan templates, newest first.\n"
        + error_codes("UNAUTHORIZED", "VALIDATION_ERROR")
    ),
)
def list_custom_plans(
    session: DbSession, user_id: CurrentUser, limit: int = Query(default=50, ge=1, le=100)
) -> list[CustomPlanOut]:
    return [
        plan_out(row)
        for row in session.scalars(
            select(CustomPlan)
            .where(
                CustomPlan.user_id == user_id,
            )
            .order_by(CustomPlan.id.desc())
            .limit(limit)
        )
    ]


@router.post(
    "/custom-plans",
    status_code=201,
    response_model=CustomPlanOut,
    responses=PROBLEM_RESPONSES,
    description=(
        "Save a plan template without activating it.\n"
        + error_codes("UNAUTHORIZED", "VALIDATION_ERROR", "INGREDIENT_NOT_FOUND")
    ),
)
def create_custom_plan(
    body: CustomPlanInput, session: DbSession, user_id: CurrentUser
) -> CustomPlanOut:
    result = plan_out(store_plan(session, user_id, body))
    session.commit()
    return result


@router.put(
    "/custom-plans/{plan_id}",
    response_model=CustomPlanOut,
    responses=PROBLEM_RESPONSES,
    description=(
        "Replace a private template without changing assigned days.\n"
        + error_codes(
            "UNAUTHORIZED", "VALIDATION_ERROR", "CUSTOM_PLAN_NOT_FOUND", "INGREDIENT_NOT_FOUND"
        )
    ),
)
def update_custom_plan(
    plan_id: int, body: CustomPlanInput, session: DbSession, user_id: CurrentUser
) -> CustomPlanOut:
    try:
        row = owned_plan(session, user_id, plan_id)
    except CustomPlanNotFoundError:
        raise ApiError(404, "CUSTOM_PLAN_NOT_FOUND", "Custom plan not found") from None
    result = plan_out(store_plan(session, user_id, body, row))
    session.commit()
    return result


@router.post(
    "/custom-plans/warnings",
    response_model=PlanWarnings,
    responses=PROBLEM_RESPONSES,
    description=(
        "Check a template for warnings without changing assignments.\n"
        + error_codes(
            "UNAUTHORIZED", "VALIDATION_ERROR", "PROFILE_NOT_FOUND", "INGREDIENT_NOT_FOUND"
        )
    ),
)
def preview_custom_plan_warnings(
    body: CustomPlanInput, session: DbSession, user_id: CurrentUser
) -> PlanWarnings:
    return PlanWarnings(warnings=plan_warnings(session, user_id, body.days))


@router.post(
    "/custom-plans/{plan_id}/activate",
    response_model=list[CustomDayOut],
    responses=PROBLEM_RESPONSES,
    description=(
        "Assign the template to local dates. Review warning reasons before acknowledging.\n"
        + error_codes(
            "UNAUTHORIZED",
            "VALIDATION_ERROR",
            "CUSTOM_PLAN_NOT_FOUND",
            "CUSTOM_PLAN_WARNINGS",
            "CUSTOM_PLAN_CONFLICT",
            "PROFILE_NOT_FOUND",
            "INGREDIENT_NOT_FOUND",
        )
    ),
)
def activate_custom_plan(
    plan_id: int, body: Activation, session: DbSession, user_id: CurrentUser, now: Now
) -> list[CustomDayOut]:
    try:
        result = [day_out(session, row) for row in activate(session, user_id, plan_id, body, now)]
    except CustomPlanWarningsError as exc:
        raise ApiError(
            409, "CUSTOM_PLAN_WARNINGS", "Review warnings", reasons=exc.warnings
        ) from None
    except CustomPlanConflictError as exc:
        raise ApiError(409, "CUSTOM_PLAN_CONFLICT", str(exc)) from None
    except CustomPlanNotFoundError:
        raise ApiError(404, "CUSTOM_PLAN_NOT_FOUND", "Custom plan not found") from None
    session.commit()
    return result


@router.get(
    "/custom-plan-days/{day}",
    response_model=CustomDayOut | None,
    responses=PROBLEM_RESPONSES,
    description=(
        "Return the active private plan for this day, or null.\n"
        + error_codes("UNAUTHORIZED", "VALIDATION_ERROR")
    ),
)
def get_custom_plan_day(day: date, session: DbSession, user_id: CurrentUser) -> CustomDayOut | None:
    row = active_custom_day(session, user_id, day)
    return None if row is None else day_out(session, row)


@router.post(
    "/custom-plan-days/{day}/meals",
    response_model=CustomDayOut,
    responses=PROBLEM_RESPONSES,
    description=(
        "Add or replace an unlogged item on the selected private day.\n"
        + error_codes(
            "UNAUTHORIZED",
            "VALIDATION_ERROR",
            "CUSTOM_PLAN_NOT_FOUND",
            "CUSTOM_PLAN_WARNINGS",
            "CUSTOM_PLAN_CONFLICT",
            "PROFILE_NOT_FOUND",
            "INGREDIENT_NOT_FOUND",
        )
    ),
)
def change_custom_plan_day(
    day: date, body: DayMealChange, session: DbSession, user_id: CurrentUser, now: Now
) -> CustomDayOut:
    try:
        result = day_out(session, change_day(session, user_id, day, body, now))
    except CustomPlanWarningsError as exc:
        raise ApiError(
            409, "CUSTOM_PLAN_WARNINGS", "Review warnings", reasons=exc.warnings
        ) from None
    except CustomPlanConflictError as exc:
        raise ApiError(409, "CUSTOM_PLAN_CONFLICT", str(exc)) from None
    except CustomPlanNotFoundError:
        raise ApiError(404, "CUSTOM_PLAN_NOT_FOUND", "Custom plan not found") from None
    session.commit()
    return result


@router.post(
    "/custom-plans/return-to-system",
    status_code=204,
    response_model=None,
    responses=PROBLEM_RESPONSES,
    description=(
        "Deactivate private plans from the selected local day onwards.\n"
        + error_codes(
            "UNAUTHORIZED", "VALIDATION_ERROR", "CUSTOM_PLAN_CONFLICT", "PROFILE_NOT_FOUND"
        )
    ),
)
def restore_system_plan(
    body: ReturnToSystem, session: DbSession, user_id: CurrentUser, now: Now
) -> None:
    try:
        return_to_system(session, user_id, body.start_date, now)
    except CustomPlanConflictError as exc:
        raise ApiError(409, "CUSTOM_PLAN_CONFLICT", str(exc)) from None
    session.commit()
