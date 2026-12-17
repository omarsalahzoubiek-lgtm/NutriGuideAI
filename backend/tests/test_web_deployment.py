"""Verify hosted startup safeguards, the public asset boundary, and the API mount."""

from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from scripts.start_hosted import postgres_url


@pytest.mark.parametrize("scheme", ["postgres", "postgresql", "postgresql+psycopg"])
def test_hosted_database_url_preserves_escaping_and_ssl(scheme: str) -> None:
    rest = "user:p%40ss@db.example.test:5432/ng?sslmode=require"
    assert postgres_url(f"{scheme}://{rest}") == f"postgresql+psycopg://{rest}"


@pytest.mark.parametrize("bad", ["", "sqlite:///database", "postgresql://"])
def test_unsupported_database_url_is_rejected(bad: str) -> None:
    with pytest.raises(ValueError):
        postgres_url(bad)


def test_hosted_app_keeps_api_and_assets_separate(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    web = tmp_path / "web"
    web.mkdir()
    (tmp_path / "private").write_text("unpublished")
    for asset in (
        "index.html",
        "flutter_bootstrap.js",
        "main.dart.js",
        "sqlite3.wasm",
        "drift_worker.js",
    ):
        (web / asset).write_text(asset)
    monkeypatch.setenv("NUTRIGUIDE_WEB_DIR", str(web))
    from app.api.hosted import app

    with TestClient(app, base_url="https://example.test") as client:
        index = client.get("/")
        assert index.status_code == 200 and index.text == "index.html"
        assert index.headers["cache-control"] == "no-cache"
        assert index.headers["x-content-type-options"] == "nosniff"
        assert client.get("/sqlite3.wasm").headers["content-type"] == "application/wasm"
        assert client.get("/private").status_code == 404
        assert client.get("/%2e%2e/private").status_code == 404
        assert client.get("/api/unknown").status_code == 404
        protected = client.get("/api/v1/custom-plans")
        assert protected.status_code == 401
        assert protected.headers["cache-control"] == "no-store"
