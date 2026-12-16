"""Vision routes with a scripted gateway: no Gemini traffic."""

from __future__ import annotations

import io

from fastapi import FastAPI
from fastapi.testclient import TestClient
from PIL import Image
from pydantic import SecretStr
from sqlalchemy.orm import Session

from app.ai.gateway import AiBusy
from app.api.routers.vision import get_vision_gateway
from app.core.config import Settings, get_settings
from app.db.models import Ingredient, IngredientAlias, Meal, MealIngredient
from tests.builders import (
    values_ingredient_aliases,
    values_ingredients,
    values_meal_ingredients,
    values_meals,
)

FOOD = {
    "is_food": True,
    "dish_name_ar": "شكشوكة",
    "dish_name_en": "shakshuka",
    "confidence": "high",
    "items": [
        {"name_en": "egg", "name_ar": "بيض", "grams": 100, "confidence": "medium"},
    ],
}
NOT_FOOD = {
    "is_food": False,
    "dish_name_ar": "",
    "dish_name_en": "",
    "confidence": "high",
    "items": [],
}


class _Gateway:
    def __init__(self, payload: dict[str, object]) -> None:
        self.payload = payload

    def generate_json(self, *_args: object, **_kwargs: object) -> dict[str, object]:
        return self.payload


def _jpeg() -> bytes:
    buffer = io.BytesIO()
    Image.new("RGB", (8, 8), (180, 90, 40)).save(buffer, format="JPEG")
    return buffer.getvalue()


def _auth(client: TestClient, email: str) -> dict[str, str]:
    response = client.post("/api/v1/auth/register", json={"email": email, "password": "password1"})
    assert response.status_code == 201, response.text
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


def _profile(client: TestClient, headers: dict[str, str]) -> None:
    saved = client.put(
        "/api/v1/me/profile",
        json={
            "sex": "FEMALE",
            "birth_date": "1985-03-02",
            "height_cm": 162,
            "activity_level": "LIGHT",
            "goal_type": "MAINTAIN",
            "timezone": "Africa/Tripoli",
            "wake_time": "07:00",
            "sleep_time": "23:00",
            "current_weight_kg": 70,
            "conditions": [],
            "allergens": [],
            "ingredient_prefs": [],
            "cuisines": [],
        },
        headers=headers,
    )
    assert saved.status_code == 200, saved.text


def _enable(app: FastAPI, payload: dict[str, object], *, limit: int = 10) -> None:
    settings = Settings(
        AI_ENABLED=True, GEMINI_API_KEY=SecretStr("test-key-not-used"), AI_VISION_DAILY_LIMIT=limit
    )
    app.dependency_overrides[get_settings] = lambda: settings
    app.dependency_overrides[get_vision_gateway] = lambda: _Gateway(payload)


def _post(
    client: TestClient,
    headers: dict[str, str],
    data: bytes,
    content_type: str = "image/jpeg",
) -> object:
    return client.post(
        "/api/v1/vision/meal",
        headers=headers,
        files={"image": ("plate.jpg", data, content_type)},
    )


def test_ai_disabled_refuses_before_the_image(client: TestClient) -> None:
    headers = _auth(client, "vision-off@example.com")
    response = _post(client, headers, _jpeg())
    assert response.status_code == 503
    assert response.json()["code"] == "AI_DISABLED"


def test_missing_consent(client: TestClient) -> None:
    _enable(client.app, FOOD)
    headers = _auth(client, "vision-consent@example.com")
    _profile(client, headers)
    response = _post(client, headers, _jpeg())
    assert response.status_code == 403
    assert response.json()["code"] == "AI_CONSENT_REQUIRED"


def test_quota_exceeded(client: TestClient) -> None:
    _enable(client.app, FOOD, limit=0)
    headers = _auth(client, "vision-quota@example.com")
    _profile(client, headers)
    assert client.post("/api/v1/ai/consent", headers=headers).status_code == 200
    response = _post(client, headers, _jpeg())
    assert response.status_code == 429
    assert response.json()["code"] == "AI_QUOTA_EXCEEDED"


def test_oversized_file(client: TestClient) -> None:
    _enable(client.app, FOOD)
    headers = _auth(client, "vision-big@example.com")
    response = _post(client, headers, b"x" * (2 * 1024 * 1024 + 1))
    assert response.status_code == 422
    assert response.json()["code"] == "VALIDATION_ERROR"
    assert "2 MB" in response.json()["detail"]


def test_not_food(client: TestClient) -> None:
    _enable(client.app, NOT_FOOD)
    headers = _auth(client, "vision-rock@example.com")
    _profile(client, headers)
    assert client.post("/api/v1/ai/consent", headers=headers).status_code == 200
    response = _post(client, headers, _jpeg())
    assert response.status_code == 200, response.text
    body = response.json()
    assert body["is_food"] is False
    assert body["items"] == []
    assert body["candidates"] == []
    assert body["model"] == "gemini-3.1-flash-lite"


def test_catalog_hit_and_unmatched_item(client: TestClient, api_session: Session) -> None:
    ingredient = Ingredient(**values_ingredients(api_session.connection(), canonical_name="egg"))
    api_session.add(ingredient)
    api_session.flush()
    api_session.add(
        IngredientAlias(
            **values_ingredient_aliases(
                api_session.connection(),
                ingredient_id=ingredient.ingredient_id,
                alias_text="egg",
                alias_normalized="egg",
                lang="en",
            )
        )
    )
    meal = Meal(
        **values_meals(
            api_session.connection(),
            name="shakshuka",
            name_normalized="shakshuka",
            default_lang="en",
        )
    )
    api_session.add(meal)
    api_session.flush()
    api_session.add(
        MealIngredient(
            **values_meal_ingredients(
                api_session.connection(),
                meal_id=meal.meal_id,
                ingredient_id=ingredient.ingredient_id,
                position=1,
                grams=100,
            )
        )
    )
    api_session.flush()

    _enable(client.app, FOOD)
    headers = _auth(client, "vision-hit@example.com")
    _profile(client, headers)
    assert client.post("/api/v1/ai/consent", headers=headers).status_code == 200
    response = _post(client, headers, _jpeg())
    assert response.status_code == 200, response.text
    body = response.json()
    assert body["items"][0]["ingredient_id"] == ingredient.ingredient_id
    assert body["candidates"][0]["meal_id"] == meal.meal_id
    assert body["candidates"][0]["score"] >= 0.35

    client.app.dependency_overrides[get_vision_gateway] = lambda: _Gateway(
        {
            **FOOD,
            "items": [
                {"name_en": "zzzz-not-a-food", "name_ar": "غريب", "grams": 40, "confidence": "low"}
            ],
        }
    )
    missed = _post(client, headers, _jpeg())
    assert missed.status_code == 200, missed.text
    assert missed.json()["items"][0]["ingredient_id"] is None


class _BusyGateway:
    def generate_json(self, *_args: object, **_kwargs: object) -> dict[str, object]:
        raise AiBusy("Gemini request budget exhausted")


def test_request_budget_is_busy_and_releases_the_quota(client: TestClient) -> None:
    _enable(client.app, FOOD, limit=1)
    client.app.dependency_overrides[get_vision_gateway] = lambda: _BusyGateway()
    headers = _auth(client, "vision-busy@example.com")
    _profile(client, headers)
    assert client.post("/api/v1/ai/consent", headers=headers).status_code == 200
    first = _post(client, headers, _jpeg())
    second = _post(client, headers, _jpeg())
    assert first.status_code == 503
    assert first.json()["code"] == "AI_BUSY"
    assert second.status_code == 503
    assert second.json()["code"] == "AI_BUSY"


def test_custom_schedule_image_is_consent_gated_and_review_only(client: TestClient) -> None:
    payload: dict[str, object] = {"text": "  "}
    _enable(client.app, payload, limit=1)
    headers = _auth(client, "schedule-image@example.com")
    _profile(client, headers)
    path = "/api/v1/vision/custom-plan"
    image = {"image": ("plan.jpg", _jpeg(), "image/jpeg")}
    refused = client.post(path, files=image, headers=headers)
    assert (refused.status_code, refused.json()["code"]) == (403, "AI_CONSENT_REQUIRED")
    assert client.post("/api/v1/ai/consent", headers=headers).status_code == 200
    empty = client.post(path, files=image, headers=headers)
    assert (empty.status_code, empty.json()["code"]) == (422, "VALIDATION_ERROR")
    # Empty output must release its quota slot. A successful read consumes exactly one.
    payload["text"] = "  08:00 فطور: بيض  "
    draft = client.post(path, files=image, headers=headers)
    assert draft.status_code == 200, draft.text
    assert draft.json() == {"text": "08:00 فطور: بيض"}
    assert client.get("/api/v1/custom-plans", headers=headers).json() == []
    assert client.get("/api/v1/custom-meals", headers=headers).json() == []
    exhausted = client.post(path, files=image, headers=headers)
    assert (exhausted.status_code, exhausted.json()["code"]) == (429, "AI_QUOTA_EXCEEDED")
