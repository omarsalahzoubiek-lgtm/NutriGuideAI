"""Start the HTTPS-hosted edition behind a trusted reverse proxy."""

from __future__ import annotations

import os
import sys

from alembic import command
from sqlalchemy import create_engine, select, text
from sqlalchemy.orm import Session

from app.db.admin import alembic_config


def postgres_url(raw: str) -> str:
    """Render supplies a standard Postgres URL. Keep escaping and TLS options intact."""
    scheme, sep, rest = raw.partition("://")
    if not sep or not rest or scheme not in {"postgres", "postgresql", "postgresql+psycopg"}:
        raise ValueError("Supply a PostgreSQL DATABASE_URL")
    return f"postgresql+psycopg://{rest}"


def initialize(url: str) -> None:
    from app.db.models import Meal
    from app.services.catalog_version import active_dataset_version

    engine = create_engine(url, pool_pre_ping=True)
    try:
        with engine.begin() as connection:
            # Concurrent rollouts must not seed or migrate the same database twice.
            connection.execute(text("SELECT pg_advisory_xact_lock(148077, 1)"))
            command.upgrade(alembic_config(connection), "head")
            with Session(bind=connection) as session, session.begin():
                if session.scalar(select(Meal.meal_id).limit(1)) is None:
                    from app.pipeline.build import DEFAULT_DATA_DIR, build_catalog

                    build_catalog(DEFAULT_DATA_DIR, session=session, load=True)
                    session.flush()
                if not active_dataset_version(session):
                    raise RuntimeError(
                        "Catalog does not match the manifest. Review the data before deploying."
                    )
    finally:
        engine.dispose()


def main() -> None:
    os.environ["DATABASE_URL"] = postgres_url(os.environ["DATABASE_URL"])
    os.environ["APP_ENV"] = "production"
    from app.core.config import get_settings

    settings = get_settings()
    if not settings.RATE_LIMIT_ENABLED or "*" in settings.CORS_ORIGINS:
        raise RuntimeError("Hosted deployments require rate limits and explicit CORS origins")
    port = int(os.environ.get("PORT", "8000"))
    if not 1 <= port <= 65535:
        raise ValueError("Invalid PORT")
    initialize(settings.DATABASE_URL)
    # Release the catalog builder's memory before starting the single web worker.
    os.execv(
        sys.executable,
        [
            sys.executable,
            "-m",
            "uvicorn",
            "app.api.hosted:app",
            "--host",
            "0.0.0.0",
            "--port",
            str(port),
            "--proxy-headers",
            "--no-access-log",
        ],
    )


if __name__ == "__main__":
    main()
