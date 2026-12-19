"""Offline Groq protocol tests. No real key or network is used."""

import json
import logging

import httpx
import pytest
from pydantic import SecretStr

from app.ai.gateway import (
    AiQuotaExceeded,
    AiUnavailable,
    ChatMessage,
    MediaPart,
    ModelContent,
    TextDelta,
    ToolCall,
    ToolResult,
    ToolSpec,
)
from app.ai.groq_gateway import GroqGateway
from app.core.config import Settings
from app.services.ai_access import ai_enabled


@pytest.fixture(autouse=True)
def _capture_groq_messages(caplog, monkeypatch):
    # Production config isolates the application logger from pytest's root handler.
    # Record gateway logs even when API tests ran first.
    monkeypatch.setattr(logging.getLogger("nutriguide"), "propagate", True)
    caplog.set_level(logging.INFO, logger="nutriguide.ai.groq")


def test_groq_settings_use_only_the_selected_key() -> None:
    settings = Settings(AI_ENABLED=True, AI_PROVIDER="groq", GROQ_API_KEY=SecretStr("fake"))
    assert ai_enabled(settings)
    assert settings.ai_chat_model == settings.GROQ_CHAT_MODEL
    assert settings.ai_fallback_model == ""
    assert not ai_enabled(
        Settings(
            AI_ENABLED=True,
            AI_PROVIDER="groq",
            GROQ_API_KEY=None,
            GEMINI_API_KEY=SecretStr("fake"),
        )
    )


def test_stream_tool_call_fragments_and_echo() -> None:
    requests = []

    def handler(request: httpx.Request) -> httpx.Response:
        requests.append(json.loads(request.content))
        if len(requests) == 1:
            chunks = [
                {
                    "choices": [
                        {
                            "delta": {
                                "tool_calls": [
                                    {
                                        "index": 0,
                                        "id": "call_1",
                                        "function": {
                                            "name": "lookup",
                                            "arguments": '{"a":',
                                        },
                                    }
                                ]
                            }
                        }
                    ]
                },
                {
                    "choices": [
                        {
                            "delta": {
                                "tool_calls": [
                                    {
                                        "index": 0,
                                        "function": {"arguments": "1}"},
                                    }
                                ]
                            }
                        }
                    ]
                },
            ]
        else:
            chunks = [{"choices": [{"delta": {"content": "Answer"}}]}]
        body = "".join("data: " + json.dumps(c) + "\n\n" for c in chunks)
        return httpx.Response(200, text=body + "data: [DONE]\n\n")

    gw = GroqGateway("fake", transport=httpx.MockTransport(handler))
    history = [ChatMessage("user", ["question"])]
    tools = [ToolSpec("lookup", "lookup", {"type": "object"})]
    events = list(gw.stream_chat("model", "system", history, tools))
    assert events[0] == ToolCall("lookup", {"a": 1}, "call_1")
    assert isinstance(events[1], ModelContent)
    history.extend(
        [
            ChatMessage("model", content=events[1].content),
            ChatMessage("user", [ToolResult("lookup", {"value": 2}, "call_1")]),
        ]
    )
    assert list(gw.stream_chat("model", "system", history, tools)) == [TextDelta("Answer")]
    assert requests[1]["messages"][-1]["role"] == "tool"
    assert requests[1]["messages"][-1]["tool_call_id"] == "call_1"


def test_vision_and_audio_use_correct_endpoints() -> None:
    def handler(request: httpx.Request) -> httpx.Response:
        if request.url.path.endswith("audio/transcriptions"):
            assert b"voice.m4a" in request.content
            return httpx.Response(200, json={"text": "hello"})
        body = json.loads(request.content)
        assert body["response_format"] == {"type": "json_object"}
        assert body["messages"][1]["content"][0]["image_url"]["url"].startswith(
            "data:image/jpeg;base64,"
        )
        return httpx.Response(200, json={"choices": [{"message": {"content": '{"ok": true}'}}]})

    gw = GroqGateway("fake", transport=httpx.MockTransport(handler))
    assert gw.generate_json("vision", "JSON", [MediaPart(b"test", "image/jpeg")], {}) == {
        "ok": True
    }
    assert gw.generate_json("whisper", "JSON", [MediaPart(b"test", "audio/mp4")], {}) == {
        "text": "hello"
    }


@pytest.mark.parametrize("language", ["ar", "en", None])
def test_speech_language_is_forwarded_as_a_multipart_field(language) -> None:
    def handler(request: httpx.Request) -> httpx.Response:
        assert b"voice.webm" in request.content
        if language:
            assert b'name="language"\r\n\r\n' + language.encode() + b"\r\n" in request.content
        else:
            assert b'name="language"' not in request.content
        return httpx.Response(200, json={"text": "hello"})

    gw = GroqGateway("fake", transport=httpx.MockTransport(handler))
    part = MediaPart(b"test", "audio/webm", speech_language=language)
    assert gw.generate_json("whisper", "JSON", [part], {}) == {"text": "hello"}


def test_rate_limit_is_typed_and_does_not_expose_body() -> None:
    transport = httpx.MockTransport(lambda _: httpx.Response(429, text="private"))
    gw = GroqGateway("fake", transport=transport)
    with pytest.raises(AiQuotaExceeded, match="429"):
        list(gw.stream_chat("model", "system", [ChatMessage("user", ["test"])], []))


def test_incomplete_tool_call_json_is_rejected() -> None:
    chunk = {
        "choices": [
            {
                "delta": {
                    "tool_calls": [
                        {
                            "index": 0,
                            "id": "call_1",
                            "function": {
                                "name": "lookup",
                                "arguments": '{"a":1',
                            },
                        }
                    ]
                }
            }
        ]
    }
    body = "data: " + json.dumps(chunk) + "\n\ndata: [DONE]\n\n"
    transport = httpx.MockTransport(lambda _: httpx.Response(200, text=body))
    gw = GroqGateway("fake", transport=transport)
    with pytest.raises(AiUnavailable, match="malformed stream data"):
        list(
            gw.stream_chat(
                "model",
                "system",
                [ChatMessage("user", ["test"])],
                [ToolSpec("lookup", "lookup", {"type": "object"})],
            )
        )


def test_qwen_chat_reserves_response_budget_for_visible_text() -> None:
    def handler(request: httpx.Request) -> httpx.Response:
        body = json.loads(request.content)
        assert body["reasoning_effort"] == "none"
        return httpx.Response(
            200, text='data: {"choices":[{"delta":{"content":"answer"}}]}\n\ndata: [DONE]\n\n'
        )

    gw = GroqGateway("fake", transport=httpx.MockTransport(handler))
    events = gw.stream_chat("qwen/qwen3.8-27b", "system", [ChatMessage("user", ["q"])], [])
    assert list(events) == [TextDelta("answer")]


@pytest.mark.parametrize(
    "key", [" fake\r\n", "\ufefffake", '"fake"', "Bearer fake", "bearer  fake "]
)
def test_pasted_authorization_is_sent_as_one_bearer_token(key, caplog) -> None:
    def handler(request: httpx.Request) -> httpx.Response:
        assert request.headers["Authorization"] == "Bearer fake"
        assert json.loads(request.content)["model"] == "vision"
        return httpx.Response(200, json={"choices": [{"message": {"content": "{}"}}]})

    gw = GroqGateway(key, transport=httpx.MockTransport(handler))
    assert gw.generate_json(" vision\n", "system", [MediaPart(b"x", "image/jpeg")], {}) == {}
    assert "fake" not in caplog.text


@pytest.mark.parametrize("invalid", ["  ", "fake\r\nX-Other: value", "fake second", "fake\x00"])
def test_malformed_bearer_never_leaves_server(invalid, caplog) -> None:
    from app.ai.gateway import AiDisabled

    with pytest.raises(AiDisabled) as error:
        GroqGateway(invalid)
    assert "fake" not in caplog.text + str(error.value)


@pytest.mark.parametrize("stream", [False, True])
def test_groq_logs_only_transport_class(stream, caplog) -> None:
    def handler(request: httpx.Request) -> httpx.Response:
        raise httpx.LocalProtocolError("sensitive-header-value", request=request)

    gw = GroqGateway("fake", transport=httpx.MockTransport(handler))
    with pytest.raises(AiUnavailable) as caught:
        if stream:
            list(gw.stream_chat("model", "system", [ChatMessage("user", ["q"])], []))
        else:
            gw.generate_json("audio", "system", [MediaPart(b"x", "audio/mp4")], {})
    assert "sensitive-header-value" not in caplog.text + str(caught.value)
    assert "transport_error=LocalProtocolError" in caplog.text


def test_groq_http_status_does_not_log_response(caplog) -> None:
    transport = httpx.MockTransport(lambda _: httpx.Response(401, text="private-body"))
    gw = GroqGateway("fake", transport=transport)
    with pytest.raises(AiUnavailable) as caught:
        gw.generate_json("audio", "system", [MediaPart(b"x", "audio/mp4")], {})
    assert "http_status=401" in caplog.text
    assert "private-body" not in caplog.text + str(caught.value)
