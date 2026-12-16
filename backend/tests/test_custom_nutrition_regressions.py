"""Regression coverage for custom log wire contracts and immutable nutrient snapshots."""

from decimal import Decimal
from uuid import uuid4

import pytest
from pydantic import TypeAdapter, ValidationError

from app.ai.assistant.custom_plan_answers import is_custom_plan_question
from app.api.schemas.consumption import ConsumptionCreate, CustomMealLog
from app.api.schemas.custom_meals import CustomMealInput
from app.api.schemas.sync import SyncBatch, SyncConsumptionCreate
from app.services.custom_meal_logging import intersect_totals, snapshot


def test_custom_meal_wire_contract_matches_sync() -> None:
    payload = {
        "kind": "CUSTOM",
        "client_uuid": str(uuid4()),
        "consumed_at": "2026-12-16T10:00:00Z",
        "slot": "LUNCH",
        "servings": 1.5,
        "meal": {"name": "My meal", "mode": "NAME_ONLY"},
    }
    direct = TypeAdapter(ConsumptionCreate).validate_python(payload)
    assert isinstance(direct, CustomMealLog)
    batch = SyncBatch.model_validate(
        {"operations": [{"op": "CONSUMPTION_CREATE", "op_id": str(uuid4()), "log": payload}]}
    )
    operation = batch.operations[0]
    assert isinstance(operation, SyncConsumptionCreate)
    assert operation.log == direct


def test_planned_log_requires_single_source() -> None:
    payload = {
        "kind": "CUSTOM",
        "client_uuid": str(uuid4()),
        "consumed_at": "2026-12-16T10:00:00Z",
        "custom_plan_item_id": 42,
    }
    adapter = TypeAdapter(ConsumptionCreate)
    assert isinstance(adapter.validate_python(payload), CustomMealLog)
    with pytest.raises(ValidationError):
        adapter.validate_python(
            {
                **payload,
                "meal": {"name": "My meal", "mode": "NAME_ONLY"},
            }
        )


def test_unknown_is_not_zero_and_snapshot_is_independent() -> None:
    assert intersect_totals([{"energy_kcal": Decimal(20)}, {}]) == {}
    assert intersect_totals([{"energy_kcal": Decimal(0)}, {"energy_kcal": Decimal(20)}]) == {
        "energy_kcal": Decimal(20)
    }
    meal = CustomMealInput(name="Original", mode="NAME_ONLY")
    values = snapshot(meal, {}, Decimal("1.5"), {"operation": "create"})
    meal.name = "Edited"
    assert values["custom_recipe"]["name"] == "Original"
    assert values["custom_per_serving"] == {}


def test_private_assistant_question_is_narrow() -> None:
    assert is_custom_plan_question("What is my plan today?")
    assert not is_custom_plan_question("What is my plan today and change it?")
