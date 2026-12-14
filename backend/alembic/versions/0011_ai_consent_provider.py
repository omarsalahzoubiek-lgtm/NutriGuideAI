"""Scope AI consent to the selected provider.

Revision ID: 0011
Revises: 0010
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0011"
down_revision: str | None = "0010"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column("user_profiles", sa.Column("ai_consent_provider", sa.String(), nullable=True))
    op.execute(
        "UPDATE user_profiles SET ai_consent_provider = 'gemini' "
        "WHERE ai_consent_at IS NOT NULL"
    )


def downgrade() -> None:
    op.execute(
        "UPDATE user_profiles SET ai_consent_at = NULL "
        "WHERE ai_consent_provider = 'groq'"
    )
    op.drop_column("user_profiles", "ai_consent_provider")
