"""Daily selection boundary: system planning algorithms remain unchanged."""

from datetime import date

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db.models import CustomPlanDay, User
from app.services.common import InputRejectedError


class CustomPlanActiveError(InputRejectedError):
    pass


def lock_plan_selection(session: Session, user_id: int) -> None:
    session.execute(
        select(User.user_id).where(User.user_id == user_id).with_for_update()
    ).scalar_one()


def active_custom_day(session: Session, user_id: int, day: date) -> CustomPlanDay | None:
    return session.scalar(
        select(CustomPlanDay).where(
            CustomPlanDay.user_id == user_id,
            CustomPlanDay.day == day,
            CustomPlanDay.active.is_(True),
        )
    )


def custom_dates(session: Session, user_id: int, start: date, end: date) -> set[date]:
    return set(
        session.scalars(
            select(CustomPlanDay.day).where(
                CustomPlanDay.user_id == user_id,
                CustomPlanDay.active.is_(True),
                CustomPlanDay.day >= start,
                CustomPlanDay.day <= end,
            )
        )
    )
