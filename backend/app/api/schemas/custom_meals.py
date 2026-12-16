"""Input for a private meal, with unknown nutrients represented by null."""

from typing import Annotated, Literal
from uuid import UUID

from pydantic import AwareDatetime, BaseModel, ConfigDict, Field, StringConstraints, model_validator

from app.api.schemas.common import NutrientTotals, with_example
from app.db.models.user import MealSlot

Name = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=120)]
Amount = Annotated[float, Field(ge=0, le=100000, allow_inf_nan=False)]


MANUAL_EXAMPLE = {"kcal": 200, "fat_g": 0}
PRIVATE_MEAL_EXAMPLE = {
    "name": "Example meal",
    "mode": "MANUAL",
    "nutrients": MANUAL_EXAMPLE,
    "items": [],
}


class ManualNutrients(BaseModel):
    model_config = with_example(MANUAL_EXAMPLE, forbid_extra=True)

    kcal: Amount | None = None
    protein_g: Amount | None = None
    carb_g: Amount | None = None
    fat_g: Amount | None = None
    fiber_g: Amount | None = None
    sodium_mg: Amount | None = None
    sugars_g: Amount | None = None
    saturated_fat_g: Amount | None = None


class CustomIngredient(BaseModel):
    model_config = with_example({"label": "Rice", "grams": 100}, forbid_extra=True)

    label: Name
    grams: float = Field(gt=0, le=3000, allow_inf_nan=False)
    ingredient_id: int | None = Field(default=None, gt=0)


class CustomMealInput(BaseModel):
    model_config = with_example(PRIVATE_MEAL_EXAMPLE, forbid_extra=True)

    name: Name
    mode: Literal["NAME_ONLY", "INGREDIENTS", "MANUAL"]
    items: list[CustomIngredient] = Field(default_factory=list, max_length=20)
    nutrients: ManualNutrients | None = None

    @model_validator(mode="after")
    def check_mode(self) -> "CustomMealInput":
        if self.mode == "NAME_ONLY" and (self.items or self.nutrients is not None):
            raise ValueError("name-only meals cannot contain nutrition data")
        if self.mode == "INGREDIENTS" and (not self.items or self.nutrients is not None):
            raise ValueError("ingredient mode requires items and no manual totals")
        if self.mode == "MANUAL" and (
            self.nutrients is None or not self.nutrients.model_dump(exclude_none=True)
        ):
            raise ValueError("manual mode requires at least one nutrient")
        return self


class CustomMealOut(CustomMealInput):
    model_config = with_example({**PRIVATE_MEAL_EXAMPLE, "id": 3}, forbid_extra=True)
    id: int


class CustomMealPreview(BaseModel):
    model_config = with_example({"nutrients": MANUAL_EXAMPLE, "complete": False})
    nutrients: NutrientTotals
    complete: bool
    # This is a data-availability indication, not a safety/medical clearance.


class CustomMealLogInput(BaseModel):
    model_config = ConfigDict(extra="forbid")

    client_uuid: UUID
    consumed_at: AwareDatetime
    slot: MealSlot | None = None
    servings: float = Field(default=1, ge=0.001, le=10, allow_inf_nan=False)
    custom_meal_id: int | None = Field(default=None, gt=0)
    custom_plan_item_id: int | None = Field(default=None, gt=0)
    meal: CustomMealInput | None = None

    @model_validator(mode="after")
    def one_source(self) -> "CustomMealLogInput":
        if (
            sum(
                value is not None
                for value in (self.custom_meal_id, self.custom_plan_item_id, self.meal)
            )
            != 1
        ):
            raise ValueError("send exactly one of custom_meal_id, custom_plan_item_id or meal")
        return self
