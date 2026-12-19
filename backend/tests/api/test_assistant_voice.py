"""Voice upload, review and quota checks without sending any recordings off-device."""

import io
import wave

import pytest
from fastapi.testclient import TestClient
from pydantic import SecretStr

from app.ai.gateway import AiUnavailable, MediaPart
from app.api.routers.assistant import get_assistant_gateway
from app.core.config import Settings, get_settings
from tests.api.test_assistant import _auth, _profile


def _wav() -> bytes:
    buf = io.BytesIO()
    with wave.open(buf, "wb") as audio:
        audio.setnchannels(1)
        audio.setsampwidth(2)
        audio.setframerate(8000)
        audio.writeframes(bytes(16000))
    return buf.getvalue()


class _Speech:
    def __init__(self) -> None:
        self.calls = 0
        self.language = None
        self.reply: object = "  كم باقي من سعراتي؟  "

    def generate_json(self, model, system, parts, response_schema, **kwargs):
        self.calls += 1
        assert len(parts) == 1 and isinstance(parts[0], MediaPart)
        assert parts[0].data == _wav()
        assert parts[0].mime_type == "audio/wav"
        self.language = parts[0].speech_language
        if isinstance(self.reply, Exception):
            raise self.reply
        return {"text": self.reply}


@pytest.fixture
def speaker(client: TestClient):
    gateway = _Speech()
    settings = Settings(
        AI_ENABLED=True,
        AI_PROVIDER="groq",
        GROQ_API_KEY=SecretStr("mock-only"),
        AI_CHAT_DAILY_LIMIT=1,
    )
    client.app.dependency_overrides[get_settings] = lambda: settings
    client.app.dependency_overrides[get_assistant_gateway] = lambda: gateway
    headers = _auth(client, "voice-check@example.com")
    _profile(client, headers)
    headers["X-AI-Consent-Version"] = "2"
    assert client.post("/api/v1/ai/consent", headers=headers).status_code == 200
    return headers, gateway


def _post(client, headers, duration="1", *, mime="audio/wav", data=None):
    return client.post(
        "/api/v1/assistant/transcribe",
        headers=headers,
        data={} if duration is None else {"duration_seconds": duration},
        files={"audio": ("voice.wav", _wav() if data is None else data, mime)},
    )


@pytest.mark.parametrize(
    ("accept", "expected"),
    [(None, "ar"), ("ar-LY,en;q=0.5", "ar"), ("en-US", "en"), ("xx", "ar")],
)
def test_voice_uses_the_app_language(client: TestClient, speaker, accept, expected) -> None:
    headers, gateway = speaker
    if accept:
        headers["Accept-Language"] = accept
    assert _post(client, headers).status_code == 200
    assert gateway.language == expected


def test_disabled_voice_uses_the_same_error_as_photos(client: TestClient) -> None:
    client.app.dependency_overrides[get_settings] = lambda: Settings(AI_ENABLED=False)
    headers = _auth(client, "voice-disabled@example.com")
    _profile(client, headers)
    reply = _post(client, headers)
    assert (reply.status_code, reply.json()["code"]) == (503, "AI_DISABLED")


def test_withdrawn_consent_blocks_voice(client: TestClient, speaker) -> None:
    headers, gateway = speaker
    assert client.delete("/api/v1/ai/consent", headers=headers).status_code == 204
    reply = _post(client, headers)
    assert (reply.status_code, reply.json()["code"]) == (403, "AI_CONSENT_REQUIRED")
    assert gateway.calls == 0


@pytest.mark.parametrize("duration", [None, "", "bad", "NaN", "inf", "-1", "0", "60.1"])
def test_audio_duration_is_bounded(client: TestClient, speaker, duration) -> None:
    headers, gateway = speaker
    reply = _post(client, headers, duration)
    assert (reply.status_code, reply.json()["code"]) == (422, "VALIDATION_ERROR")
    assert gateway.calls == 0


def test_rejected_files_do_not_use_quota(client: TestClient, speaker) -> None:
    headers, gateway = speaker
    assert _post(client, headers, mime="image/jpeg").status_code == 422
    assert _post(client, headers, data=b"").status_code == 422
    assert _post(client, headers, data=bytes(1_000_001)).status_code == 422
    assert gateway.calls == 0
    assert _post(client, headers, "60").json() == {"text": "كم باقي من سعراتي؟"}
    assert _post(client, headers).json()["code"] == "AI_QUOTA_EXCEEDED"
    assert gateway.calls == 1


@pytest.mark.parametrize("failure", ["", "  ", None, AiUnavailable("provider unavailable")])
def test_unusable_transcript_allows_retry(client: TestClient, speaker, failure) -> None:
    headers, gateway = speaker
    gateway.reply = failure
    reply = _post(client, headers)
    assert reply.status_code == (503 if isinstance(failure, Exception) else 422)
    gateway.reply = "مرحبا"
    assert _post(client, headers).json() == {"text": "مرحبا"}
    assert gateway.calls == 2
