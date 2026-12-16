"""Private plan templates and immutable daily assignments."""

from datetime import date, datetime
from typing import Any

from sqlalchemy import Boolean, CheckConstraint, Date, Index, String, false, text
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base
from app.db.types import MEASURE, created_at_column, fk_column, pk_column, updated_at_column


class CustomPlan(Base):
    __tablename__ = "custom_plans"
    __table_args__ = (CheckConstraint("source IN ('USER', 'NUTRITIONIST')", name="source_valid"),)

    id: Mapped[int] = pk_column()
    user_id: Mapped[int] = fk_column("users.user_id", ondelete="CASCADE", index=True)
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    source: Mapped[str] = mapped_column(String, nullable=False)
    target_kcal: Mapped[float | None] = mapped_column(MEASURE, nullable=True)
    template: Mapped[list[dict[str, Any]]] = mapped_column(JSONB, nullable=False)
    created_at: Mapped[datetime] = created_at_column()
    updated_at: Mapped[datetime] = updated_at_column()


class CustomPlanDay(Base):
    __tablename__ = "custom_plan_days"
    __table_args__ = (
        Index(
            "uq_custom_plan_days_active",
            "user_id",
            "day",
            unique=True,
            postgresql_where=text("active"),
        ),
        CheckConstraint("source IN ('USER', 'NUTRITIONIST')", name="source_valid"),
    )

    id: Mapped[int] = pk_column()
    user_id: Mapped[int] = fk_column("users.user_id", ondelete="CASCADE", index=True)
    plan_id: Mapped[int] = fk_column("custom_plans.id", ondelete="CASCADE", index=True)
    day: Mapped[date] = mapped_column(Date, nullable=False)
    active: Mapped[bool] = mapped_column(Boolean, nullable=False)
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    source: Mapped[str] = mapped_column(String, nullable=False)
    target_kcal: Mapped[float | None] = mapped_column(MEASURE, nullable=True)
    created_at: Mapped[datetime] = created_at_column()


class CustomPlanItem(Base):
    __tablename__ = "custom_plan_items"
    __table_args__ = (
        CheckConstraint("slot IN ('BREAKFAST', 'LUNCH', 'DINNER', 'SNACK')", name="slot_valid"),
        CheckConstraint("servings > 0 AND servings <= 10", name="servings_valid"),
    )

    id: Mapped[int] = pk_column()
    day_id: Mapped[int] = fk_column("custom_plan_days.id", ondelete="CASCADE", index=True)
    slot: Mapped[str] = mapped_column(String, nullable=False)
    clock_time: Mapped[str | None] = mapped_column(String(5), nullable=True)
    servings: Mapped[float] = mapped_column(MEASURE, nullable=False)
    recipe: Mapped[dict[str, Any]] = mapped_column(JSONB, nullable=False)
    per_serving: Mapped[dict[str, str]] = mapped_column(JSONB, nullable=False)
    removed: Mapped[bool] = mapped_column(Boolean, nullable=False, server_default=false())
