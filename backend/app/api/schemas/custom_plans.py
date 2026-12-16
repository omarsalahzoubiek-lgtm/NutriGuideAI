"""Custom plan templates; activation is a separate explicit action."""

from datetime import date
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, Field, StringConstraints

from app.api.schemas.common import NutrientTotals, with_example
from app.api.schemas.custom_meals import MANUAL_EXAMPLE, PRIVATE_MEAL_EXAMPLE, CustomMealInput, Name
from app.db.models.user import MealSlot

Clock = Annotated[str, StringConstraints(pattern=r"^([01][0-9]|2[0-3]):[0-5][0-9]$")]
Portion = Annotated[float, Field(ge=0.001, le=10, allow_inf_nan=False)]
Source = Literal["USER", "NUTRITIONIST"]


ITEM_EXAMPLE = {"meal": PRIVATE_MEAL_EXAMPLE, "slot": "LUNCH", "clock_time": "13:00", "servings": 1}
DAY_EXAMPLE = {"items": [ITEM_EXAMPLE]}
PLAN_EXAMPLE = {"name": "My schedule", "source": "USER", "days": [DAY_EXAMPLE]}
ASSIGNED_ITEM = {**ITEM_EXAMPLE, "id": 7, "nutrients": MANUAL_EXAMPLE}


class PlannedMeal(BaseModel):
    model_config = with_example(ITEM_EXAMPLE, forbid_extra=True)

    meal: CustomMealInput
    slot: MealSlot
    clock_time: Clock | None = None
    servings: Portion = 1


class TemplateDay(BaseModel):
    model_config = with_example(DAY_EXAMPLE, forbid_extra=True)

    items: list[PlannedMeal] = Field(min_length=1, max_length=20)


class CustomPlanInput(BaseModel):
    model_config = with_example(PLAN_EXAMPLE, forbid_extra=True)

    name: Name
    source: Source
    target_kcal: float | None = Field(default=None, gt=0, le=10000, allow_inf_nan=False)
    days: list[TemplateDay] = Field(min_length=1, max_length=31)


class CustomPlanOut(CustomPlanInput):
    model_config = with_example({**PLAN_EXAMPLE, "id": 4})
    id: int


class Activation(BaseModel):
    model_config = ConfigDict(extra="forbid")

    start_date: date
    duration_days: int = Field(ge=1, le=92)
    repeat: bool = False
    acknowledge_warnings: bool = False


class PlanWarnings(BaseModel):
    model_config = with_example({"warnings": ["HEALTH_LIMITS_UNVERIFIED"]})
    warnings: list[str]


class PlannedMealOut(PlannedMeal):
    model_config = with_example(ASSIGNED_ITEM)
    id: int
    nutrients: NutrientTotals
    log_id: int | None = None
    consumed_servings: float | None = None


class CustomDayOut(BaseModel):
    model_config = with_example(
        {
            "id": 6,
            "plan_id": 4,
            "date": "2026-10-12",
            "name": "My schedule",
            "source": "USER",
            "items": [ASSIGNED_ITEM],
            "completed": 0,
            "total": 1,
            "totals": MANUAL_EXAMPLE,
        }
    )
    id: int
    plan_id: int
    date: date
    name: str
    source: Source
    target_kcal: float | None = None
    items: list[PlannedMealOut]
    completed: int
    total: int
    totals: NutrientTotals


class ReturnToSystem(BaseModel):
    model_config = ConfigDict(extra="forbid")

    start_date: date


class DayMealChange(BaseModel):
    model_config = ConfigDict(extra="forbid")

    item: PlannedMeal
    replace_item_id: int | None = Field(default=None, gt=0)
    acknowledge_warnings: bool = False


class ImportText(BaseModel):
    model_config = with_example({"text": "13:00 Lunch: Example meal"}, forbid_extra=True)

    text: str = Field(min_length=1, max_length=12000)
