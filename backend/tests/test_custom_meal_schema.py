import pytest
from pydantic import ValidationError

from app.api.schemas.custom_meals import CustomMealInput


def test_name_only_keeps_nutrition_unknown() -> None:
    meal = CustomMealInput(name="  Lunch  ", mode="NAME_ONLY")
    assert meal.name == "Lunch"
    assert meal.nutrients is None


def test_manual_preserves_unknown_and_zero() -> None:
    meal = CustomMealInput.model_validate(
        {
            "name": "Lunch",
            "mode": "MANUAL",
            "nutrients": {"kcal": 400, "fat_g": 0},
        }
    )
    assert meal.nutrients is not None
    assert meal.nutrients.fat_g == 0
    assert meal.nutrients.protein_g is None


@pytest.mark.parametrize(
    "payload",
    [
        {"name": " ", "mode": "NAME_ONLY"},
        {"name": "Lunch", "mode": "MANUAL", "nutrients": {}},
        {"name": "Lunch", "mode": "MANUAL", "nutrients": {"kcal": -1}},
        {"name": "Lunch", "mode": "INGREDIENTS", "items": []},
        {"name": "Lunch", "mode": "NAME_ONLY", "nutrients": {"kcal": 10}},
        {"name": "Lunch", "mode": "MANUAL", "nutrients": {"kcal": float("inf")}},
    ],
)
def test_invalid_meal(payload: dict[str, object]) -> None:
    with pytest.raises(ValidationError):
        CustomMealInput.model_validate(payload)
