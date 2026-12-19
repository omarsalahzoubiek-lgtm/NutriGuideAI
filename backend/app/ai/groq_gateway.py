"""Groq adapter: chat, tool calls, JSON vision, and audio transcription.

The existing pipeline still owns all nutrition, privacy and safety decisions.
"""

from __future__ import annotations

import base64
import json
import logging
import socket
import ssl
import time
from collections.abc import Iterator, Mapping, Sequence
from typing import Any

import httpx

from app.ai.gateway import (
    AiBlocked,
    AiBusy,
    AiDisabled,
    AiQuotaExceeded,
    AiUnavailable,
    ChatEvent,
    ChatMessage,
    MediaPart,
    ModelContent,
    Part,
    TextDelta,
    ToolCall,
    ToolResult,
    ToolSpec,
)
from app.core.config import Settings

_log = logging.getLogger("nutriguide.ai.groq")
_BASE_URL = "https://api.groq.com/openai/v1/"
_AUDIO_EXT = {
    "audio/mp4": "m4a",
    "audio/m4a": "m4a",
    "audio/wav": "wav",
    "audio/webm": "webm",
    "audio/mpeg": "mp3",
}


def _token(raw: str) -> str:
    """Accept a pasted token or Authorization value, never malformed header bytes."""
    key = raw.strip().removeprefix("\ufeff").strip()
    if len(key) >= 2 and key[0] == key[-1] and key[0] in ('"', "'"):
        key = key[1:-1].strip()
    if key[:7].lower() == "bearer ":
        key = key[7:].strip()
    if not key or not key.isascii() or not key.isprintable() or " " in key:
        _log.warning("groq invalid_credentials_format")
        raise AiDisabled("Invalid GROQ_API_KEY format")
    if key != raw:
        _log.info("groq normalized_credentials_format")
    return key


def _transport_error(exc: httpx.TransportError) -> None:
    # The raw exception and request may include the full Authorization header.
    category = type(exc).__name__
    cause: BaseException | None = exc
    for _ in range(5):
        if cause is None:
            break
        if isinstance(cause, (socket.gaierror, ssl.SSLError, ConnectionError)):
            category = type(cause).__name__
            break
        cause = cause.__cause__ or cause.__context__
    _log.warning("groq transport_error=%s", category)


def _tool_wire(call: ToolCall) -> dict[str, Any]:
    if not call.call_id:
        raise AiUnavailable("Groq tool call missing id")
    return {
        "id": call.call_id,
        "type": "function",
        "function": {"name": call.name, "arguments": json.dumps(dict(call.args))},
    }


def _messages(system: str, history: Sequence[ChatMessage]) -> list[dict[str, Any]]:
    result: list[dict[str, Any]] = [{"role": "system", "content": system}]
    for message in history:
        if message.content is not None:
            if not isinstance(message.content, dict):
                raise AiUnavailable("Unexpected Groq conversation format")
            result.append(message.content)
            continue
        text: list[str] = []
        calls: list[dict[str, Any]] = []
        for part in message.parts:
            if isinstance(part, ToolResult):
                if not part.call_id:
                    raise AiUnavailable("Groq tool result missing id")
                result.append(
                    {
                        "role": "tool",
                        "tool_call_id": part.call_id,
                        "content": json.dumps(dict(part.result), ensure_ascii=False),
                    }
                )
            elif isinstance(part, ToolCall):
                calls.append(_tool_wire(part))
            elif isinstance(part, str):
                text.append(part)
            else:
                raise AiUnavailable("Unexpected media in Groq chat")
        if text or calls:
            wire: dict[str, Any] = {
                "role": "assistant" if message.role == "model" else "user",
                "content": "\n".join(text) if text else None,
            }
            if calls:
                wire["tool_calls"] = calls
            result.append(wire)
    return result


class GroqGateway:
    def __init__(
        self,
        key: str,
        *,
        timeout: float = 25,
        transport: httpx.BaseTransport | None = None,
    ) -> None:
        self._key = _token(key)
        self._timeout = timeout
        self._transport = transport

    @classmethod
    def from_settings(cls, settings: Settings) -> GroqGateway:
        if not settings.AI_ENABLED or settings.GROQ_API_KEY is None:
            raise AiDisabled("Groq is disabled or GROQ_API_KEY is missing")
        return cls(
            settings.GROQ_API_KEY.get_secret_value(),
            timeout=min(settings.GEMINI_TIMEOUT_SECONDS, settings.GEMINI_REQUEST_BUDGET_SECONDS),
        )

    def _client(self, timeout: float | None = None) -> httpx.Client:
        return httpx.Client(
            base_url=_BASE_URL,
            headers={"Authorization": f"Bearer {self._key}"},
            timeout=self._timeout if timeout is None else min(timeout, self._timeout),
            transport=self._transport,
        )

    @staticmethod
    def _check(response: httpx.Response) -> None:
        if response.status_code >= 300:
            _log.warning("groq http_status=%d", response.status_code)
        else:
            _log.info("groq http_status=%d", response.status_code)
        if response.status_code == 429:
            raise AiQuotaExceeded("Groq rate limit (429)")
        if response.is_error:
            # The upstream response body may contain private user text.
            raise AiUnavailable(f"Groq HTTP {response.status_code}")

    @staticmethod
    def _object(response: httpx.Response) -> dict[str, Any]:
        try:
            obj = response.json()
        except ValueError:
            raise AiUnavailable("Groq returned invalid JSON") from None
        if not isinstance(obj, dict):
            raise AiUnavailable("Groq JSON response is not an object")
        return obj

    def generate_json(
        self,
        model: str,
        system: str,
        parts: Sequence[Part],
        response_schema: Mapping[str, Any],
        deadline: float | None = None,
    ) -> dict[str, Any]:
        model = model.strip()
        timeout = None if deadline is None else deadline - time.perf_counter()
        if timeout is not None and timeout <= 0:
            raise AiBusy("Groq request budget exhausted")
        audio = [
            part for part in parts if isinstance(part, MediaPart) and part.mime_type in _AUDIO_EXT
        ]
        try:
            with self._client(timeout) as client:
                if audio:
                    if len(audio) != 1:
                        raise AiUnavailable("Expected one audio clip")
                    clip = audio[0]
                    fields = {"model": model, "response_format": "json"}
                    if clip.speech_language is not None:
                        fields["language"] = clip.speech_language
                    response = client.post(
                        "audio/transcriptions",
                        data=fields,
                        files={
                            "file": (
                                "voice." + _AUDIO_EXT[clip.mime_type],
                                clip.data,
                                clip.mime_type,
                            )
                        },
                    )
                    self._check(response)
                    result = self._object(response)
                    if not isinstance(result.get("text"), str):
                        raise AiUnavailable("Groq returned no transcription")
                    return {"text": result["text"]}

                content: list[dict[str, Any]] = []
                for part in parts:
                    if isinstance(part, str):
                        content.append({"type": "text", "text": part})
                    elif part.mime_type.startswith("image/"):
                        encoded = base64.b64encode(part.data).decode("ascii")
                        content.append(
                            {
                                "type": "image_url",
                                "image_url": {"url": f"data:{part.mime_type};base64,{encoded}"},
                            }
                        )
                    else:
                        raise AiUnavailable("Unsupported Groq media")
                response = client.post(
                    "chat/completions",
                    json={
                        "model": model,
                        "messages": [
                            {
                                "role": "system",
                                "content": system
                                + "\nReturn a JSON object matching this schema: "
                                + json.dumps(dict(response_schema), ensure_ascii=False),
                            },
                            {"role": "user", "content": content},
                        ],
                        "response_format": {"type": "json_object"},
                        "max_completion_tokens": 2048,
                    },
                )
                self._check(response)
                choice = self._object(response)["choices"][0]
                if choice.get("finish_reason") == "content_filter":
                    raise AiBlocked("Groq blocked the response")
                parsed = json.loads(choice["message"]["content"])
                if not isinstance(parsed, dict):
                    raise AiUnavailable("Groq JSON output is not an object")
                return parsed
        except httpx.TransportError as exc:
            _transport_error(exc)
            raise AiUnavailable("Groq connection failed") from None
        except (KeyError, IndexError, TypeError, ValueError):
            raise AiUnavailable("Groq returned malformed output") from None

    def stream_chat(
        self,
        model: str,
        system: str,
        history: Sequence[ChatMessage],
        tools: Sequence[ToolSpec],
        first_token_seconds: float | None = None,
        max_seconds: float | None = None,
    ) -> Iterator[ChatEvent]:
        model = model.strip()
        opened = time.perf_counter()
        first = self._timeout if first_token_seconds is None else first_token_seconds
        cap = 60.0 if max_seconds is None else max_seconds
        if first <= 0 or cap <= 0:
            raise AiBusy("Groq request budget exhausted")
        request: dict[str, Any] = {
            "model": model,
            "messages": _messages(system, history),
            "stream": True,
            "max_completion_tokens": 1024,
        }
        if model == "qwen/qwen3.8-27b":
            # Keep the bounded completion budget for tool calls and visible text.
            request["reasoning_effort"] = "none"
        if tools:
            request["tools"] = [
                {
                    "type": "function",
                    "function": {
                        "name": spec.name,
                        "description": spec.description,
                        "parameters": dict(spec.parameters) or {"type": "object", "properties": {}},
                    },
                }
                for spec in tools
            ]
            request["tool_choice"] = "auto"
        text: list[str] = []
        fragments: dict[int, dict[str, str]] = {}
        finished = False
        seen = False
        try:
            with (
                self._client(min(first, cap)) as client,
                client.stream("POST", "chat/completions", json=request) as response,
            ):
                self._check(response)
                for line in response.iter_lines():
                    elapsed = time.perf_counter() - opened
                    if elapsed > cap or (not seen and elapsed > first):
                        raise AiBusy("Groq stream budget exhausted")
                    if not line.startswith("data:"):
                        continue
                    raw = line[5:].strip()
                    if raw == "[DONE]":
                        finished = True
                        break
                    chunk = json.loads(raw)
                    if "error" in chunk:
                        raise AiUnavailable("Groq stream reported an error")
                    for choice in chunk.get("choices", []):
                        if choice.get("finish_reason") == "content_filter":
                            raise AiBlocked("Groq blocked the response")
                        delta = choice.get("delta") or {}
                        piece = delta.get("content")
                        if isinstance(piece, str) and piece:
                            seen = True
                            text.append(piece)
                            yield TextDelta(piece)
                        for call in delta.get("tool_calls") or []:
                            seen = True
                            item = fragments.setdefault(
                                int(call["index"]), {"id": "", "name": "", "arguments": ""}
                            )
                            item["id"] += call.get("id") or ""
                            function = call.get("function") or {}
                            item["name"] += function.get("name") or ""
                            item["arguments"] += function.get("arguments") or ""
            if not finished:
                raise AiUnavailable("Groq stream ended before completion")
            calls: list[ToolCall] = []
            allowed = {spec.name for spec in tools}
            for _, item in sorted(fragments.items()):
                args = json.loads(item["arguments"] or "{}")
                if not isinstance(args, dict) or item["name"] not in allowed or not item["id"]:
                    raise AiUnavailable("Groq returned an invalid tool call")
                calls.append(ToolCall(item["name"], args, item["id"]))
            for call in calls:
                yield call
            if calls:
                yield ModelContent(
                    {
                        "role": "assistant",
                        "content": "".join(text) or None,
                        "tool_calls": [_tool_wire(call) for call in calls],
                    }
                )
            elif not text:
                raise AiUnavailable("Groq returned an empty answer")
        except httpx.TransportError as exc:
            _transport_error(exc)
            raise AiUnavailable("Groq connection failed") from None
        except (KeyError, IndexError, TypeError, ValueError):
            raise AiUnavailable("Groq returned malformed stream data") from None
