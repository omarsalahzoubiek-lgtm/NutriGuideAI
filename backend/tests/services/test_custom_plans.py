"""Private plan activation, completion, and history preservation."""

from uuid import uuid4

import pytest
from sqlalchemy.engine import Connection
from sqlalchemy.orm import Session

from app.api.schemas.custom_meals import CustomMealLogInput
from app.api.schemas.custom_plans import Activation, CustomPlanInput
from app.services.adherence import _completion
from app.services.consumption import local_date
from app.services.custom_meal_logging import log_custom_meal
from app.services.custom_plan_selection import active_custom_day
from app.services.custom_plans import (
    CustomPlanConflictError,
    CustomPlanWarningsError,
    activate,
    day_out,
    return_to_system,
    store_plan,
)
from tests.builders import make_user_profile
from tests.services.conftest import NOW


def test_repeat_plan_and_preserve_completion(
    slice_session: Session, integrity_conn: Connection
) -> None:
    session = slice_session
    user = make_user_profile(integrity_conn)
    today = local_date(session, user, NOW)
    plan = store_plan(
        session,
        user,
        CustomPlanInput.model_validate(
            {
                "name": "Private",
                "source": "NUTRITIONIST",
                "target_kcal": 1700,
                "days": [
                    {"items": [{"slot": "LUNCH", "meal": {"name": "Lunch", "mode": "NAME_ONLY"}}]}
                ],
            }
        ),
    )
    body = Activation(start_date=today, duration_days=2, repeat=True)
    with pytest.raises(CustomPlanWarningsError):
        activate(session, user, plan.id, body, NOW)
    rows = activate(
        session, user, plan.id, body.model_copy(update={"acknowledge_warnings": True}), NOW
    )
    assert len(rows) == 2
    view = day_out(session, rows[0])
    assert view.total == 1 and view.completed == 0 and view.target_kcal == 1700
    item = view.items[0]
    result = log_custom_meal(
        session,
        user,
        CustomMealLogInput(
            client_uuid=uuid4(),
            consumed_at=NOW,
            custom_plan_item_id=item.id,
        ),
        NOW,
    )
    assert result.log.custom_plan_item_id == item.id
    assert _completion(session, user, today) == (None, 1, 1)
    assert day_out(session, rows[0]).completed == 1
    with pytest.raises(CustomPlanConflictError):
        return_to_system(session, user, today, NOW)
    return_to_system(session, user, rows[1].day, NOW)
    assert active_custom_day(session, user, rows[1].day) is None
    assert active_custom_day(session, user, today) is not None
