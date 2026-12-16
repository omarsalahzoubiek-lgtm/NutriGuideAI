"""Custom consumption uses the existing ledger and immutable nutrient snapshots."""

from datetime import timedelta
from decimal import Decimal
from uuid import uuid4

import pytest
from sqlalchemy.engine import Connection
from sqlalchemy.orm import Session

from app.api.schemas.custom_meals import CustomMealInput, CustomMealLogInput
from app.services.adherence import snapshot_totals
from app.services.consumption import ClientUuidConflictError, LogStatus, active_logs, delete_log
from app.services.custom_meal_logging import (
    correct_custom_meal,
    intersect_totals,
    log_custom_meal,
)
from app.services.logging_requests import logs_of_day
from tests.builders import make_user_profile
from tests.services.conftest import NOW


def test_unknown_in_any_component_is_not_zero() -> None:
    assert intersect_totals(
        [
            {"energy_kcal": Decimal(100), "sodium": Decimal(0)},
            {"energy_kcal": Decimal(50)},
        ]
    ) == {"energy_kcal": Decimal(150)}
    assert intersect_totals([{}, {"energy_kcal": Decimal(50)}]) == {}


def test_custom_log_correct_and_undo(slice_session: Session, integrity_conn: Connection) -> None:
    user = make_user_profile(integrity_conn)
    meal = CustomMealInput.model_validate(
        {
            "name": "Lunch",
            "mode": "MANUAL",
            "nutrients": {"kcal": 400, "fat_g": 0},
        }
    )
    body = CustomMealLogInput(
        client_uuid=uuid4(),
        meal=meal,
        consumed_at=NOW - timedelta(minutes=10),
        servings=0.5,
    )
    first = log_custom_meal(slice_session, user, body, NOW)
    assert first.status is LogStatus.CREATED
    log = first.log
    assert log.is_custom and log.grams_consumed is None and log.servings_consumed == 0.5
    assert log.nutrients_snapshot["nutrients"] == {"energy_kcal": "200.000", "total_fat": "0.000"}
    assert log_custom_meal(slice_session, user, body, NOW).log.id == log.id
    with pytest.raises(ClientUuidConflictError):
        log_custom_meal(slice_session, user, body.model_copy(update={"servings": 1}), NOW)
    new_key = uuid4()
    corrected = correct_custom_meal(
        slice_session,
        user,
        log.id,
        servings_consumed=1,
        new_client_uuid=new_key,
        now=NOW,
    ).log
    assert corrected.nutrients_snapshot["nutrients"]["energy_kcal"] == "400.000"
    assert log.deleted_at == NOW
    assert (
        correct_custom_meal(
            slice_session,
            user,
            log.id,
            servings_consumed=1,
            new_client_uuid=new_key,
            now=NOW,
        ).status
        is LogStatus.DUPLICATE
    )
    views = logs_of_day(slice_session, user, corrected.log_date, "en")
    assert len(views) == 1 and views[0].kind == "CUSTOM" and views[0].nutrients["kcal"] == 400
    delete_log(slice_session, user, corrected.id, NOW)
    assert active_logs(slice_session, user, corrected.log_date) == []


def test_name_only_log_preserves_unknown(
    slice_session: Session,
    integrity_conn: Connection,
) -> None:
    user = make_user_profile(integrity_conn)
    result = log_custom_meal(
        slice_session,
        user,
        CustomMealLogInput(
            client_uuid=uuid4(),
            consumed_at=NOW,
            meal=CustomMealInput(name="Unknown lunch", mode="NAME_ONLY"),
        ),
        NOW,
    )
    assert result.log.nutrients_snapshot["nutrients"] == {}
    assert snapshot_totals([result.log.nutrients_snapshot], ["energy_kcal"]) == {
        "energy_kcal": None,
    }
