"""Private plan templates, daily assignments, and planned consumption.

Revision ID: 0014
Revises: 0013
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects.postgresql import JSONB

revision: str = "0014"
down_revision: str | None = "0013"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "custom_plans",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "user_id",
            sa.BigInteger(),
            sa.ForeignKey("users.user_id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("name", sa.String(120), nullable=False),
        sa.Column("source", sa.String(), nullable=False),
        sa.Column("target_kcal", sa.Numeric(12, 3), nullable=True),
        sa.Column("template", JSONB(), nullable=False),
        sa.Column(
            "created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False
        ),
        sa.Column(
            "updated_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False
        ),
        sa.CheckConstraint("source IN ('USER', 'NUTRITIONIST')", name="source_valid"),
    )
    op.create_index("ix_custom_plans_user_id", "custom_plans", ["user_id"])
    op.create_table(
        "custom_plan_days",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "user_id",
            sa.BigInteger(),
            sa.ForeignKey("users.user_id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "plan_id",
            sa.BigInteger(),
            sa.ForeignKey("custom_plans.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("day", sa.Date(), nullable=False),
        sa.Column("active", sa.Boolean(), nullable=False),
        sa.Column("name", sa.String(120), nullable=False),
        sa.Column("source", sa.String(), nullable=False),
        sa.Column("target_kcal", sa.Numeric(12, 3), nullable=True),
        sa.Column(
            "created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False
        ),
        sa.CheckConstraint("source IN ('USER', 'NUTRITIONIST')", name="source_valid"),
    )
    op.create_index("ix_custom_plan_days_user_id", "custom_plan_days", ["user_id"])
    op.create_index("ix_custom_plan_days_plan_id", "custom_plan_days", ["plan_id"])
    op.create_index(
        "uq_custom_plan_days_active",
        "custom_plan_days",
        ["user_id", "day"],
        unique=True,
        postgresql_where=sa.text("active"),
    )
    op.create_table(
        "custom_plan_items",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "day_id",
            sa.BigInteger(),
            sa.ForeignKey("custom_plan_days.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("slot", sa.String(), nullable=False),
        sa.Column("clock_time", sa.String(5), nullable=True),
        sa.Column("servings", sa.Numeric(12, 3), nullable=False),
        sa.Column("recipe", JSONB(), nullable=False),
        sa.Column("per_serving", JSONB(), nullable=False),
        sa.Column("removed", sa.Boolean(), server_default=sa.false(), nullable=False),
        sa.CheckConstraint("slot IN ('BREAKFAST', 'LUNCH', 'DINNER', 'SNACK')", name="slot_valid"),
        sa.CheckConstraint("servings > 0 AND servings <= 10", name="servings_valid"),
    )
    op.create_index("ix_custom_plan_items_day_id", "custom_plan_items", ["day_id"])
    op.add_column(
        "consumption_logs", sa.Column("custom_plan_item_id", sa.BigInteger(), nullable=True)
    )
    op.create_foreign_key(
        op.f("fk_consumption_logs_custom_plan_item_id_custom_plan_items"),
        "consumption_logs",
        "custom_plan_items",
        ["custom_plan_item_id"],
        ["id"],
        ondelete="SET NULL",
    )
    op.create_index(
        "ix_consumption_logs_custom_plan_item_id", "consumption_logs", ["custom_plan_item_id"]
    )
    op.create_index(
        "uq_consumption_logs_custom_item_active",
        "consumption_logs",
        ["custom_plan_item_id"],
        unique=True,
        postgresql_where=sa.text("custom_plan_item_id IS NOT NULL AND deleted_at IS NULL"),
    )
    op.create_check_constraint(
        op.f("ck_consumption_logs_custom_item_needs_custom"),
        "consumption_logs",
        "custom_plan_item_id IS NULL OR is_custom",
    )


def downgrade() -> None:
    if op.get_bind().execute(sa.text("SELECT EXISTS (SELECT 1 FROM custom_plans)")).scalar():
        raise RuntimeError("Cannot downgrade while custom plan history exists")
    op.drop_constraint(
        op.f("ck_consumption_logs_custom_item_needs_custom"), "consumption_logs", type_="check"
    )
    op.drop_index("uq_consumption_logs_custom_item_active", table_name="consumption_logs")
    op.drop_index("ix_consumption_logs_custom_plan_item_id", table_name="consumption_logs")
    op.drop_constraint(
        op.f("fk_consumption_logs_custom_plan_item_id_custom_plan_items"),
        "consumption_logs",
        type_="foreignkey",
    )
    op.drop_column("consumption_logs", "custom_plan_item_id")
    op.drop_table("custom_plan_items")
    op.drop_table("custom_plan_days")
    op.drop_table("custom_plans")
