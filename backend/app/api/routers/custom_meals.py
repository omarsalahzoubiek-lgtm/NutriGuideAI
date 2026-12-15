"""Authenticated private meal library. Does not change the system planner."""
from fastapi import APIRouter, Depends, Query
from sqlalchemy import select

from app.api.deps import CurrentUser, DbSession, get_current_user
from app.api.errors import PROBLEM_RESPONSES, ApiError
from app.api.schemas.custom_meals import CustomMealInput, CustomMealOut
from app.db.models import CustomMeal, Ingredient

router = APIRouter(tags=["custom-meals"], dependencies=[Depends(get_current_user)])


def _owned(session: DbSession, user_id: int, meal_id: int) -> CustomMeal:
    row = session.scalar(
        select(CustomMeal).where(CustomMeal.id == meal_id, CustomMeal.user_id == user_id)
    )
    if row is None:
        raise ApiError(404, "CUSTOM_MEAL_NOT_FOUND", "Custom meal not found")
    return row


def _validate_items(session: DbSession, body: CustomMealInput) -> None:
    ids = {item.ingredient_id for item in body.items if item.ingredient_id is not None}
    if ids:
        found = set(session.scalars(select(Ingredient.ingredient_id).where(
            Ingredient.ingredient_id.in_(ids)
        )))
        if ids != found:
            raise ApiError(422, "VALIDATION_ERROR", "Unknown ingredient")


def _out(row: CustomMeal) -> CustomMealOut:
    return CustomMealOut.model_validate({**row.recipe, "id": row.id, "name": row.name})


@router.get("/custom-meals", response_model=list[CustomMealOut], responses=PROBLEM_RESPONSES)
def list_custom_meals(
    session: DbSession, user_id: CurrentUser,
    limit: int = Query(default=50, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
) -> list[CustomMealOut]:
    rows = session.scalars(
        select(CustomMeal).where(CustomMeal.user_id == user_id)
        .order_by(CustomMeal.id.desc()).offset(offset).limit(limit)
    )
    return [_out(row) for row in rows]


@router.post("/custom-meals", status_code=201, response_model=CustomMealOut,
             responses=PROBLEM_RESPONSES)
def create_custom_meal(
    body: CustomMealInput, session: DbSession, user_id: CurrentUser
) -> CustomMealOut:
    _validate_items(session, body)
    row = CustomMeal(user_id=user_id, name=body.name,
                     recipe=body.model_dump(mode="json", exclude={"name"}))
    session.add(row)
    session.flush()
    result = _out(row)
    session.commit()
    return result


@router.put("/custom-meals/{meal_id}", response_model=CustomMealOut,
            responses=PROBLEM_RESPONSES)
def update_custom_meal(
    meal_id: int, body: CustomMealInput, session: DbSession, user_id: CurrentUser
) -> CustomMealOut:
    row = _owned(session, user_id, meal_id)
    _validate_items(session, body)
    row.name = body.name
    row.recipe = body.model_dump(mode="json", exclude={"name"})
    result = _out(row)
    session.commit()
    return result


@router.delete("/custom-meals/{meal_id}", status_code=204, response_model=None,
               responses=PROBLEM_RESPONSES)
def delete_custom_meal(meal_id: int, session: DbSession, user_id: CurrentUser) -> None:
    session.delete(_owned(session, user_id, meal_id))
    session.commit()
