"""event_category junction for multiple categories per event

Revision ID: f8a1b2c3d4e5
Revises: 43a54210d217
Create Date: 2026-04-02

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "f8a1b2c3d4e5"
down_revision: Union[str, None] = "43a54210d217"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_table(
        "event_category",
        sa.Column("eventID", sa.String(), nullable=False),
        sa.Column("categoryID", sa.String(), nullable=False),
        sa.ForeignKeyConstraint(["eventID"], ["events.eventID"], ondelete="CASCADE"),
        sa.ForeignKeyConstraint(["categoryID"], ["categories.categoryID"]),
        sa.PrimaryKeyConstraint("eventID", "categoryID"),
    )
    op.execute(
        """
        INSERT INTO event_category ("eventID", "categoryID")
        SELECT e."eventID", e."categoryID" FROM events e
        """
    )


def downgrade() -> None:
    op.drop_table("event_category")
