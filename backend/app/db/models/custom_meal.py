"""Private reusable meals; never part of the recommendation catalog."""

from datetime import datetime
from typing import Any

from sqlalchemy import String
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base
from app.db.types import created_at_column, fk_column, pk_column, updated_at_column


class CustomMeal(Base):
    __tablename__ = "custom_meals"

    id: Mapped[int] = pk_column()
    user_id: Mapped[int] = fk_column("users.user_id", ondelete="CASCADE", index=True)
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    recipe: Mapped[dict[str, Any]] = mapped_column(JSONB, nullable=False)
    created_at: Mapped[datetime] = created_at_column()
    updated_at: Mapped[datetime] = updated_at_column()
