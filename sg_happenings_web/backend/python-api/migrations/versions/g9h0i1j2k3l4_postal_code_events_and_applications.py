"""postal_code on events and event_applications

Revision ID: g9h0i1j2k3l4
Revises: f8a1b2c3d4e5
Create Date: 2026-04-06

"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "g9h0i1j2k3l4"
down_revision: Union[str, None] = "f8a1b2c3d4e5"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column("events", sa.Column("postal_code", sa.String(), nullable=True))
    op.add_column("event_applications", sa.Column("postal_code", sa.String(), nullable=True))


def downgrade() -> None:
    op.drop_column("event_applications", "postal_code")
    op.drop_column("events", "postal_code")
