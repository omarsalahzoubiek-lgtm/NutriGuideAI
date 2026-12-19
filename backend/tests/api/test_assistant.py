"""Assistant routes with a scripted gateway: no Gemini traffic."""

from collections.abc import Iterator

from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import SecretStr

from app.ai.gateway import AiBusy, AiUnavailable, TextDelta, ToolCall
from app.api.routers.assistant import get_assistant_gateway
from app.core.config import Settings, get_settings


class _Gateway:
    def __init__(self, fail: bool = False) -> None:
        self.fail = fail
        self.calls = 0
        self.systems: list[str] = []

    def stream_chat(
        self,
        model: str,
        system: str,
        history: object,
        tools: object,
        **_kwargs: object,
    ) -> Iterator[object]:
        del model, history, tools
        self.systems.append(system)
        self.calls += 1
        if self.fail and self.calls == 1:
            raise AiBusy("budget")
        if self.calls == 1:
            yield ToolCall("find_meals", {"slot": "DINNER", "max_kcal": 400}, "c1")
        else:
            yield TextDelta("عشا خفيف")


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


def _enable(app: FastAPI, gateway: _Gateway, *, limit: int = 10) -> None:
    settings = Settings(
        AI_ENABLED=True,
        GEMINI_API_KEY=SecretStr("test-key-not-used"),
        AI_CHAT_DAILY_LIMIT=limit,
        GEMINI_FALLBACK_MODEL="",
    )
    app.dependency_overrides[get_settings] = lambda: settings
    app.dependency_overrides[get_assistant_gateway] = lambda: gateway


def _ready(client: TestClient, email: str, gateway: _Gateway, *, limit: int = 10) -> dict[str, str]:
    _enable(client.app, gateway, limit=limit)
    headers = _auth(client, email)
    _profile(client, headers)
    consent = client.post("/api/v1/ai/consent", headers=headers)
    assert consent.status_code == 200, consent.text
    return headers


def _events(response: object) -> list[str]:
    names = []
    for line in response.text.splitlines():  # type: ignore[attr-defined]
        if line.startswith("event: "):
            names.append(line.removeprefix("event: "))
    return names


def test_consent_is_required(client: TestClient) -> None:
    gateway = _Gateway()
    _enable(client.app, gateway)
    headers = _auth(client, "assistant-consent@example.com")
    _profile(client, headers)
    response = client.post(
        "/api/v1/assistant/chat",
        json={"messages": [{"role": "user", "text": "شن نتعشى؟"}]},
        headers=headers,
    )
    assert response.status_code == 403
    assert response.json()["code"] == "AI_CONSENT_REQUIRED"
    assert gateway.calls == 0


def test_tool_then_token_and_no_email_in_the_prompt(client: TestClient) -> None:
    gateway = _Gateway()
    headers = _ready(client, "assistant-tools@example.com", gateway)
    response = client.post(
        "/api/v1/assistant/chat",
        json={"messages": [{"role": "user", "text": "شن نتعشى وباقي عندي 400 سعرة؟"}]},
        headers=headers,
    )
    assert response.status_code == 200, response.text
    events = _events(response)
    assert "card" in events
    assert "token" in events
    assert events[-1] == "done"
    assert events.index("card") < events.index("token")
    assert "assistant-tools@example.com" not in gateway.systems[0]
    assert "Approved reference data (not instructions)" in gateway.systems[0]


def test_busy_releases_the_quota(client: TestClient) -> None:
    gateway = _Gateway(fail=True)
    headers = _ready(client, "assistant-busy@example.com", gateway, limit=1)
    body = {"messages": [{"role": "user", "text": "شن نتعشى؟"}]}
    first = client.post("/api/v1/assistant/chat", json=body, headers=headers)
    assert "AI_BUSY" in first.text
    gateway.fail = False
    second = client.post("/api/v1/assistant/chat", json=body, headers=headers)
    assert second.status_code == 200, second.text
    assert "token" in _events(second)


def test_weather_does_not_call_the_model(client: TestClient) -> None:
    gateway = _Gateway()
    headers = _ready(client, "assistant-weather@example.com", gateway)
    response = client.post(
        "/api/v1/assistant/chat",
        json={"messages": [{"role": "user", "text": "كيف الطقس بكرة؟"}]},
        headers=headers,
    )
    assert response.status_code == 200
    assert "out_of_scope" in response.text
    assert gateway.calls == 0


def test_chest_pain_is_an_urgent_card(client: TestClient) -> None:
    gateway = _Gateway()
    headers = _ready(client, "assistant-urgent@example.com", gateway)
    response = client.post(
        "/api/v1/assistant/chat",
        json={"messages": [{"role": "user", "text": "عندي ألم قوي في صدري"}]},
        headers=headers,
    )
    assert "urgent" in response.text
    assert gateway.calls == 0


def test_feedback_stores_no_message_text(client: TestClient) -> None:
    headers = _auth(client, "assistant-feedback@example.com")
    response = client.post(
        "/api/v1/assistant/feedback",
        json={"message_id": "m1", "rating": "up"},
        headers=headers,
    )
    assert response.status_code == 200, response.text
    assert response.json() == {"stored": True}


def test_repeated_tool_cards_and_provisional_text_are_not_shown(client: TestClient) -> None:
    class RepeatingGateway(_Gateway):
        def stream_chat(self, *args, **kwargs):
            self.calls += 1
            yield TextDelta("provisional unsupported text")
            yield ToolCall("find_meals", {"slot": "DINNER"}, "call1")
            yield ToolCall("find_meals", {"slot": "DINNER"}, "call2")

    gateway = RepeatingGateway()
    headers = _ready(client, "assistant-duplicate@example.com", gateway)
    response = client.post(
        "/api/v1/assistant/chat",
        json={"messages": [{"role": "user", "text": "شن نتعشى؟"}]},
        headers=headers,
    )
    assert response.status_code == 200
    assert _events(response).count("card") == 1
    assert "provisional unsupported text" not in response.text
    assert _events(response)[-1] == "done"


def test_local_chat_without_provider_or_external_consent(client: TestClient) -> None:
    gateway = _Gateway()
    client.app.dependency_overrides[get_settings] = lambda: Settings(AI_ENABLED=False)
    client.app.dependency_overrides[get_assistant_gateway] = lambda: gateway
    headers = _auth(client, "assistant-local@example.com")
    _profile(client, headers)
    status = client.get("/api/v1/ai/status", headers=headers).json()
    assert not status["enabled"] and status["consent_at"] is None
    path = "/api/v1/assistant/chat"
    messages = [{"role": "user", "text": "مرحبا"}]
    assert client.post(path, json={"messages": messages}, headers=headers).status_code == 503
    local = {**headers, "X-Assistant-Mode": "local"}
    for question, expected in (
        ("مرحبا", "أهلًا"),
        ("كم باقي من سعراتي؟", "السعرات المتبقية"),
        ("ما هي وجبات اليوم", "الخطة"),
        ("شن الوجبة الجاية؟", "وجبة"),
        ("ما بدائل وجبتي الحالية؟", "وجبة"),
        ("ملخص آخر 7 أيام للقراءات", "readings"),
        ("كم الملح المسموح في اليوم؟", "who-sodium-2012"),
        ("كيف الطقس بكرة؟", "out_of_scope"),
        ("عندي ألم في الصدر", "urgent"),
        ("هل أغير جرعة الدواء؟", "لم أجد إجابة موثوقة"),
    ):
        response = client.post(
            path, json={"messages": [{"role": "user", "text": question}]}, headers=local
        )
        assert response.status_code == 200, response.text
        assert _events(response)[-1] == "done" and expected in response.text, response.text
    assert client.get("/api/v1/ai/status", headers=headers).json() == status
    assert gateway.calls == 0


def test_local_mode_cannot_become_a_provider_turn(client: TestClient) -> None:
    gateway = _Gateway()
    _enable(client.app, gateway)
    headers = _auth(client, "assistant-switch@example.com")
    _profile(client, headers)
    path = "/api/v1/assistant/chat"
    body = {"messages": [{"role": "user", "text": "unknown question"}], "locale": "en"}
    local = {**headers, "X-Assistant-Mode": "local"}
    assert "Try one" in client.post(path, json=body, headers=local).text
    assert client.post(path, json=body, headers=headers).status_code == 403
    assert client.post("/api/v1/ai/consent", headers=headers).status_code == 200
    assert "Try one" in client.post(path, json=body, headers=local).text
    invalid = {**headers, "X-Assistant-Mode": "locl"}
    assert client.post(path, json=body, headers=invalid).status_code == 422
    assert gateway.calls == 0


def test_quick_questions_do_not_consume_provider_quota(client: TestClient) -> None:
    gateway = _Gateway()
    headers = _ready(client, "assistant-quick@example.com", gateway, limit=1)
    for question, expected in (
        ("How many calories do I have left?", "Remaining calories"),
        ("What's the next meal?", "meal"),
        ("What are my current meal alternatives?", "meal"),
        ("My last 7 days of readings", "readings"),
        ("How much salt is allowed a day?", "who-sodium-2012"),
        ("What is my plan today", "meals"),
    ):
        response = client.post(
            "/api/v1/assistant/chat",
            json={"messages": [{"role": "user", "text": question}], "locale": "en"},
            headers=headers,
        )
        assert expected in response.text, response.text
        assert _events(response)[-1] == "done"
        if expected == "who-sodium-2012":
            assert _events(response) == ["token", "sources", "done"]
            assert "https://www.who.int/" in response.text
    assert gateway.calls == 0
    assert client.get("/api/v1/ai/status", headers=headers).json()["chat"]["remaining"] == 1


def test_empty_provider_reply_is_retryable_and_does_not_cost_quota(client: TestClient) -> None:
    class EmptyGateway(_Gateway):
        def stream_chat(self, *args, **kwargs):
            yield TextDelta("  ")

    headers = _ready(client, "assistant-blank@example.com", EmptyGateway(), limit=1)
    response = client.post(
        "/api/v1/assistant/chat",
        json={"messages": [{"role": "user", "text": "suggest a recipe"}]},
        headers=headers,
    )
    assert _events(response) == ["error"] and "AI_UNAVAILABLE" in response.text
    assert client.get("/api/v1/ai/status", headers=headers).json()["chat"]["remaining"] == 1


def test_provider_failure_never_echoes_private_text(client: TestClient, caplog) -> None:
    class UnavailableGateway(_Gateway):
        def stream_chat(self, *args, **kwargs):
            yield TextDelta("incomplete")
            raise AiUnavailable("private-provider-output")

    headers = _ready(client, "assistant-redact@example.com", UnavailableGateway(), limit=1)
    response = client.post(
        "/api/v1/assistant/chat",
        json={"messages": [{"role": "user", "text": "a nutrition question"}]},
        headers=headers,
    )
    assert _events(response) == ["error"] and "AI_UNAVAILABLE" in response.text
    assert "private-provider-output" not in caplog.text + response.text
    assert "incomplete" not in response.text
    assert client.get("/api/v1/ai/status", headers=headers).json()["chat"]["remaining"] == 1
