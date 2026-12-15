"""Allow private meals in the existing consumption ledger.

Revision ID: 0013
Revises: 0012
"""
from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0013"
down_revision: str | None = "0012"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

_TABLE = "consumption_logs"
_DISH = "ck_consumption_logs_dish_requires_grams"
_CUSTOM = "ck_consumption_logs_custom_meal_fields"
_ORIGINAL = (
    "meal_id IS NOT NULL OR food_id IS NOT NULL"
    " OR (grams_consumed IS NOT NULL AND grams_consumed > 0 AND servings_consumed IS NULL)"
)
_FIELDS = (
    "NOT is_custom OR (meal_id IS NULL AND food_id IS NULL AND plan_item_id IS NULL"
    " AND entry_label IS NOT NULL AND entry_group IS NOT NULL"
    " AND servings_consumed IS NOT NULL AND servings_consumed > 0"
    " AND grams_consumed IS NULL)"
)


def upgrade() -> None:
    op.add_column(_TABLE, sa.Column("is_custom", sa.Boolean(), server_default=sa.false(),
                                    nullable=False))
    op.drop_constraint(op.f(_DISH), _TABLE, type_="check")
    op.create_check_constraint(op.f(_DISH), _TABLE, "is_custom OR " + _ORIGINAL)
    op.create_check_constraint(op.f(_CUSTOM), _TABLE, _FIELDS)


def downgrade() -> None:
    # Never silently destroy logged intake or invent weights for old schema compatibility.
    if op.get_bind().execute(sa.text(
        "SELECT EXISTS (SELECT 1 FROM consumption_logs WHERE is_custom)"
    )).scalar():
        raise RuntimeError("Cannot downgrade while custom consumption history exists")
    op.drop_constraint(op.f(_CUSTOM), _TABLE, type_="check")
    op.drop_constraint(op.f(_DISH), _TABLE, type_="check")
    op.create_check_constraint(op.f(_DISH), _TABLE, _ORIGINAL)
    op.drop_column(_TABLE, "is_custom")
