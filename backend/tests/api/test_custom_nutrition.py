"""Exercise private plans through the same HTTP and sync paths as the phone."""

from uuid import uuid4

import pytest
from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.seed.f1_loader import DEFAULT_DATA_DIR, load_f1_slice
from tests.api.conftest import NOW
from tests.api.test_assistant import _enable, _events, _Gateway
from tests.api.test_sync import AT, TODAY, _auth, _post, _save

MEAL = {"name": "Soup", "mode": "MANUAL", "nutrients": {"kcal": 200, "fat_g": 0}}
ITEM = {"meal": MEAL, "slot": "LUNCH", "servings": 1.5, "clock_time": "13:00"}
PLAN = {"name": "Schedule", "source": "USER", "days": [{"items": [ITEM]}]}
ACTIVATION = {"start_date": TODAY, "duration_days": 2, "repeat": True}
DAY = f"/api/v1/custom-plan-days/{TODAY}"
RESTORE = "/api/v1/custom-plans/return-to-system"


@pytest.fixture
def owner(client: TestClient, api_session: Session) -> dict[str, str]:
    load_f1_slice(api_session, DEFAULT_DATA_DIR, now=NOW)
    headers = _auth(client, "plan-owner@example.com")
    _save(client, headers)
    return headers


def test_private_plan_sync_correction_and_undo(client: TestClient, owner: dict[str, str]) -> None:
    preview = client.post("/api/v1/custom-meals/preview", headers=owner, json=MEAL).json()
    assert preview["complete"] is False
    assert preview["nutrients"]["fat_g"] == 0
    assert preview["nutrients"]["protein_g"] is None
    saved = client.post("/api/v1/custom-plans", headers=owner, json=PLAN)
    assert saved.status_code == 201, saved.text
    activate = f"/api/v1/custom-plans/{saved.json()['id']}/activate"
    unconfirmed = client.post(activate, headers=owner, json=ACTIVATION)
    assert (unconfirmed.status_code, unconfirmed.json()["code"]) == (409, "CUSTOM_PLAN_WARNINGS")
    assert "INGREDIENT_SAFETY_UNVERIFIED:Soup" in unconfirmed.json()["reasons"]
    assert client.get(DAY, headers=owner).json() is None
    accepted = client.post(
        activate, headers=owner, json={**ACTIVATION, "acknowledge_warnings": True}
    )
    assert accepted.status_code == 200, accepted.text
    assert [day["date"] for day in accepted.json()] == [TODAY, "2026-10-13"]
    item = accepted.json()[0]["items"][0]
    assert item["nutrients"]["kcal"] == 300
    operation: dict[str, object] = {
        "op": "CONSUMPTION_CREATE",
        "op_id": str(uuid4()),
        "log": {
            "kind": "CUSTOM",
            "client_uuid": str(uuid4()),
            "consumed_at": AT,
            "custom_plan_item_id": item["id"],
            "servings": 1.5,
        },
    }
    for expected in ("CREATED", "DUPLICATE"):
        batch = _post(client, owner, [operation])
        assert batch.status_code == 200, batch.text
        assert batch.json()["results"][0]["status"] == expected, batch.text
    day = client.get(DAY, headers=owner).json()
    assert day["completed"] == day["total"] == 1
    log_id = day["items"][0]["log_id"]
    logs = client.get("/api/v1/consumption-logs", params={"date": TODAY}, headers=owner).json()
    assert len(logs) == 1 and logs[0]["log_id"] == log_id
    assert logs[0]["kind"] == "CUSTOM" and logs[0]["nutrients"]["kcal"] == 300
    refused = client.post(RESTORE, headers=owner, json={"start_date": TODAY})
    assert (refused.status_code, refused.json()["code"]) == (409, "CUSTOM_PLAN_CONFLICT")
    correction = {"new_client_uuid": str(uuid4()), "servings_consumed": 0.5}
    path = f"/api/v1/consumption-logs/{log_id}/correction"
    fixed = client.post(path, headers=owner, json=correction)
    assert fixed.status_code == 201, fixed.text
    corrected = fixed.json()
    assert corrected["nutrients"]["kcal"] == 100
    assert corrected["nutrients"]["fat_g"] == 0
    assert corrected["nutrients"]["protein_g"] is None
    assert client.post(path, headers=owner, json=correction).json()["status"] == "DUPLICATE"
    item = client.get(DAY, headers=owner).json()["items"][0]
    assert (item["servings"], item["consumed_servings"]) == (1.5, 0.5)
    assert item["log_id"] == corrected["log_id"]
    assert (
        client.delete(f"/api/v1/consumption-logs/{item['log_id']}", headers=owner).status_code
        == 204
    )
    assert client.get(DAY, headers=owner).json()["completed"] == 0
    assert client.post(RESTORE, headers=owner, json={"start_date": TODAY}).status_code == 204
    assert client.get(DAY, headers=owner).json() is None
    assert client.get("/api/v1/custom-plan-days/2026-10-13", headers=owner).json() is None


def test_private_meals_and_plans_are_owner_only(client: TestClient, owner: dict[str, str]) -> None:
    other = _auth(client, "other-account@example.com")
    _save(client, other)
    meal_id = client.post("/api/v1/custom-meals", headers=owner, json=MEAL).json()["id"]
    plan_id = client.post("/api/v1/custom-plans", headers=owner, json=PLAN).json()["id"]
    path = f"/api/v1/custom-plans/{plan_id}/activate"
    activation = {**ACTIVATION, "acknowledge_warnings": True}
    item = client.post(path, headers=owner, json=activation).json()[0]["items"][0]
    assert client.get("/api/v1/custom-meals", headers=other).json() == []
    assert client.get("/api/v1/custom-plans", headers=other).json() == []
    assert client.get(DAY, headers=other).json() is None
    assert client.post(path, headers=other, json=activation).status_code == 404
    assert client.delete(f"/api/v1/custom-meals/{meal_id}", headers=other).status_code == 404
    for link in ({"custom_meal_id": meal_id}, {"custom_plan_item_id": item["id"]}):
        body = {"client_uuid": str(uuid4()), "consumed_at": AT, **link}
        blocked = client.post("/api/v1/custom-meal-logs", headers=other, json=body)
        assert blocked.status_code == 404, blocked.text
    assert client.get(DAY, headers=owner).json()["completed"] == 0
    own = client.post(
        "/api/v1/custom-meal-logs",
        headers=owner,
        json={"client_uuid": str(uuid4()), "consumed_at": AT, "custom_meal_id": meal_id},
    )
    assert own.status_code == 201, own.text
    assert own.json()["nutrients"]["kcal"] == 200
    assert client.get(DAY, headers=owner).json()["completed"] == 0


def test_unsuitable_precision_is_rejected_before_saving(
    client: TestClient, owner: dict[str, str]
) -> None:
    recipe = {"name": "Rice", "mode": "INGREDIENTS", "items": [{"label": "Rice", "grams": 1.1234}]}
    for path in ("/api/v1/custom-meals", "/api/v1/custom-meals/preview"):
        result = client.post(path, headers=owner, json=recipe)
        assert (result.status_code, result.json()["code"]) == (422, "VALIDATION_ERROR")
    assert client.get("/api/v1/custom-meals", headers=owner).json() == []


def test_private_plan_answer_requires_consent_and_stays_local(
    client: TestClient, owner: dict[str, str]
) -> None:
    gateway = _Gateway()
    _enable(client.app, gateway)
    plan_id = client.post("/api/v1/custom-plans", headers=owner, json=PLAN).json()["id"]
    activation = client.post(
        f"/api/v1/custom-plans/{plan_id}/activate",
        headers=owner,
        json={**ACTIVATION, "acknowledge_warnings": True},
    )
    assert activation.status_code == 200
    path = "/api/v1/assistant/chat"
    body = {"messages": [{"role": "user", "text": "ما هي وجبات اليوم"}], "locale": "ar"}
    denied = client.post(path, headers=owner, json=body)
    assert (denied.status_code, denied.json()["code"]) == (403, "AI_CONSENT_REQUIRED")
    local = {**owner, "X-Assistant-Mode": "local"}
    local_plan = client.post(path, headers=local, json=body)
    assert "Soup" in local_plan.text and "13:00" in local_plan.text
    for text in ("What's the next meal?", "ما بدائل وجبتي الحالية؟"):
        result = client.post(
            path, headers=local, json={"messages": [{"role": "user", "text": text}]}
        )
        assert _events(result) == ["token", "done"]
        assert ("Soup" if text.startswith("What") else "تعديل") in result.text
    assert client.get("/api/v1/ai/status", headers=owner).json()["consent_at"] is None
    assert client.post("/api/v1/ai/consent", headers=owner).status_code == 200
    response = client.post(path, headers=owner, json=body)
    assert _events(response) == ["token", "done"], response.text
    assert "Soup" in response.text and "13:00" in response.text and "0/1" in response.text
    assert gateway.calls == 0
