"""Smart assistant routes over HTTP (v2 phase A): readings, products, dishes, sync, AI access."""

from __future__ import annotations

from collections.abc import Iterator
from uuid import uuid4

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import SecretStr
from sqlalchemy.orm import Session

from app.core.config import Settings, get_settings
from app.seed.f1_loader import DEFAULT_DATA_DIR, load_f1_slice
from app.services.off_client import ProductLookupBusyError, get_off_client
from tests.api.conftest import NOW
from tests.off_fixtures import MUESLI, NO_NUTRITION, NOT_FOUND, NUTELLA, FixtureOffClient

AT = "2026-10-12T08:30:00Z"
LATER = "2026-10-12T08:45:00Z"


def _auth(client: TestClient, email: str) -> dict[str, str]:
    response = client.post("/api/v1/auth/register", json={"email": email, "password": "password1"})
    assert response.status_code == 201, response.text
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


def _profile(client: TestClient, headers: dict[str, str], **overrides: object) -> None:
    body: dict[str, object] = {
        "sex": "FEMALE",
        "birth_date": "1985-03-02",
        "height_cm": 162,
        "activity_level": "LIGHT",
        "goal_type": "MAINTAIN",
        "timezone": "Africa/Tripoli",
        "wake_time": "07:00",
        "sleep_time": "23:00",
        "current_weight_kg": 70,
        "conditions": [{"code": "DIABETES_T2", "severity": "MODERATE"}],
        "allergens": [{"code": "MILK", "severity": "AVOID"}],
        "ingredient_prefs": [],
        "cuisines": [],
        **overrides,
    }
    saved = client.put("/api/v1/me/profile", json=body, headers=headers)
    assert saved.status_code == 200, saved.text


@pytest.fixture
def app_(client: TestClient) -> FastAPI:
    application = client.app
    assert isinstance(application, FastAPI)
    return application


@pytest.fixture
def off(app_: FastAPI) -> Iterator[FixtureOffClient]:
    fake = FixtureOffClient()
    app_.dependency_overrides[get_off_client] = lambda: fake
    yield fake


@pytest.fixture
def user(client: TestClient, api_session: Session) -> dict[str, str]:
    load_f1_slice(api_session, DEFAULT_DATA_DIR, now=NOW)
    headers = _auth(client, "smart@example.com")
    _profile(client, headers)
    return headers


def _bp(**overrides: object) -> dict[str, object]:
    return {
        "kind": "BLOOD_PRESSURE",
        "measured_at": AT,
        "updated_at": AT,
        "systolic": 134,
        "diastolic": 86,
        "pulse": 72,
        **overrides,
    }


# --- health readings --------------------------------------------------------------------------


def test_reading_lifecycle(client: TestClient, user: dict[str, str]) -> None:
    key = str(uuid4())
    created = client.post(
        "/api/v1/health-readings", json={**_bp(), "client_uuid": key}, headers=user
    )
    assert created.status_code == 201, created.text
    body = created.json()
    assert (body["category"], body["urgent"], body["status"]) == ("BP_STAGE_1", False, "CREATED")

    again = client.post("/api/v1/health-readings", json={**_bp(), "client_uuid": key}, headers=user)
    assert (again.status_code, again.json()["status"]) == (200, "DUPLICATE")
    conflict = client.post(
        "/api/v1/health-readings", json={**_bp(systolic=150), "client_uuid": key}, headers=user
    )
    assert (conflict.status_code, conflict.json()["code"]) == (409, "CLIENT_UUID_CONFLICT")

    glucose = {
        "kind": "GLUCOSE",
        "measured_at": AT,
        "updated_at": AT,
        "glucose_mgdl": 48,
        "glucose_context": "FASTING",
        "client_uuid": str(uuid4()),
    }
    low = client.post("/api/v1/health-readings", json=glucose, headers=user).json()
    assert (low["category"], low["urgent"]) == ("GLUCOSE_LOW", True)

    span = {"from": "2026-10-12", "to": "2026-10-12"}
    listed = client.get("/api/v1/health-readings", params=span, headers=user).json()
    assert [r["kind"] for r in listed] == ["BLOOD_PRESSURE", "GLUCOSE"]
    only_bp = client.get(
        "/api/v1/health-readings", params={**span, "kind": "BLOOD_PRESSURE"}, headers=user
    ).json()
    assert [r["client_uuid"] for r in only_bp] == [key]

    updated = client.put(
        f"/api/v1/health-readings/{key}",
        json=_bp(systolic=118, diastolic=76, updated_at=LATER),
        headers=user,
    ).json()
    assert (updated["status"], updated["category"]) == ("UPDATED", "BP_NORMAL")
    stale = client.put(f"/api/v1/health-readings/{key}", json=_bp(systolic=170), headers=user)
    assert (stale.status_code, stale.json()["status"], stale.json()["systolic"]) == (
        200,
        "STALE_IGNORED",
        118,
    )

    assert client.delete(f"/api/v1/health-readings/{key}", headers=user).status_code == 204
    assert client.delete(f"/api/v1/health-readings/{key}", headers=user).status_code == 204
    gone = client.put(f"/api/v1/health-readings/{key}", json=_bp(updated_at=LATER), headers=user)
    assert (gone.status_code, gone.json()["code"]) == (404, "READING_NOT_FOUND")


@pytest.mark.parametrize(
    "body",
    [
        {"systolic": None},
        {"glucose_mgdl": 100},
        {"systolic": 300},
        {"source": "HEALTH_CONNECT"},
        {"external_id": "hc-1"},
        {"note": "x" * 201},
    ],
)
def test_inconsistent_reading_bodies_are_validation_errors(
    client: TestClient, user: dict[str, str], body: dict[str, object]
) -> None:
    response = client.post(
        "/api/v1/health-readings", json={**_bp(**body), "client_uuid": str(uuid4())}, headers=user
    )
    assert (response.status_code, response.json()["code"]) == (422, "VALIDATION_ERROR")


def test_reading_range_insights_and_clock_skew(client: TestClient, user: dict[str, str]) -> None:
    too_long = client.get(
        "/api/v1/health-readings", params={"from": "2026-01-01", "to": "2026-10-12"}, headers=user
    )
    assert too_long.status_code == 422
    insights = client.get("/api/v1/health-readings/insights", headers=user)
    assert insights.status_code == 200
    assert insights.json() == {
        "days": 30,
        "date_from": "2026-09-13",
        "date_to": "2026-10-12",
        "blood_pressure": None,
        "glucose": None,
    }
    assert (
        client.get(
            "/api/v1/health-readings/insights", params={"days": 93}, headers=user
        ).status_code
        == 422
    )
    future = client.post(
        "/api/v1/health-readings",
        json={**_bp(measured_at="2026-10-12T09:10:00Z"), "client_uuid": str(uuid4())},
        headers=user,
    )
    assert (future.status_code, future.json()["code"]) == (422, "CLOCK_SKEW")


# --- products ---------------------------------------------------------------------------------


def test_product_lookup_evaluates_for_the_user(
    client: TestClient, user: dict[str, str], off: FixtureOffClient
) -> None:
    response = client.get(f"/api/v1/products/{NUTELLA}", headers=user)
    assert response.status_code == 200, response.text
    product = response.json()
    assert (product["name"], product["name_ar"], product["source"]) == (
        "Nutella",
        "نوتيلا",
        "OPEN_FOOD_FACTS",
    )
    assert product["per100"]["salt_g"] == 0.107
    assert product["per100"]["cholesterol_mg"] is None
    evaluation = product["evaluation"]
    assert evaluation["grade"] == "D"
    assert evaluation["lights"] == {
        "fat": "HIGH",
        "saturates": "HIGH",
        "sugars": "HIGH",
        "salt": "LOW",
    }
    assert evaluation["reasons"][0] == {
        "code": "SUGARS_HIGH",
        "nutrient": "sugars",
        "level": "HIGH",
        "condition": "DIABETES_T2",
        "per100": 56.3,
        "basis": "PER_100",
        "per_portion": None,
    }
    assert evaluation["allergen_conflicts"] == ["MILK"]
    assert (evaluation["criteria"], evaluation["grade_reason"]) == ("FOOD", None)
    assert set(evaluation["light_basis"].values()) == {"PER_100"}
    assert product["is_drink"] is False
    client.get(f"/api/v1/products/{NUTELLA}", headers=user)
    assert off.calls == [NUTELLA]  # the second read came from the cache


@pytest.mark.parametrize(
    ("barcode", "status", "code"),
    [
        ("3017620422004", 422, "VALIDATION_ERROR"),
        ("12ab5670", 422, "VALIDATION_ERROR"),
        (NOT_FOUND, 404, "PRODUCT_NOT_FOUND"),
        (NO_NUTRITION, 404, "PRODUCT_NOT_FOUND"),
    ],
)
def test_product_errors(
    client: TestClient,
    user: dict[str, str],
    off: FixtureOffClient,
    barcode: str,
    status: int,
    code: str,
) -> None:
    response = client.get(f"/api/v1/products/{barcode}", headers=user)
    assert (response.status_code, response.json()["code"]) == (status, code)


def test_product_lookup_busy(
    client: TestClient, user: dict[str, str], off: FixtureOffClient
) -> None:
    off.errors[MUESLI] = ProductLookupBusyError("busy")
    response = client.get(f"/api/v1/products/{MUESLI}", headers=user)
    assert (response.status_code, response.json()["code"]) == (503, "PRODUCT_LOOKUP_BUSY")


def test_label_scan_is_stored_for_the_user(
    client: TestClient, user: dict[str, str], off: FixtureOffClient
) -> None:
    label = {"name": "Muesli", "per100": {"energy_kcal": 380, "sugars_g": 24, "sodium_mg": 400}}
    saved = client.post(f"/api/v1/products/{MUESLI}/label", json=label, headers=user)
    assert saved.status_code == 200, saved.text
    body = saved.json()
    assert (body["source"], body["per100"]["salt_g"]) == ("LABEL_SCAN", 1.0)
    assert body["evaluation"]["lights"]["sugars"] == "HIGH"
    looked_up = client.get(f"/api/v1/products/{MUESLI}", headers=user).json()
    assert looked_up["source"] == "LABEL_SCAN"
    assert off.calls == []
    missing = client.post(f"/api/v1/products/{MUESLI}/label", json={"per100": {}}, headers=user)
    assert missing.status_code == 422


# --- dishes and sync --------------------------------------------------------------------------


def _dish(client_uuid: str, grams: float = 40) -> dict[str, object]:
    return {
        "kind": "DISH",
        "client_uuid": client_uuid,
        "label": "Muesli bowl",
        "items": [{"product_barcode": MUESLI, "label": "muesli", "grams": grams}],
        "consumed_at": AT,
        "slot": "BREAKFAST",
    }


def test_dish_log_over_http(
    client: TestClient, user: dict[str, str], off: FixtureOffClient
) -> None:
    key = str(uuid4())
    not_cached = client.post("/api/v1/consumption-logs", json=_dish(key), headers=user)
    assert (not_cached.status_code, not_cached.json()["code"]) == (404, "PRODUCT_NOT_FOUND")
    client.get(f"/api/v1/products/{MUESLI}", headers=user)

    created = client.post("/api/v1/consumption-logs", json=_dish(key), headers=user)
    assert created.status_code == 201, created.text
    log = created.json()
    assert (log["kind"], log["name"], log["grams_consumed"]) == ("DISH", "Muesli bowl", 40)
    assert log["items"] == [
        {"label": "muesli", "grams": 40, "ingredient_id": None, "product_barcode": MUESLI}
    ]
    assert log["nutrients"]["kcal"] == 48
    assert log["nutrients"]["sodium_mg"] is None  # unknown on the label, not zero
    again = client.post("/api/v1/consumption-logs", json=_dish(key), headers=user)
    assert (again.status_code, again.json()["status"]) == (200, "DUPLICATE")

    day = client.get("/api/v1/consumption-logs", params={"date": "2026-10-12"}, headers=user).json()
    assert [(entry["kind"], entry["items"] is not None) for entry in day] == [("DISH", True)]
    correction = client.post(
        f"/api/v1/consumption-logs/{log['log_id']}/correction",
        json={"new_client_uuid": str(uuid4()), "grams_consumed": 50},
        headers=user,
    )
    assert (correction.status_code, correction.json()["code"]) == (422, "VALIDATION_ERROR")

    both = {
        **_dish(str(uuid4())),
        "items": [{"ingredient_id": 1, "product_barcode": MUESLI, "label": "x", "grams": 5}],
    }
    assert client.post("/api/v1/consumption-logs", json=both, headers=user).status_code == 422


def test_sync_batch_and_feed_carry_dishes_and_readings(
    client: TestClient, user: dict[str, str], off: FixtureOffClient
) -> None:
    client.get(f"/api/v1/products/{MUESLI}", headers=user)
    kept, removed = str(uuid4()), str(uuid4())
    batch = {
        "operations": [
            {"op": "CONSUMPTION_CREATE", "op_id": str(uuid4()), "log": _dish(str(uuid4()))},
            {
                "op": "READING_CREATE",
                "op_id": str(uuid4()),
                "reading": {**_bp(), "client_uuid": kept},
            },
            {
                "op": "READING_CREATE",
                "op_id": str(uuid4()),
                "reading": {**_bp(), "client_uuid": removed},
            },
            {
                "op": "READING_UPDATE",
                "op_id": str(uuid4()),
                "client_uuid": kept,
                "reading": _bp(systolic=122, diastolic=78, updated_at=LATER),
            },
            {"op": "READING_DELETE", "op_id": str(uuid4()), "client_uuid": removed},
            {"op": "READING_DELETE", "op_id": str(uuid4()), "client_uuid": str(uuid4())},
        ]
    }
    result = client.post("/api/v1/sync/batch", json=batch, headers=user)
    assert result.status_code == 200, result.text
    assert [(r["status"], r["code"]) for r in result.json()["results"]] == [
        ("CREATED", None),
        ("CREATED", None),
        ("CREATED", None),
        ("UPDATED", None),
        ("UPDATED", None),
        ("REJECTED", "READING_NOT_FOUND"),
    ]

    feed = client.get(
        "/api/v1/sync/changes", params={"since": "2026-10-12T08:00:00Z"}, headers=user
    ).json()
    assert [log["kind"] for log in feed["consumption_logs"]] == ["DISH"]
    assert [(r["client_uuid"], r["category"]) for r in feed["health_readings"]] == [
        (kept, "BP_ELEVATED")
    ]
    assert feed["deleted_health_reading_uuids"] == [removed]


# --- AI access --------------------------------------------------------------------------------


def _ai_on(app_: FastAPI) -> None:
    settings = Settings(AI_ENABLED=True, GEMINI_API_KEY=SecretStr("test-key-not-used"))
    app_.dependency_overrides[get_settings] = lambda: settings


def test_ai_status_and_consent(client: TestClient, app_: FastAPI, user: dict[str, str]) -> None:
    status = client.get("/api/v1/ai/status", headers=user).json()
    assert status["enabled"] is False  # tests run with AI_ENABLED=false
    assert (status["consent_at"], status["age_ok"]) == (None, True)
    assert status["chat"] == {"limit": 30, "remaining": 30}
    assert status["vision"] == {"limit": 10, "remaining": 10}
    assert status["resets_at"] == "2026-10-12T22:00:00Z"
    disabled = client.post("/api/v1/ai/consent", headers=user)
    assert (disabled.status_code, disabled.json()["code"]) == (503, "AI_DISABLED")

    _ai_on(app_)
    first = client.post("/api/v1/ai/consent", headers=user)
    assert first.status_code == 200, first.text
    assert first.json() == {"consent_at": "2026-10-12T09:00:00Z"}
    assert client.post("/api/v1/ai/consent", headers=user).json() == first.json()
    after = client.get("/api/v1/ai/status", headers=user).json()
    assert after["enabled"] is True
    assert after["consent_at"] == first.json()["consent_at"]

    assert client.delete("/api/v1/ai/consent", headers=user).status_code == 204
    assert client.get("/api/v1/ai/status", headers=user).json()["consent_at"] is None


def test_minors_cannot_consent(client: TestClient, app_: FastAPI, api_session: Session) -> None:
    load_f1_slice(api_session, DEFAULT_DATA_DIR, now=NOW)
    headers = _auth(client, "minor@example.com")
    _profile(client, headers, birth_date="2009-01-01", conditions=[], allergens=[])
    _ai_on(app_)
    refused = client.post("/api/v1/ai/consent", headers=headers)
    assert (refused.status_code, refused.json()["code"]) == (403, "AI_AGE_RESTRICTED")
    local = client.post(
        "/api/v1/assistant/chat",
        headers={**headers, "X-Assistant-Mode": "local"},
        json={"messages": [{"role": "user", "text": "كم باقي من سعراتي؟"}]},
    )
    assert (local.status_code, local.json()["code"]) == (403, "AI_AGE_RESTRICTED")
