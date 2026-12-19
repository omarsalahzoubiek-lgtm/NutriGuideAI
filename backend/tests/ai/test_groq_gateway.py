"""Offline Groq protocol tests. No real key or network is used."""

import json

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
